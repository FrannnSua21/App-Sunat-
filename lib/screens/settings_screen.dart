import 'package:flutter/material.dart';
import '../services/sunat_api_service.dart';
import 'app_theme.dart';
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
  bool? _lastOk; // null = sin probar, true/false = resultado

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
        _lastOk = ok;
      });
    } catch (e) {
      setState(() {
        _msg = 'Error: $e';
        _lastOk = false;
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
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppGradientHeader(
              title: 'Ajustes',
              subtitle: 'Configura la conexión con tu backend',
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.tune_rounded, color: Colors.white),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                children: [
                  AppCard(
                    animationIndex: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppSectionTitle(
                          title: 'Backend / API',
                          icon: Icons.dns_rounded,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _backendController,
                          decoration: appInputDecoration(
                            label: 'Backend URL',
                            hint: 'http://host:puerto/send_invoice.php',
                            icon: Icons.link_rounded,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: AppGradientButton(
                                label: _testing ? 'Probando...' : 'Probar',
                                icon: Icons.wifi_tethering_rounded,
                                loading: _testing,
                                onPressed: _testing ? null : _test,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppGradientButton(
                                label: 'Guardar',
                                icon: Icons.save_rounded,
                                gradient: AppGradients.accent,
                                shadow: AppShadows.accentButton,
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      backgroundColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      content: const Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle_rounded,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                          SizedBox(width: 8),
                                          Text('Guardado (temporal)'),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: _msg == null
                              ? const SizedBox.shrink()
                              : Padding(
                                  key: ValueKey(_msg),
                                  padding: const EdgeInsets.only(top: 16),
                                  child: AppStatusChip(
                                    label: _msg!,
                                    success: _lastOk,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  AppCard(
                    animationIndex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppSectionTitle(
                          title: 'Historial',
                          icon: Icons.history_rounded,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Consulta todas las facturas que has enviado desde este dispositivo.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        AppOutlineButton(
                          label: 'Ver facturas guardadas',
                          icon: Icons.list_alt_rounded,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const InvoiceListScreen(),
                              ),
                            );
                          },
                        ),
                      ],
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
}
