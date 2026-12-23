import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/sunat_invoice.dart';
import 'app_theme.dart';

class SunatResponsePanel extends StatelessWidget {
  const SunatResponsePanel({
    required this.response,
    required this.failed,
    super.key,
  });
  final SunatInvoiceResponse response;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final s = response;
    final description = s.descripcion?.trim() ?? '';
    final message = s.estadoMensaje?.trim() ?? '';

    final summary = description.isNotEmpty ? description : message;
    final details = {
      'Mensaje del servidor': message,
      'Descripción': description,
      'Hash CPE': s.hashCpe?.trim() ?? '',
    }..removeWhere((label, value) => value.isEmpty || value == summary);
    final files = [
      ('Comprobante', 'XML', s.xmlFile),
      ('Comprobante', 'ZIP', s.zipFile),
      ('CDR', 'XML', s.cdrXmlFile),
      ('CDR', 'ZIP', s.cdrZipFile),
    ].where((item) => item.$3?.trim().isNotEmpty == true).toList();
    final color = failed ? UI.red : UI.success;
    return Panel([
      const Text('Respuesta y archivos', style: UI.heading),
      UI.gap,
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: failed ? const Color(0xffffeaf0) : UI.successSurface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  failed
                      ? Icons.error_outline_rounded
                      : Icons.check_circle_rounded,
                  color: color,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    failed ? 'Error de envío' : 'Respuesta de SUNAT',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: color,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (s.estado != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Estado ${s.estado}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
              ],
            ),
            if (summary.isNotEmpty) ...[
              UI.small,
              SelectableText(
                summary,
                style: const TextStyle(color: UI.ink, height: 1.4),
              ),
            ],
            if (s.codigoError?.trim().isNotEmpty == true) ...[
              UI.small,
              SelectableText(
                'Código de error ${s.codigoError}',
                style: const TextStyle(color: UI.red),
              ),
            ],
            if (s.nota?.trim().isNotEmpty == true) ...[
              UI.small,
              SelectableText(s.nota!.trim(), style: UI.caption),
            ],
          ],
        ),
      ),
      if (details.isNotEmpty)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 10),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: const Icon(Icons.data_object_rounded, color: UI.primary),
          title: const Text(
            'Detalles técnicos',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: UI.ink,
            ),
          ),
          children: [
            for (final item in details.entries)
              _CopyValue(label: item.key, value: item.value),
          ],
        ),
      if (files.isNotEmpty) ...[
        if (details.isEmpty) UI.gap,
        const Divider(height: 1, color: UI.line),
        UI.gap,
        Row(
          children: [
            const Expanded(
              child: Text(
                'Archivos del servidor',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: UI.ink,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 9),
              decoration: BoxDecoration(
                color: UI.softAccent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${files.length}',
                style: const TextStyle(
                  color: UI.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        UI.small,
        const Text(
          'Selecciona un archivo para ver y copiar su ruta.',
          style: UI.caption,
        ),
        UI.gap,
        LayoutBuilder(
          builder: (context, box) {
            final two =
                box.maxWidth >= 580 &&
                MediaQuery.textScalerOf(context).scale(14) <= 16;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final file in files)
                  SizedBox(
                    width: two ? (box.maxWidth - 10) / 2 : box.maxWidth,
                    child: _ServerFile(
                      title: file.$1,
                      format: file.$2,
                      path: file.$3!,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ]);
  }
}

class _ServerFile extends StatelessWidget {
  const _ServerFile({
    required this.title,
    required this.format,
    required this.path,
  });
  final String title, format, path;
  @override
  Widget build(BuildContext context) {
    final xml = format == 'XML';
    final name = path.split(RegExp(r'[/\\]')).last;
    final outline = RoundedRectangleBorder(
      side: const BorderSide(color: UI.line),
      borderRadius: BorderRadius.circular(14),
    );
    return ExpansionTile(
      key: ValueKey(path),
      shape: outline,
      collapsedShape: outline,
      tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      leading: Container(
        width: 40,
        height: 44,
        decoration: BoxDecoration(
          color: xml ? UI.softAccent : const Color(0xfffff1ce),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              xml ? Icons.code_rounded : Icons.folder_zip_outlined,
              size: 19,
              color: xml ? UI.primary : const Color(0xff815007),
            ),
            Text(
              format,
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: xml ? UI.primary : const Color(0xff815007),
              ),
            ),
          ],
        ),
      ),
      title: Text(
        '$title $format',
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: UI.ink,
        ),
      ),
      subtitle: Text(
        name,
        style: UI.caption.copyWith(fontSize: 12),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      children: [_CopyValue(label: 'Ruta del servidor', value: path)],
    );
  }
}

class _CopyValue extends StatelessWidget {
  const _CopyValue({required this.label, required this.value});
  final String label, value;
  Future<void> copy(BuildContext context) async {
    String message;
    try {
      await Clipboard.setData(ClipboardData(text: value));
      message = label == 'Ruta del servidor' ? 'Ruta copiada' : 'Texto copiado';
    } catch (_) {
      message = 'Selecciona el texto para copiarlo manualmente.';
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 6),
    padding: const EdgeInsets.fromLTRB(12, 0, 4, 12),
    decoration: BoxDecoration(
      color: UI.paper,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: UI.caption)),
            IconButton(
              tooltip: 'Copiar $label',
              onPressed: () => copy(context),
              icon: const Icon(Icons.copy_rounded, size: 18, color: UI.primary),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: SelectableText(
            value,
            style: const TextStyle(color: UI.ink, fontSize: 13, height: 1.4),
          ),
        ),
      ],
    ),
  );
}
