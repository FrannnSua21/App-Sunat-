import 'package:flutter/material.dart';
import '../services/invoice_store.dart';
import 'app_theme.dart';
import 'sunat_response_panel.dart';

class ReceiptViewScreen extends StatelessWidget {
  const ReceiptViewScreen({
    required this.entry,
    this.saveFailed = false,
    super.key,
  });
  final SentInvoiceEntry entry;
  final bool saveFailed;

  @override
  Widget build(BuildContext context) {
    final r = entry.request, s = entry.response;
    return Scaffold(
      appBar: AppBar(title: const Text('Comprobante')),
      body: SafeArea(
        child: PageBody([
          if (saveFailed) ...[
            const Notice(
              'Se recibió una respuesta, pero no se guardó el historial. Conserva estos datos y verifica el estado antes de reenviar.',
            ),
            UI.gap,
          ],
          Panel([
            Text(entry.type.toUpperCase(), style: UI.eyebrow),
            UI.small,
            SelectableText(entry.number, style: UI.heading),
            UI.gap,
            Notice(
              entry.failed
                  ? 'Error de envío. ${s?.mensajeError?.trim().isNotEmpty == true ? s!.mensajeError : s?.estadoMensaje ?? "Revisa los datos del comprobante."}'
                  : entry.status,
              ok: !entry.failed,
            ),
            UI.gap,
            info(
              'Emisión',
              '${r.comprobanteFechaEmision} · ${r.comprobanteHora}',
            ),
            info('Vencimiento', r.comprobanteFechaVencimiento),
            info(
              'Emisor',
              '${r.emisorRazonSocial} · ${r.emisorNrodoc}\n${r.emisorDireccion}',
            ),
            info(
              'Cliente',
              '${r.clienteRazonSocial} · ${r.clienteNrodoc}\n${r.clienteDireccion}',
            ),
            info('Forma de pago', r.comprobanteFormaPago),
            if (r.comprobanteFormaPago == 'Credito')
              info(
                'Pendiente',
                '${r.comprobanteMoneda} ${r.comprobanteMontoPendiente.toStringAsFixed(2)}',
              ),
          ]),
          UI.gap,
          Panel([
            const Text('Detalle', style: UI.heading),
            UI.gap,
            for (final d in r.detalle)
              info(
                '${d.codigo} · ${d.descripcion}',
                '${d.cantidad} ${d.unidad} × ${d.precioUnitario.toStringAsFixed(2)} = ${(d.cantidad * d.precioUnitario).toStringAsFixed(2)}\nIGV: ${d.igv.toStringAsFixed(2)}',
              ),
            const Divider(),
            UI.small,
            const Text('TOTAL', style: UI.eyebrow),
            SelectableText(entry.amount, style: UI.heading),
          ]),
          if (s != null) ...[
            UI.gap,
            SunatResponsePanel(response: s, failed: entry.failed),
          ],
        ]),
      ),
    );
  }

  Widget info(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: UI.caption),
        SelectableText(value),
      ],
    ),
  );
}
