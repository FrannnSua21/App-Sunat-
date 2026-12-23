import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/sunat_invoice.dart';

class SentInvoiceEntry {
  final SunatInvoiceRequest request;
  final SunatInvoiceResponse? response;
  final DateTime timestamp;

  SentInvoiceEntry({
    required this.request,
    required this.response,
    required this.timestamp,
  });

  // A retry of the same save has the same key. A later send with the
  // same invoice number remains a separate event in the history.
  String get eventId => jsonEncode([
    timestamp.toUtc().toIso8601String(),
    request.emisorNrodoc,
    request.comprobanteTipodoc,
    request.comprobanteSerie,
    request.comprobanteCorrelativo.toString(),
  ]);
  String get number =>
      '${request.comprobanteSerie}-${request.comprobanteCorrelativo}';
  String get type => request.comprobanteTipodoc == '03' ? 'Boleta' : 'Factura';
  String get amount =>
      '${request.comprobanteMoneda} ${request.detalle.fold<double>(0, (sum, d) => sum + d.cantidad * d.precioUnitario).toStringAsFixed(2)}';
  bool get failed =>
      response != null &&
      (!response!.success ||
          [9, 10].contains(response!.estado) ||
          (response!.mensajeError?.trim().isNotEmpty ?? false));
  String get status => failed
      ? 'Con error'
      : response == null
      ? 'Pendiente'
      : 'Enviado';
  Map<String, dynamic> toJson() {
    return {
      'request': request.toJson()
        ..remove('emisor_clave_usuario_secundario')
        ..remove('emisor_usuario_secundario'),
      'response': response?.toJson()?..remove('output'),
      'timestamp': timestamp.toUtc().toIso8601String(),
    };
  }

  factory SentInvoiceEntry.fromJson(Map<String, dynamic> json) {
    return SentInvoiceEntry(
      request: SunatInvoiceRequest.fromJson(
        Map<String, dynamic>.from(json['request'] as Map),
      ),
      response: json['response'] != null
          ? SunatInvoiceResponse.fromJson(
              Map<String, dynamic>.from(json['response'] as Map),
            )
          : null,
      timestamp: DateTime.parse(json['timestamp'] as String).toLocal(),
    );
  }
}

class InvoiceStore extends ChangeNotifier {
  static final InvoiceStore _instance = InvoiceStore._internal();
  factory InvoiceStore() => _instance;
  InvoiceStore._internal();

  String get _storageKey => 'saved_invoices$_suffix';
  String _suffix = '';
  @visibleForTesting
  InvoiceStore.forTest(this._suffix);

  int _cursor = 0;
  Set<String> _pending = {};
  bool _syncing = false;
  bool? online;
  bool get pending => _pending.isNotEmpty;
  bool get canSync =>
      automatic || endpoint == 'http://localhost:8000/send_invoice.php';
  Future<void>? _writes;
  int _generation = 0;

  final List<SentInvoiceEntry> _entries = [];

  List<SentInvoiceEntry> get entries => List.unmodifiable(_entries.reversed);
  // Chrome y Android con adb reverse comparten el mismo servidor local.
  static const defaultUrl = 'http://127.0.0.1:8000/send_invoice.php';
  static const _legacyUrl = 'http://10.114.78.102:8000/send_invoice.php';
  String? _manualEndpoint;
  bool get automatic => _manualEndpoint == null;
  String get endpoint => _manualEndpoint ?? defaultUrl;
  bool busy = false;

