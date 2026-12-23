import 'package:flutter/material.dart';

abstract final class UI {
  static const ink = Color(0xff191d42),
      muted = Color(0xff555e79),
      primary = Color(0xff4944ce),
      softAccent = Color(0xffe2e4ff),
      paper = Color(0xfff5f6ff),
      line = Color(0xffdfe2f3),
      heroStart = Color(0xff242259),
      heroEnd = Color(0xff5146d7),
      highlight = Color(0xffffcf68),
      success = Color(0xff126345),
      successSurface = Color(0xffddf8eb),
      red = Color(0xffb42248);
  static const gap = SizedBox(height: 16), small = SizedBox(height: 8);
  static const radius = BorderRadius.all(Radius.circular(18));
  static const heading = TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w800,
    letterSpacing: -.6,
    color: ink,
  );
  static const caption = TextStyle(fontSize: 13, color: muted);
  static const eyebrow = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.3,
    color: primary,
  );
  static ThemeData get theme {
    final scheme = ColorScheme.fromSeed(seedColor: primary).copyWith(
      primary: primary,
      onPrimary: Colors.white,
      secondaryContainer: softAccent,
      onSecondaryContainer: ink,
      surface: Colors.white,
      onSurface: ink,
      error: red,
    );
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: Color(0xffb9bdd8)),
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        centerTitle: false,
        titleTextStyle: heading,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        height: 72,
        indicatorColor: softAccent,
      ),
      scrollbarTheme: const ScrollbarThemeData(
        thickness: WidgetStatePropertyAll(6),
        thumbColor: WidgetStatePropertyAll(Color(0x994944ce)),
        radius: Radius.circular(6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        prefixIconColor: primary,
        labelStyle: caption,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorMaxLines: 3,
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: UI.radius,
      border: Border.all(color: UI.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class PageBody extends StatelessWidget {
  const PageBody(this.children, {super.key, this.controller});
  final List<Widget> children;
  final ScrollController? controller;
  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
    child: Scrollbar(
      controller: controller,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: controller,
        primary: controller == null,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class Notice extends StatelessWidget {
  const Notice(this.message, {this.ok = false, super.key});
  final String message;
  final bool ok;
  @override
  Widget build(BuildContext context) {
    final color = ok ? UI.success : UI.red;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ok ? UI.successSurface : const Color(0xffffeaf0),
          borderRadius: UI.radius,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              ok ? Icons.check_circle_outline : Icons.error_outline,
              color: color,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Skeleton extends StatefulWidget {
  const Skeleton({super.key});
  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  late final pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 780),
    lowerBound: .38,
  )..repeat(reverse: true);
  @override
  void dispose() {
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Cargando',
    liveRegion: true,
    child: FadeTransition(
      opacity: MediaQuery.disableAnimationsOf(context)
          ? const AlwaysStoppedAnimation(1.0)
          : pulse,
      child: Column(
        children: [
          for (final height in [24.0, 86.0, 52.0])
            Container(
              height: height,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: const BoxDecoration(
                color: UI.line,
                borderRadius: UI.radius,
              ),
            ),
        ],
      ),
    ),
  );
}
