import 'dart:convert';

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

  Map<String, dynamic> toJson() {
    return {
      'request': request.toJson(),
      'response': response?.toJson(),
      'timestamp': timestamp.toIso8601String(),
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
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

class InvoiceStore extends ChangeNotifier {
  static final InvoiceStore _instance = InvoiceStore._internal();
  factory InvoiceStore() => _instance;
  InvoiceStore._internal();

  static const String _storageKey = 'saved_invoices';

  final List<SentInvoiceEntry> _entries = [];
  bool _loaded = false;

  List<SentInvoiceEntry> get entries => List.unmodifiable(_entries.reversed);

  Future<void> loadEntries() async {
    if (_loaded) return;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);
    if (saved == null) return;

    try {
      final decoded = jsonDecode(saved) as List<dynamic>;
      _entries.clear();
      _entries.addAll(
        decoded
            .map((item) => SentInvoiceEntry.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ))
            .toList(),
      );
      notifyListeners();
    } catch (_) {
      // Ignore malformed saved data and continue with empty list.
    }
  }

  Future<void> _saveEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_entries.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  SentInvoiceEntry addEntry(
    SunatInvoiceRequest request,
    SunatInvoiceResponse? response,
  ) {
    final entry = SentInvoiceEntry(
      request: request,
      response: response,
      timestamp: DateTime.now(),
    );
    _entries.add(entry);
    _saveEntries();
    notifyListeners();
    return entry;
  }

  void clear() {
    _entries.clear();
    _saveEntries();
    notifyListeners();
  }
}
