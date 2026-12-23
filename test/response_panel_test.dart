import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aplication_sunat/models/sunat_invoice.dart';
import 'package:aplication_sunat/screens/app_theme.dart';
import 'package:aplication_sunat/screens/sunat_response_panel.dart';

void main() {
  testWidgets('El panel resume la respuesta y permite copiar rutas completas', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 780);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    final data = SunatInvoiceResponse(
      success: true,
      estado: 8,
      estadoMensaje: 'PROCESO TERMINADO',
      descripcion: 'La factura F001-1 ha sido aceptada.',
      hashCpe: 'abcdef12345',
      xmlFile: r'C:\directorio\servidor/xml/20100066603-01-F001-1.XML',
      zipFile: '/xml/20100066603-01-F001-1.ZIP',
      cdrXmlFile: r'C:\servidor\cdr\R-20100066603-01-F001-1.XML',
      cdrZipFile: '/cdr/R-20100066603-01-F001-1.ZIP',
    );
    String? copied;
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = call.arguments['text'];
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await t.pumpWidget(
      MaterialApp(
        theme: UI.theme,
        home: Scaffold(
          body: PageBody([SunatResponsePanel(response: data, failed: false)]),
        ),
      ),
    );
    expect(find.text('Estado 8'), findsOneWidget);
    expect(find.text('20100066603-01-F001-1.XML'), findsOneWidget);
    expect(find.text('R-20100066603-01-F001-1.XML'), findsOneWidget);
    expect(find.text(data.xmlFile!), findsNothing);
    expect(find.text(data.hashCpe!), findsNothing);
    await t.tap(find.text('Comprobante XML'));
    await t.pumpAndSettle();
    expect(find.text(data.xmlFile!), findsOneWidget);
    await t.tap(find.byTooltip('Copiar Ruta del servidor'));
    await t.pumpAndSettle();
    expect(copied, data.xmlFile);
    await t.tap(find.text('Detalles técnicos'));
    await t.pumpAndSettle();
    expect(find.text(data.hashCpe!), findsOneWidget);
    expect(find.text(data.estadoMensaje!), findsOneWidget);
  });
  testWidgets('Sin archivos omite la lista y muestra el código de error', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        theme: UI.theme,
        home: Scaffold(
          body: PageBody([
            SunatResponsePanel(
              response: SunatInvoiceResponse(
                success: false,
                estado: 9,
                codigoError: '112',
              ),
              failed: true,
            ),
          ]),
        ),
      ),
    );
    expect(find.text('Código de error 112'), findsOneWidget);
    expect(find.text('Archivos del servidor'), findsNothing);
  });
}
