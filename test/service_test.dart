import 'package:flutter_test/flutter_test.dart';
import 'package:aplication_sunat/models/sunat_invoice.dart';
import 'package:aplication_sunat/services/sunat_api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final service = SunatApiService(
    endpoint: Uri.parse('https://example.org/api/send_invoice.php'),
  );
  final invoice = SunatInvoiceRequest.fromJson({});
  test('Prueba la ruta del servidor y envía una única solicitud', () async {
    final calls = <String>[];
    await http.runWithClient(
      () async {
        expect(await service.ping(), isTrue);
        expect((await service.sendInvoice(invoice)).success, isTrue);
      },
      () => MockClient((r) async {
        calls.add('${r.method} ${r.url.path}');
        return http.Response('{"ok":true,"success":true,"estado":8}', 200);
      }),
    );
    expect(calls, ['GET /api/ping.php', 'POST /api/send_invoice.php']);
  });
  for (final status in [200, 500]) {
    test('Respuesta inválida HTTP $status no repite el envío', () async {
      int calls = 0;
      await http.runWithClient(
        () async {
          await expectLater(
            service.sendInvoice(invoice),
            throwsA(isA<HttpException>()),
          );
        },
        () => MockClient((r) async {
          calls++;
          return http.Response('<html>', status);
        }),
      );
      expect(calls, 1);
    });
  }
}
