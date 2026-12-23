import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/invoice_store.dart';
import '../services/sunat_api_service.dart';
import 'app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.active});
  final bool active;
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  final store = InvoiceStore();
  late final controller = TextEditingController(text: store.endpoint);
  late bool manual = !store.automatic;
  bool saving = false, checking = false;
  bool? online;
  String? error;
  Timer? retry;
  int generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.active) check();
  }

  @override
  void didUpdateWidget(SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) {
      if (widget.active) {
        check();
      } else {
        cancelCheck();
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.active) return;
    if (state == AppLifecycleState.resumed) {
      check();
    } else {
      cancelCheck();
    }
  }

  void cancelCheck() {
    generation++;
    retry?.cancel();
    checking = false;
  }

  @override
  void dispose() {
    cancelCheck();
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  Future<void> check() async {
    cancelCheck();
    final ticket = generation;
    final endpoint = store.endpoint;
    setState(() => checking = true);
    bool result = false;
    try {
      result = await SunatApiService(
        endpoint: Uri.parse(endpoint),
      ).ping(timeout: const Duration(seconds: 3));
    } on FormatException {
      result = false;
    }
    if (!mounted || ticket != generation || endpoint != store.endpoint) return;
    setState(() {
      online = result;
      checking = false;
    });
    if (store.automatic && widget.active) {
      retry = Timer(Duration(seconds: result ? 20 : 5), check);
    }
  }

  Future<void> save(bool local) async {
    final value = local ? InvoiceStore.defaultUrl : controller.text.trim();
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        value.contains(RegExp(r'\s')) ||
        uri.port > 65535 ||
        uri.port == 0) {
      setState(
        () => error =
            'Ingresa una URL válida con http:// o https:// y el nombre del servidor.',
      );
      return;
    }
    cancelCheck();
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await store.saveEndpoint(value);
      if (!mounted) return;
      setState(() {
        manual = !store.automatic;
        controller.text = store.endpoint;
        online = null;
      });
      if (widget.active) check();
    } catch (_) {
      if (mounted) {
        setState(() => error = 'No se pudo guardar. Revisa el almacenamiento.');
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> copy() async {
    String feedback;
    try {
      await Clipboard.setData(ClipboardData(text: store.endpoint));
      feedback = 'Dirección copiada';
    } catch (_) {
      feedback = 'Selecciona la dirección y cópiala manualmente.';
    }
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(feedback)));
    }
  }

  @override
  Widget build(BuildContext context) => PageBody([
    const Text('PREFERENCIAS', style: UI.eyebrow),
    UI.small,
    const Text('Ajustes', style: UI.heading),
    UI.gap,
    Panel([
      Text(
        store.automatic ? 'Conexión automática' : 'Servidor personalizado',
        style: UI.heading,
      ),
      UI.small,
      if (store.automatic)
        const Text(
          'Chrome y Android por USB usan la misma dirección, aunque cambies de Wi‑Fi.',
          style: UI.caption,
        ),
      UI.gap,
      const Text('DIRECCIÓN EN USO', style: UI.eyebrow),
      UI.small,
      SelectableText(store.endpoint),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: copy,
          icon: const Icon(Icons.copy_rounded),
          label: const Text('Copiar URL'),
        ),
      ),
      if (checking && online == null) const LinearProgressIndicator(),
      if (online != null)
        Notice(
          online!
              ? 'El servidor responde.'
              : store.automatic
              ? 'Abre Iniciar-SUNAT.cmd en tu PC. En Android, conecta el cable USB y autoriza la depuración. Volveremos a comprobar la conexión.'
              : 'Sin conexión. Revisa la dirección del servidor y el servicio ping.php.',
          ok: online!,
        ),
      UI.gap,
      FilledButton.icon(
        onPressed: checking || saving ? null : check,
        icon: const Icon(Icons.refresh),
        label: Text(checking ? 'Comprobando…' : 'Probar conexión'),
      ),
      if (store.endpoint.startsWith('http:')) ...[
        UI.small,
        const Text(
          'Conexión HTTP sin cifrar. Evita enviar datos sensibles.',
          style: UI.caption,
        ),
      ],
    ]),
    UI.gap,
    Panel([
      if (store.automatic && !manual)
        TextButton.icon(
          onPressed: () => setState(() => manual = true),
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Usar otra dirección'),
        ),
      if (manual) ...[
        const Text('Servidor personalizado', style: UI.heading),
        UI.gap,
        TextField(
          controller: controller,
          enabled: !saving,
          onChanged: (_) => setState(() => error = null),
          keyboardType: TextInputType.url,
          maxLines: 3,
          minLines: 1,
          decoration: const InputDecoration(
            labelText: 'URL del servidor',
            prefixIcon: Icon(Icons.link),
          ),
        ),
        UI.gap,
        if (error != null) ...[Notice(error!), UI.gap],
        FilledButton(
          onPressed: saving ? null : () => save(false),
          child: const Text('Guardar cambios'),
        ),
        TextButton(
          onPressed: saving ? null : () => save(true),
          child: const Text('Usar conexión automática'),
        ),
      ],
    ]),
  ]);
}
