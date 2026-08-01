import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/invoice_store.dart';
import 'receipt_view_screen.dart';

class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen> {
  final InvoiceStore _store = InvoiceStore();

  @override
  void initState() {
    super.initState();
    _store.addListener(_onChange);
  }

  @override
  void dispose() {
    _store.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final entries = _store.entries;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Facturas enviadas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Confirmar'),
                  content: const Text('Borrar todas las entradas?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () {
                        _store.clear();
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Borrar'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: entries.isEmpty
          ? const Center(child: Text('No hay facturas enviadas aún.'))
          : ListView.builder(
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final e = entries[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepPurple,
                      child: Text(
                        DateFormat('dd').format(e.timestamp),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      '${e.request.comprobanteSerie}-${e.request.comprobanteCorrelativo}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.request.clienteRazonSocial,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('yyyy-MM-dd HH:mm').format(e.timestamp),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    trailing: Icon(
                      e.response?.success == true
                          ? Icons.check_circle
                          : Icons.error,
                      color: e.response?.success == true
                          ? const Color(0xFF007A3D)
                          : Colors.red,
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReceiptViewScreen(entry: e),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
