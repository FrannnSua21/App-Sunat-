import 'dart:convert';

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

  // No repetir un POST sin saber si el servidor ya lo procesó.
  Future<SunatInvoiceResponse> sendInvoice(SunatInvoiceRequest request) async {
    try {
      final response = await http
          .post(
            endpoint,
            headers: {'Content-Type': 'application/json; charset=utf-8'},
            body: jsonEncode(request.toJson()),
          )
          .timeout(timeout);
      if (response.statusCode != 200) {
        throw HttpException(
          'El servidor respondió con HTTP ${response.statusCode}. Verifica el estado del comprobante antes de reenviar.',
        );
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic> || !data.containsKey('success')) {
        throw const FormatException();
      }
      return SunatInvoiceResponse.fromJson(data);
    } on TimeoutException {
      throw HttpException(
        'El servidor tardó demasiado. Verifica el estado antes de reenviar.',
      );
    } on FormatException {
      throw HttpException(
        'Respuesta no válida. Revisa la URL en Ajustes y comprueba el estado antes de reenviar.',
      );
    } on http.ClientException {
      throw HttpException(
        'No se pudo confirmar el envío. Prueba la conexión en Ajustes y verifica el estado antes de reenviar.',
      );
    }
  }

  /// Simple ping to check connectivity to backend (expects JSON {ok:true}).
  Future<bool> ping({Duration timeout = const Duration(seconds: 8)}) async {
    try {
      final pingUri = endpoint.replace(
        path: endpoint.path.contains('send_invoice.php')
            ? endpoint.path.replaceAll(
                RegExp(r'send_invoice.php.*'),
                'ping.php',
              )
            : 'ping.php',
      );
      final response = await http.get(pingUri).timeout(timeout);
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
