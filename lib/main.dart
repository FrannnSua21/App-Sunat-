import 'package:flutter/material.dart';
import 'screens/app_theme.dart';
import 'screens/home_shell.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Comprobantes SUNAT',
    theme: UI.theme,
    home: const HomeShell(),
  );
}
