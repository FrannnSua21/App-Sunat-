import 'package:flutter/material.dart';
import '../services/invoice_store.dart';
import '../models/sunat_invoice.dart';
import 'app_theme.dart';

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
    final bool? success = res == null ? null : res.success;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppGradientHeader(
              title: 'Recibo',
              subtitle: '${req.comprobanteSerie}-${req.comprobanteCorrelativo}',
              height: 130,
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.receipt_rounded, color: Colors.white),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                children: [
                  // Logo + nombre app
                  AppFadeIn(
                    child: Center(
                      child: Column(
                        children: [
                          Container(
                            width: 78,
                            height: 78,
                            decoration: BoxDecoration(
                              gradient: AppGradients.primary,
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: AppShadows.button,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.receipt_long_rounded,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Api SUNAT franco rojas',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),

                  // Emisor
                  AppCard(
                    animationIndex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppSectionTitle(
                          title: 'Emisor',
                          icon: Icons.apartment_rounded,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          req.emisorRazonSocial,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'RUC: ${req.emisorNrodoc}',
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                        if (req.emisorDireccion.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Dirección: ${req.emisorDireccion}',
                            style: const TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Comprobante / resumen
                  AppCard(
                    animationIndex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: AppSectionTitle(
                                title: 'Comprobante',
                                icon: Icons.description_rounded,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: AppStatusChip(label: status, success: success),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '${req.comprobanteSerie}-${req.comprobanteCorrelativo}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.category_rounded,
                          label: 'Tipo',
                          value: '${req.comprobanteTipodoc} • ${req.comprobanteMoneda}',
                        ),
                        _InfoRow(
                          icon: Icons.person_rounded,
                          label: 'Cliente',
                          value: '${req.clienteRazonSocial} (${req.clienteNrodoc})',
                        ),
                        _InfoRow(
                          icon: Icons.event_rounded,
                          label: 'Fecha',
                          value: '${req.comprobanteFechaEmision} ${req.comprobanteHora}',
                        ),
                        _InfoRow(
                          icon: Icons.payments_rounded,
                          label: 'Forma de pago',
                          value: req.comprobanteFormaPago,
                        ),
                        _InfoRow(
                          icon: Icons.hourglass_bottom_rounded,
                          label: 'Monto pendiente',
                          value:
                              '${req.comprobanteMontoPendiente.toStringAsFixed(2)} ${req.comprobanteMoneda}',
                          isLast: true,
                        ),
                        if (res?.mensajeError != null &&
                            res!.mensajeError!.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _ErrorBox(text: _cleanError(res.mensajeError!)),
                        ],
                      ],
                    ),
                  ),

                  // Detalle
                  AppFadeIn(
                    delayMs: 180,
                    child: const Padding(
                      padding: EdgeInsets.only(top: 6, bottom: 10, left: 4),
                      child: Text(
                        'Detalle',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  ...req.detalle.asMap().entries.map((mapEntry) {
                    final i = mapEntry.key;
                    final d = mapEntry.value;
                    return AppFadeIn(
                      delayMs: 200 + i * 60,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          boxShadow: AppShadows.soft,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.inventory_2_rounded,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    d.descripcion,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${d.cantidad} x ${d.precioUnitario.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${(d.cantidad * d.precioUnitario).toStringAsFixed(2)} ${req.comprobanteMoneda}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  // Total
                  AppFadeIn(
                    delayMs: 260,
                    child: Container(
                      margin: const EdgeInsets.only(top: 4, bottom: 4),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: AppGradients.primary,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        boxShadow: AppShadows.button,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_totalAmount(req).toStringAsFixed(2)} ${req.comprobanteMoneda}',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.monetization_on_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                  AppFadeIn(
                    delayMs: 300,
                    child: const Padding(
                      padding: EdgeInsets.only(bottom: 10, left: 4),
                      child: Text(
                        'Archivos generados',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  AppFadeIn(
                    delayMs: 320,
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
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
                  ),

                  if (res?.mensajeError != null &&
                      res!.mensajeError!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _ErrorBox(text: _cleanError(res.mensajeError!)),
                  ],

                  const SizedBox(height: 16),
                  AppFadeIn(
                    delayMs: 340,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        boxShadow: AppShadows.soft,
                        border: Border.all(color: AppColors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          dividerColor: Colors.transparent,
                        ),
                        child: ExpansionTile(
                          iconColor: AppColors.primary,
                          collapsedIconColor: AppColors.textSecondary,
                          title: const Text(
                            'Detalles completos',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Comprobante: ${req.comprobanteTipodoc} ${req.comprobanteSerie}-${req.comprobanteCorrelativo}',
                                  style: const TextStyle(color: AppColors.textSecondary),
                                ),
                                Text('Moneda: ${req.comprobanteMoneda}',
                                    style: const TextStyle(color: AppColors.textSecondary)),
                                Text('Forma pago: ${req.comprobanteFormaPago}',
                                    style: const TextStyle(color: AppColors.textSecondary)),
                                Text(
                                  'Monto pendiente: ${req.comprobanteMontoPendiente.toStringAsFixed(2)}',
                                  style: const TextStyle(color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Emisor: ${req.emisorRazonSocial} (${req.emisorNrodoc})',
                                  style: const TextStyle(color: AppColors.textSecondary),
                                ),
                                Text('Dirección emisor: ${req.emisorDireccion}',
                                    style: const TextStyle(color: AppColors.textSecondary)),
                                const SizedBox(height: 10),
                                Text(
                                  'Cliente: ${req.clienteRazonSocial} (${req.clienteNrodoc})',
                                  style: const TextStyle(color: AppColors.textSecondary),
                                ),
                                Text('Dirección cliente: ${req.clienteDireccion}',
                                    style: const TextStyle(color: AppColors.textSecondary)),
                                const SizedBox(height: 10),
                                const Text(
                                  'Items:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ...req.detalle.map(
                                  (d) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      '- ${d.codigo} | ${d.descripcion} | ${d.cantidad} ${d.unidad} x ${d.precioUnitario.toStringAsFixed(2)} | IGV:${d.igv.toStringAsFixed(2)} | Tipo tributo:${d.tipoTributo}',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Respuesta del backend:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                if (res != null) ...[
                                  Text('Estado: ${res.estado}',
                                      style: const TextStyle(color: AppColors.textSecondary)),
                                  Text('Estado mensaje: ${res.estadoMensaje}',
                                      style: const TextStyle(color: AppColors.textSecondary)),
                                  if (res.descripcion != null)
                                    Text('Descripcion: ${res.descripcion}',
                                        style: const TextStyle(color: AppColors.textSecondary)),
                                  if (res.nota != null)
                                    Text('Nota: ${res.nota}',
                                        style: const TextStyle(color: AppColors.textSecondary)),
                                  if (res.codigoError != null)
                                    Text('Codigo error: ${res.codigoError}',
                                        style: const TextStyle(color: AppColors.textSecondary)),
                                  if (res.mensajeError != null)
                                    Text('Mensaje error: ${res.mensajeError}',
                                        style: const TextStyle(color: AppColors.textSecondary)),
                                  if (res.hashCpe != null)
                                    Text('Hash CPE: ${res.hashCpe}',
                                        style: const TextStyle(color: AppColors.textSecondary)),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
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
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 11,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      label[0],
                      style: const TextStyle(fontSize: 11, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: Text(
                      fileName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            dir,
            style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isLast;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String text;
  const _ErrorBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.errorBg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.error, fontSize: 12.8),
            ),
          ),
        ],
      ),
    );
  }
}