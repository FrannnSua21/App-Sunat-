import 'package:flutter/material.dart';
import '../services/invoice_store.dart';
import '../models/sunat_invoice.dart';

class ReceiptViewScreen extends StatelessWidget {
  final SentInvoiceEntry entry;
  const ReceiptViewScreen({super.key, required this.entry});

  String _basename(String path) {
    if (path.isEmpty) return '';
    final segments = path.replaceAll('\\', '/').split('/');
    return segments.isNotEmpty ? segments.last : path;
  }

  @override
  Widget build(BuildContext context) {
    final req = entry.request;
    final res = entry.response;
    final status = res?.estadoMensaje ?? 'Pendiente';

    Color statusColor;
    if (res == null) {
      statusColor = Colors.grey;
    } else if (res.success) {
      statusColor = const Color(0xFF007A3D); // verde SUNAT-like
    } else {
      statusColor = Colors.red;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Recibo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: Colors.deepPurple,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.receipt_long,
                        size: 44,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Api SUNAT franco rojas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // Issuer / Emisor info
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emisor',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(req.emisorRazonSocial),
                    const SizedBox(height: 4),
                    Text('RUC: ${req.emisorNrodoc}'),
                    const SizedBox(height: 4),
                    if (req.emisorDireccion.isNotEmpty)
                      Text('Dirección: ${req.emisorDireccion}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Summary card (clean, clipped to avoid overlays)
            Card(
              elevation: 2,
              clipBehavior: Clip.hardEdge,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Comprobante',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Chip(
                            label: Text(
                              status,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            backgroundColor: statusColor.withValues(
                              alpha: 0.12,
                            ),
                            avatar: CircleAvatar(
                              backgroundColor: statusColor,
                              child: Icon(
                                res?.success == true
                                    ? Icons.check
                                    : Icons.error,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${req.comprobanteSerie}-${req.comprobanteCorrelativo}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tipo: ${req.comprobanteTipodoc} • Moneda: ${req.comprobanteMoneda}',
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Cliente: ${req.clienteRazonSocial} (${req.clienteNrodoc})',
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Fecha: ${req.comprobanteFechaEmision} ${req.comprobanteHora}',
                    ),
                    const SizedBox(height: 6),
                    Text('Forma de pago: ${req.comprobanteFormaPago}'),
                    const SizedBox(height: 6),
                    Text(
                      'Monto pendiente: ${req.comprobanteMontoPendiente.toStringAsFixed(2)} ${req.comprobanteMoneda}',
                    ),

                    if (res?.mensajeError != null &&
                        res!.mensajeError!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Text(
                          _cleanError(res.mensajeError!),
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            Text('Detalle', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),

            // Detail items as small cards
            ...req.detalle.map((d) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: Material(
                  elevation: 1,
                  borderRadius: BorderRadius.circular(10),
                  child: ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.inventory,
                        color: Colors.deepPurple,
                      ),
                    ),
                    title: Text(
                      d.descripcion,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${d.cantidad} x ${d.precioUnitario.toStringAsFixed(2)}',
                    ),
                    trailing: Text(
                      '${(d.cantidad * d.precioUnitario).toStringAsFixed(2)} ${req.comprobanteMoneda}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 12),

            // Total and summary box
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_totalAmount(req).toStringAsFixed(2)} ${req.comprobanteMoneda}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.monetization_on,
                      color: Colors.deepPurple,
                      size: 32,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),
            Text(
              'Archivos generados',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),

            // Files shown as compact blocks with filename and directory
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (res?.xmlFile != null)
                  _fileBlock(
                    context,
                    'XML',
                    _basename(res!.xmlFile ?? ''),
                    res.xmlFile ?? '',
                  ),
                if (res?.zipFile != null)
                  _fileBlock(
                    context,
                    'ZIP',
                    _basename(res!.zipFile ?? ''),
                    res.zipFile ?? '',
                  ),
                if (res?.cdrXmlFile != null)
                  _fileBlock(
                    context,
                    'CDR XML',
                    _basename(res!.cdrXmlFile ?? ''),
                    res.cdrXmlFile ?? '',
                  ),
                if (res?.cdrZipFile != null)
                  _fileBlock(
                    context,
                    'CDR ZIP',
                    _basename(res!.cdrZipFile ?? ''),
                    res.cdrZipFile ?? '',
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Show concise error message only (no SOAP dump)
            if (res?.mensajeError != null && res!.mensajeError!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  _cleanError(res.mensajeError!),
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Detalles completos (request + response)
            ExpansionTile(
              title: const Text('Detalles completos'),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Comprobante: ${req.comprobanteTipodoc} ${req.comprobanteSerie}-${req.comprobanteCorrelativo}',
                      ),
                      Text('Moneda: ${req.comprobanteMoneda}'),
                      Text('Forma pago: ${req.comprobanteFormaPago}'),
                      Text(
                        'Monto pendiente: ${req.comprobanteMontoPendiente.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Emisor: ${req.emisorRazonSocial} (${req.emisorNrodoc})',
                      ),
                      Text('Dirección emisor: ${req.emisorDireccion}'),
                      const SizedBox(height: 8),
                      Text(
                        'Cliente: ${req.clienteRazonSocial} (${req.clienteNrodoc})',
                      ),
                      Text('Dirección cliente: ${req.clienteDireccion}'),
                      const SizedBox(height: 8),
                      const Text('Items:'),
                      const SizedBox(height: 6),
                      ...req.detalle.map(
                        (d) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '- ${d.codigo} | ${d.descripcion} | ${d.cantidad} ${d.unidad} x ${d.precioUnitario.toStringAsFixed(2)} | IGV:${d.igv.toStringAsFixed(2)} | Tipo tributo:${d.tipoTributo}',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text('Respuesta del backend:'),
                      const SizedBox(height: 6),
                      if (res != null) ...[
                        Text('Estado: ${res.estado}'),
                        Text('Estado mensaje: ${res.estadoMensaje}'),
                        if (res.descripcion != null)
                          Text('Descripcion: ${res.descripcion}'),
                        if (res.nota != null) Text('Nota: ${res.nota}'),
                        if (res.codigoError != null)
                          Text('Codigo error: ${res.codigoError}'),
                        if (res.mensajeError != null)
                          Text('Mensaje error: ${res.mensajeError}'),
                        if (res.hashCpe != null)
                          Text('Hash CPE: ${res.hashCpe}'),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double _totalAmount(SunatInvoiceRequest req) {
    double sum = 0.0;
    for (final d in req.detalle) {
      sum += (d.cantidad * d.precioUnitario);
    }
    return sum;
  }

  String _dirname(String fullPath) {
    if (fullPath.isEmpty) return '';
    final p = fullPath.replaceAll('\\', '/');
    final parts = p.split('/');
    if (parts.length <= 1) return fullPath;
    return parts.sublist(0, parts.length - 1).join('/');
  }

  String _cleanError(String raw) {
    // Intenta devolver la parte corta del error. Si contiene 'Detalle:' mostrar desde ahí; sino full.
    try {
      if (raw.contains('Detalle:')) {
        final i = raw.indexOf('Detalle:');
        return raw.substring(i).replaceAll('\n', ' ');
      }
      return raw.split('\n').first;
    } catch (e) {
      return raw;
    }
  }

  Widget _fileBlock(
    BuildContext context,
    String label,
    String fileName,
    String fullPath,
  ) {
    final dir = _dirname(fullPath);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InputChip(
          avatar: CircleAvatar(child: Text(label[0])),
          label: Text(fileName, overflow: TextOverflow.ellipsis),
          onPressed: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(label),
                content: SelectableText(fullPath),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Cerrar'),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            dir,
            style: const TextStyle(fontSize: 11, color: Colors.black54),
          ),
        ),
      ],
    );
  }
}
