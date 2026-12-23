import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/invoice_store.dart';
import 'app_theme.dart';
import 'receipt_view_screen.dart';

class InvoiceListScreen extends StatefulWidget {
  final VoidCallback onCreate;
  const InvoiceListScreen({required this.onCreate, super.key});
  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen>
    with WidgetsBindingObserver {
  final store = InvoiceStore();
  final search = TextEditingController();
  String filter = 'Todos';
  Timer? refresh;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    startSync();
  }

  void startSync() {
    refresh?.cancel();
    unawaited(store.sync());
    refresh = Timer.periodic(const Duration(seconds: 5), (_) => store.sync());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      startSync();
    } else {
      refresh?.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    refresh?.cancel();
    search.dispose();
    super.dispose();
  }

  Future<void> clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Borrar el historial?'),
        content: const Text(
          'Se borrará la copia de este dispositivo, incluidos los registros pendientes. Los comprobantes ya sincronizados seguirán en el servidor y en los demás dispositivos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Borrar todo', style: TextStyle(color: UI.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await store.clear();
      if (mounted) reset();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Notice(
              'No se pudo borrar el historial. Inténtalo de nuevo.',
            ),
          ),
        );
      }
    }
  }

  void reset() => setState(() {
    search.clear();
    filter = 'Todos';
  });
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final all = store.entries;
      final query = search.text.trim().toLowerCase();
      final entries = all
          .where(
            (e) =>
                (filter == 'Todos' || e.status == filter) &&
                '${e.number} ${e.request.clienteRazonSocial} ${e.request.clienteNrodoc} ${e.type}'
                    .toLowerCase()
                    .contains(query),
          )
          .toList();
      final errors = all.where((e) => e.failed).length;
      return ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: Scrollbar(
          thumbVisibility: true,
          child: CustomScrollView(
            primary: true,
            slivers: [
              SliverToBoxAdapter(
                child: frame(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 26),
                      const Row(
                        children: [
                          Icon(Icons.layers_rounded, color: UI.primary),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'SUNAT  /  FACTURACIÓN',
                              style: UI.eyebrow,
                            ),
                          ),
                        ],
                      ),
                      UI.gap,
                      Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: const BoxDecoration(
                          borderRadius: UI.radius,
                          gradient: LinearGradient(
                            colors: [UI.heroStart, UI.heroEnd],
                          ),
                        ),
                        child: Stack(
                          children: [
                            for (int i = 0; i < 6; i++)
                              Positioned(
                                right: -100 + i * 10,
                                top: -125 + i * 10,
                                child: Container(
                                  width: 300 - i * 20,
                                  height: 300 - i * 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white12,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            if (MediaQuery.sizeOf(context).width >= 360 &&
                                MediaQuery.textScalerOf(context).scale(23) <=
                                    26)
                              const Positioned(
                                right: 26,
                                top: 32,
                                child: TransformReceipt(),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'Comprobantes',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 23,
                                      letterSpacing: -.7,
                                    ),
                                  ),
                                  UI.small,
                                  Text(
                                    '${all.length} en total',
                                    style: const TextStyle(
                                      color: UI.softAccent,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: UI.highlight,
                                      foregroundColor: UI.ink,
                                    ),
                                    onPressed: widget.onCreate,
                                    icon: const Icon(Icons.add),
                                    label: const Text('Nuevo comprobante'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          const Expanded(
                            child: Text('Historial', style: UI.heading),
                          ),
                          if (store.canSync)
                            IconButton(
                              tooltip: 'Sincronizar historial',
                              onPressed: store.busy ? null : store.sync,
                              icon: const Icon(
                                Icons.sync_rounded,
                                color: UI.primary,
                              ),
                            ),
                          if (all.isNotEmpty)
                            IconButton(
                              tooltip: 'Borrar historial',
                              onPressed: store.busy ? null : clear,
                              icon: const Icon(
                                Icons.delete_outline,
                                color: UI.muted,
                              ),
                            ),
                        ],
                      ),
                      UI.small,
                      if (store.canSync) ...[
                        Row(
                          children: [
                            Icon(
                              store.online == false
                                  ? Icons.cloud_off_outlined
                                  : store.online == true && !store.pending
                                  ? Icons.cloud_done_outlined
                                  : Icons.cloud_sync_outlined,
                              size: 17,
                              color: store.online == false ? UI.red : UI.muted,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                store.online == false
                                    ? 'Sin conexión al historial. Se volverá a intentar.'
                                    : store.pending || store.online == null
                                    ? 'Sincronizando historial…'
                                    : 'Historial sincronizado',
                                style: UI.caption,
                              ),
                            ),
                          ],
                        ),
                        UI.gap,
                      ] else ...[
                        const Text(
                          'Historial local · Usa la conexión automática para sincronizar.',
                          style: UI.caption,
                        ),
                        UI.gap,
                      ],
                      if (all.isEmpty)
                        const Panel([
                          SizedBox(height: 20),
                          Icon(
                            Icons.inbox_outlined,
                            size: 56,
                            color: UI.primary,
                          ),
                          UI.gap,
                          Text(
                            'Aún no hay comprobantes',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          UI.small,
                          Text(
                            'Aquí verás el resultado de cada envío y podrás consultar sus detalles.',
                            textAlign: TextAlign.center,
                            style: UI.caption,
                          ),
                          SizedBox(height: 20),
                        ])
                      else ...[
                        TextField(
                          controller: search,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Cliente, documento o serie',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Limpiar búsqueda',
                                    onPressed: () => setState(search.clear),
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                        ),
                        UI.small,
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final name in [
                              'Todos',
                              'Enviado',
                              'Con error',
                            ])
                              ChoiceChip(
                                showCheckmark: false,
                                label: Text(
                                  name == 'Con error'
                                      ? 'Con error ($errors)'
                                      : name == 'Enviado'
                                      ? 'Enviados'
                                      : name,
                                ),
                                selected: filter == name,
                                onSelected: (_) =>
                                    setState(() => filter = name),
                              ),
                          ],
                        ),
                        UI.small,
                        if (entries.isEmpty)
                          Panel([
                            const Text(
                              'Sin coincidencias',
                              textAlign: TextAlign.center,
                            ),
                            TextButton(
                              onPressed: reset,
                              child: const Text('Quitar filtros'),
                            ),
                          ]),
                      ],
                    ],
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: entries.length,
                itemBuilder: (ctx, i) {
                  final e = entries[i];
                  return frame(
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Material(
                        color: Colors.white,
                        borderRadius: UI.radius,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReceiptViewScreen(entry: e),
                            ),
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
                                        '${e.type}  ${e.number}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right,
                                      color: UI.muted,
                                    ),
                                  ],
                                ),
                                Text(e.request.clienteRazonSocial),
                                UI.small,
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 6,
                                  children: [
                                    Text(
                                      e.amount,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      DateFormat(
                                        'dd/MM/yyyy',
                                      ).format(e.timestamp),
                                      style: UI.caption,
                                    ),
                                    Text(
                                      e.status,
                                      style: TextStyle(
                                        color: e.failed ? UI.red : UI.success,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SliverToBoxAdapter(child: UI.gap),
            ],
          ),
        ),
      );
    },
  );
  Widget frame(Widget child) => Center(
    child: Container(
      constraints: const BoxConstraints(maxWidth: 780),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: child,
    ),
  );
}

class TransformReceipt extends StatelessWidget {
  const TransformReceipt({super.key});
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: .16,
    child: const Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(Icons.receipt_long_rounded, size: 58, color: UI.softAccent),
        Positioned(
          right: -5,
          bottom: -4,
          child: CircleAvatar(
            radius: 13,
            backgroundColor: UI.highlight,
            child: Icon(Icons.check, size: 18, color: UI.ink),
          ),
        ),
      ],
    ),
  );
}
