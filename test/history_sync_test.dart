import 'dart:convert';
import 'package:aplication_sunat/models/sunat_invoice.dart';
import 'package:aplication_sunat/services/invoice_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'Combina historiales y recupera los pendientes sin repetir envíos',
    () async {
      SentInvoiceEntry entry(int n) => SentInvoiceEntry(
        request: SunatInvoiceRequest.fromJson({
          'emisor_nrodoc': '20100066603',
          'comprobante_serie': 'F001',
          'comprobante_correlativo': n,
          'emisor_clave_usuario_secundario': 'secreto',
          'emisor_usuario_secundario': 'secreto',
        }),
        response: SunatInvoiceResponse(success: true, output: 'secreto'),
        timestamp: DateTime.utc(2026, 1, n),
      );
      SharedPreferences.setMockInitialValues({
        'saved_invoicesPhone': jsonEncode([entry(1)]),
        'saved_invoicesPC': jsonEncode([entry(2)]),
      });
      final server = <String, dynamic>{};
      var offline = false;
      var wrongRequest = false;
      await http.runWithClient(
        () async {
          var phone = InvoiceStore.forTest('Phone');
          final pc = InvoiceStore.forTest('PC');
          await phone.loadEntries();
          await pc.loadEntries();
          await phone.sync();
          await pc.sync();
          await phone.sync();
          expect(phone.entries.map((e) => e.number), ['F001-2', 'F001-1']);
          expect(pc.entries.length, 2);
          offline = true;
          await phone.addEntry(entry(3));
          await Future<void>.delayed(Duration.zero);
          expect(phone.pending, isTrue);
          expect(phone.online, isFalse);
          phone = InvoiceStore.forTest('Phone');
          await phone.loadEntries();
          offline = false;
          await phone.sync();
          await pc.sync();
          await pc.sync();
          expect(server.length, 3);
          expect(pc.entries.length, 3);
          expect(phone.pending, isFalse);
          expect(wrongRequest, isFalse);
          await pc.clear();
          await pc.sync();
          expect(pc.entries, isEmpty);
          expect(phone.entries.length, 3);
        },
        () => MockClient((request) async {
          if (request.url.path != '/history.php' ||
              request.body.contains('secreto')) {
            wrongRequest = true;
          }
          if (offline) return http.Response('', 503);
          final data = jsonDecode(request.body);
          for (final item in data['entries']) {
            server[item['timestamp']] = item;
          }
          return http.Response(
            jsonEncode({
              'history': 1,
              'cursor': server.length,
              'entries': server.values.skip(data['cursor']).toList(),
              'more': false,
            }),
            200,
          );
        }),
      );
    },
  );
}
