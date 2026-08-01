import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/sunat_invoice.dart';

class SunatApiService {
  Uri endpoint;
  Duration timeout;

  SunatApiService({
    required this.endpoint,
    // Aumentar timeout por defecto para permitir envíos que pueden tardar al comunicarse con SUNAT.
    this.timeout = const Duration(seconds: 120),
  });

  /// Permite actualizar la URL del endpoint en tiempo de ejecución.
  void updateEndpoint(Uri newEndpoint) {
    endpoint = newEndpoint;
  }

  /// Envía la factura. Implementa reintentos simples con backoff para fallos de red/timeout.
  Future<SunatInvoiceResponse> sendInvoice(SunatInvoiceRequest request) async {
    const int maxAttempts = 3;
    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        final response = await http
            .post(
              endpoint,
              headers: {'Content-Type': 'application/json; charset=utf-8'},
              body: jsonEncode(request.toJson()),
            )
            .timeout(timeout);

        if (response.statusCode == 200) {
          final body = jsonDecode(response.body);
          if (body is Map<String, dynamic>) {
            return SunatInvoiceResponse.fromJson(body);
          }
          throw StateError('Esperaba un objeto JSON en la respuesta de SUNAT.');
        }

        throw HttpException(
          'Solicitud fallida: ${response.statusCode} - ${response.body}',
        );
      } on TimeoutException catch (e) {
        if (attempt == maxAttempts - 1) {
          throw HttpException(
            'Timeout connecting to backend: ${e.message ?? "operation timed out"}',
          );
        }
        // Backoff antes del siguiente intento
        await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
        continue;
      } on SocketException catch (e) {
        if (attempt == maxAttempts - 1) {
          throw HttpException('Network error: ${e.message}');
        }
        await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
        continue;
      } catch (e) {
        // Errores no recuperables
        throw HttpException('Error inesperado: $e');
      }
    }
    throw HttpException(
      'No se pudo conectar con el backend tras varios intentos.',
    );
  }

  /// Simple ping to check connectivity to backend (expects JSON {ok:true}).
  Future<bool> ping() async {
    try {
      final pingUri = endpoint.replace(
        path: endpoint.path.contains('send_invoice.php')
            ? endpoint.path.replaceAll(
                RegExp(r'send_invoice.php.*'),
                'ping.php',
              )
            : 'ping.php',
      );
      final response = await http
          .get(pingUri)
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body is Map && body['ok'] == true) return true;
      }
    } on Exception {
      return false;
    }
    return false;
  }
}

class HttpException implements Exception {
  final String message;
  HttpException(this.message);

  @override
  String toString() => 'HttpException: $message';
}
