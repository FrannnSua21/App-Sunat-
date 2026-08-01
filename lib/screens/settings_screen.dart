import 'package:flutter/material.dart';
import '../services/sunat_api_service.dart';
import 'invoice_list_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _backendController = TextEditingController();
  final _apiService = SunatApiService(
    endpoint: Uri.parse('http://10.114.78.102:8000/send_invoice.php'),
  );
  bool _testing = false;
  String? _msg;

  @override
  void initState() {
    super.initState();
    _backendController.text = 'http://10.114.78.102:8000/send_invoice.php';
  }

  @override
  void dispose() {
    _backendController.dispose();
    super.dispose();
  }

  Future<void> _test() async {
    setState(() {
      _testing = true;
      _msg = null;
    });
    try {
      final uri = Uri.parse(_backendController.text.trim());
      _apiService.updateEndpoint(uri);
      final ok = await _apiService.ping();
      setState(() {
        _msg = ok ? 'Conexión OK' : 'No se pudo conectar';
      });
    } catch (e) {
      setState(() {
        _msg = 'Error: $e';
      });
    } finally {
      setState(() {
        _testing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _backendController,
              decoration: const InputDecoration(labelText: 'Backend URL'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton(
                  onPressed: _testing ? null : _test,
                  child: _testing
                      ? const CircularProgressIndicator()
                      : const Text('Probar'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Guardado (temporal)')),
                    );
                  },
                  child: const Text('Guardar'),
                ),
              ],
            ),
            if (_msg != null) ...[const SizedBox(height: 12), Text(_msg!)],
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.list),
              label: const Text('Ver facturas guardadas'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const InvoiceListScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