  Future<void> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('endpoint');
    _manualEndpoint =
        saved == _legacyUrl ||
            saved == defaultUrl ||
            saved?.trim().isEmpty == true
        ? null
        : saved;
    final raw = jsonDecode(prefs.getString(_storageKey) ?? '[]');
    // The previous format was a list containing only local entries.
    final data = raw is List ? raw : raw['entries'] as List;
    final loaded = data
        .map((item) => SentInvoiceEntry.fromJson(item as Map<String, dynamic>))
        .toList();
    _cursor = raw is List ? 0 : raw['cursor'] as int;
    _pending = raw is List
        ? loaded.map((item) => item.eventId).toSet()
        : Set<String>.from(raw['pending'] as List);
    online = null;
    _generation++;
    _entries
      ..clear()
      ..addAll(loaded);
    notifyListeners();
  }

  Future<void> saveEndpoint(String value) async {
    final prefs = await SharedPreferences.getInstance();
    final useLocal = value == defaultUrl;
    final saved = useLocal
        ? await prefs.remove('endpoint')
        : await prefs.setString('endpoint', value);
    if (!saved) {
      throw StateError('No se guardó la dirección');
    }
    _manualEndpoint = useLocal ? null : value;
    online = null;
    _generation++;
    notifyListeners();
  }

  // Keep local edits and incoming pages in order, without blocking the
  // invoice form on a network request.
  Future<void> _enqueue(Future<void> Function() action) {
    final write = (_writes ?? Future<void>.value()).then((_) => action());
    final tail = write.catchError((Object _) {});
    _writes = tail;
    unawaited(
      tail.whenComplete(() {
        if (identical(_writes, tail)) _writes = null;
      }),
    );
    return write;
  }

  Future<void> _replace(
    List<SentInvoiceEntry> items,
    Set<String> pendingIds,
    int cursor,
  ) async {
    busy = true;
    notifyListeners();
    try {
      items.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode({
        'entries': items,
        'cursor': cursor,
        'pending': pendingIds.toList(),
      });
      if (!await prefs.setString(_storageKey, encoded)) {
        throw StateError('No se guardó el historial');
      }
      _entries
        ..clear()
        ..addAll(items);
      _cursor = cursor;
      _pending = pendingIds;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> addEntry(SentInvoiceEntry entry) async {
    await _enqueue(
      () =>
          _replace([..._entries, entry], {..._pending, entry.eventId}, _cursor),
    );
    unawaited(sync());
  }

  // A local clear keeps the last server cursor so past items stay hidden.
  Future<void> clear() => _enqueue(() async {
    await _replace([], {}, _cursor);
    _generation++;
  });

  Future<void> sync() async {
    if (!canSync || _syncing) return;
    _syncing = true;
    final generation = _generation;
    try {
      bool more;
      do {
        final batch = _pending.isEmpty
            ? <SentInvoiceEntry>[]
            : _entries
                  .where((e) => _pending.contains(e.eventId))
                  .take(50)
                  .toList();
        final result = await http
            .post(
              Uri.parse(defaultUrl).resolve('history.php'),
              headers: {'Content-Type': 'application/json; charset=utf-8'},
              body: jsonEncode({'cursor': _cursor, 'entries': batch}),
            )
            .timeout(const Duration(seconds: 6));
        if (generation != _generation) return;
        if (result.statusCode != 200) throw const FormatException();
        final data =
            jsonDecode(utf8.decode(result.bodyBytes)) as Map<String, dynamic>;
        final next = data['cursor'] as int;
        final incoming = (data['entries'] as List)
            .map((e) => SentInvoiceEntry.fromJson(e as Map<String, dynamic>))
            .toList();
        more = data['more'] as bool;
        if (data['history'] != 1 ||
            next < _cursor ||
            (more && next == _cursor)) {
          throw const FormatException();
        }
        if (batch.isNotEmpty || incoming.isNotEmpty) {
          await _enqueue(() async {
            if (generation != _generation) return;
            final merged = {for (final e in _entries) e.eventId: e};
            for (final e in incoming) {
              merged.putIfAbsent(e.eventId, () => e);
            }
            await _replace(
              merged.values.toList(),
              _pending.difference(batch.map((e) => e.eventId).toSet()),
              next,
            );
          });
        }
        if (generation != _generation) return;
      } while (more || _pending.isNotEmpty);
      if (online != true) {
        online = true;
        notifyListeners();
      }
    } catch (_) {
      if (generation == _generation && online != false) {
        online = false;
        notifyListeners();
      }
    } finally {
      _syncing = false;
    }
  }
}
