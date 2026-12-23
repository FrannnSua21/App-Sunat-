import 'package:flutter/material.dart';
import '../services/invoice_store.dart';
import 'app_theme.dart';
import 'invoice_form_screen.dart';
import 'invoice_list_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late Future<void> loading = InvoiceStore().loadEntries();
  int index = 0;
  static const tabs = [
    (Icons.dashboard_outlined, 'Inicio'),
    (Icons.add_box_outlined, 'Crear'),
    (Icons.tune, 'Ajustes'),
  ];
  void select(int i) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => index = i);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: loading,
    builder: (context, snapshot) {
      if (snapshot.hasError &&
          snapshot.connectionState == ConnectionState.done) {
        return Scaffold(
          body: SafeArea(
            child: PageBody([
              const Notice(
                'No se pudo abrir el historial local. Se conservaron los datos. Comprueba el almacenamiento.',
              ),
              UI.gap,
              FilledButton(
                onPressed: () =>
                    setState(() => loading = InvoiceStore().loadEntries()),
                child: const Text('Reintentar'),
              ),
            ]),
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(
          body: SafeArea(child: PageBody([Skeleton(), Skeleton()])),
        );
      }
      final wide = MediaQuery.sizeOf(context).width >= 850;
      final pages = [
        InvoiceListScreen(onCreate: () => select(1)),
        const InvoiceFormScreen(),
        SettingsScreen(active: index == 2),
      ];
      return Scaffold(
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: index,
                onDestinationSelected: select,
                destinations: [
                  for (final t in tabs)
                    NavigationDestination(icon: Icon(t.$1), label: t.$2),
                ],
              ),
        body: SafeArea(
          child: Row(
            children: [
              if (wide)
                NavigationRail(
                  extended: true,
                  minExtendedWidth: 190,
                  selectedIndex: index,
                  onDestinationSelected: select,
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text('SUNAT', style: UI.heading),
                  ),
                  destinations: [
                    for (final t in tabs)
                      NavigationRailDestination(
                        icon: Icon(t.$1),
                        label: Text(t.$2),
                      ),
                  ],
                ),
              Expanded(
                key: const ValueKey("pages"),
                child: IndexedStack(
                  index: index,
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      TickerMode(
                        enabled: index == i,
                        child: PrimaryScrollController(
                          controller: controllers[i],
                          child: pages[i],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  final controllers = List.generate(3, (_) => ScrollController());
  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    super.dispose();
  }
}
