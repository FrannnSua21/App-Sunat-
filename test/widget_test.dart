import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aplication_sunat/main.dart';
import 'package:aplication_sunat/models/sunat_invoice.dart';
import 'package:aplication_sunat/services/invoice_store.dart';
import 'package:aplication_sunat/screens/app_theme.dart';

void main() {
  Future<void> start(
    WidgetTester t, {
    double width = 360,
    Map<String, Object> data = const {},
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 740);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues(data);
    await t.pumpWidget(const MyApp());
    expect(find.byType(Skeleton), findsWidgets);
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String text) async {
    await t.ensureVisible(find.text(text).first);
    await t.pumpAndSettle();
    await t.tap(find.text(text).first);
    await t.pumpAndSettle();
  }

  testWidgets(
    'El borrador sobrevive al cambio de pestaña y valida el documento',
    (t) async {
      await start(t, width: 320);
      await tap(t, 'Nuevo comprobante');
      await t.enterText(find.byType(TextFormField).first, '123');
      await tap(t, 'Continuar');
      expect(find.text('Ingresa 11 dígitos'), findsOneWidget);
      await tap(t, 'Inicio');
      await tap(t, 'Crear');
      expect(find.text('123'), findsOneWidget);
    },
  );
  testWidgets('Cuatro pasos y revisión sin enviar', (t) async {
    await start(t);
    await tap(t, 'Crear');
    expect(find.text('Comercial Horizonte S.A.C.'), findsNothing);
    await tap(t, 'Ingresar ejemplo');
    await tap(t, 'Factura');
    for (var i = 0; i < 3; i++) {
      await tap(t, 'Continuar');
    }
    await tap(t, 'Revisar envío');
    expect(find.text('Confirmar envío'), findsOneWidget);
    expect(find.text('Distribuidora del Norte S.A.C.'), findsOneWidget);
    expect(find.text('PEN 800.00'), findsOneWidget);
    expect(find.textContaining('de prueba'), findsNothing);
    await tap(t, 'Volver');
    expect(find.text('Detalle del ítem'), findsOneWidget);
  });
  testWidgets('El ejemplo de boleta protege los cambios y permite limpiar', (
    t,
  ) async {
    await start(t, width: 320);
    await tap(t, 'Crear');
    await t.enterText(find.byType(TextFormField).first, '12345678901');
    await tap(t, 'Ingresar ejemplo');
    await tap(t, 'Boleta');
    await tap(t, 'Cancelar');
    expect(find.text('12345678901'), findsOneWidget);
    await tap(t, 'Ingresar ejemplo');
    await tap(t, 'Boleta');
    await tap(t, 'Reemplazar');
    for (var i = 0; i < 3; i++) {
      await tap(t, 'Continuar');
    }
    await tap(t, 'Revisar envío');
    expect(find.text('B001-1'), findsOneWidget);
    expect(find.text('PEN 59.00'), findsOneWidget);
    await tap(t, 'Volver');
    await t.tap(find.byTooltip('Limpiar formulario'));
    await t.pumpAndSettle();
    expect(find.text('Datos del emisor'), findsOneWidget);
    expect(find.text('Comercial Horizonte S.A.C.'), findsNothing);
  });
  testWidgets('Ajustes valida y persiste el servidor en escritorio', (t) async {
    await start(t, width: 1100);
    expect(find.byType(NavigationRail), findsOneWidget);
    await tap(t, 'Ajustes');
    await tap(t, 'Usar otra dirección');
    await t.enterText(find.byType(TextField), 'invalida');
    await tap(t, 'Guardar cambios');
    expect(find.textContaining('URL válida'), findsOneWidget);
    const url = 'https://example.org/send_invoice.php';
    await t.enterText(find.byType(TextField), url);
    await tap(t, 'Guardar cambios');
    expect((await SharedPreferences.getInstance()).getString('endpoint'), url);
    expect(InvoiceStore().endpoint, url);
    await InvoiceStore().loadEntries();
    expect(InvoiceStore().automatic, isFalse);
    await t.ensureVisible(find.text('Usar conexión automática'));
    await t.pumpAndSettle();
    await tap(t, 'Usar conexión automática');
    expect(InvoiceStore().automatic, isTrue);
    expect(InvoiceStore().endpoint, InvoiceStore.defaultUrl);
    await tap(t, 'Inicio');
  });
  testWidgets('Un rechazo se muestra aunque success sea true', (t) async {
    await start(t);
    final store = InvoiceStore();
    await store.addEntry(
      SentInvoiceEntry(
        request: SunatInvoiceRequest.fromJson({
          'comprobante_serie': 'B001',
          'cliente_razon_social': 'Cliente local',
          'emisor_clave_usuario_secundario': 'privada',
        }),
        response: SunatInvoiceResponse(
          success: true,
          estado: 9,
          mensajeError: 'Rechazado',
        ),
        timestamp: DateTime.now(),
      ),
    );
    await t.pumpAndSettle();
    expect(
      (await SharedPreferences.getInstance()).getString('saved_invoices'),
      isNot(contains('privada')),
    );
    await tap(t, 'Con error (1)');
    await t.enterText(find.byType(TextField), 'xyz');
    await t.pumpAndSettle();
    await tap(t, 'Quitar filtros');
    await tap(t, 'Cliente local');
    expect(find.textContaining('Rechazado'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Borrar historial'));
    await t.pumpAndSettle();
    await tap(t, 'Borrar todo');
    expect(store.entries, isEmpty);
  });
  testWidgets('La IP de ejemplo anterior se sustituye por el servidor local', (
    t,
  ) async {
    await start(
      t,
      data: {'endpoint': 'http://10.114.78.102:8000/send_invoice.php'},
    );
    await tap(t, 'Ajustes');
    expect(find.text('Conexión automática'), findsOneWidget);
    expect(find.text('http://127.0.0.1:8000/send_invoice.php'), findsOneWidget);
    expect(find.text('Copiar URL'), findsOneWidget);
    await tap(t, 'Inicio');
  });
  testWidgets('Historial ilegible conserva los datos', (t) async {
    await start(t, data: {'saved_invoices': 'invalid'});
    expect(find.text('Reintentar'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('saved_invoices'),
      'invalid',
    );
  });
}
