import 'package:flutter/material.dart';

/// Paleta suave, tipo pastel, inspirada en el azul institucional de
/// SUNAT pero desaturada para un acabado más sereno y moderno.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF5B7FA6); // Azul grisáceo suave
  static const Color primaryLight = Color(0xFF8CA9C9);
  static const Color primaryDark = Color(0xFF3E5A7D);

  static const Color accent = Color(0xFFE2958E); // Terracota / coral suave
  static const Color accentLight = Color(0xFFF2BAB4);

  static const Color success = Color(0xFF7FBF9E);
  static const Color successBg = Color(0xFFEBF6F0);
  static const Color error = Color(0xFFE2958E);
  static const Color errorBg = Color(0xFFFBEDEB);
  static const Color warning = Color(0xFFE8C07D);

  static const Color background = Color(0xFFF7F8FB);
  static const Color surface = Colors.white;
  static const Color surfaceAlt = Color(0xFFF2F4F8);

  static const Color textPrimary = Color(0xFF3B4A5E);
  static const Color textSecondary = Color(0xFF7C8A9C);
  static const Color textMuted = Color(0xFFAEB8C4);

  static const Color border = Color(0xFFE9ECF2);
}

class AppGradients {
  AppGradients._();

  static const LinearGradient primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primary, AppColors.primaryLight],
  );

  static const LinearGradient accent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.accent, AppColors.accentLight],
  );

  static const LinearGradient header = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
  );
}

class AppRadius {
  AppRadius._();
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
}

class AppShadows {
  AppShadows._();

  static List<BoxShadow> soft = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.06),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> button = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.18),
      blurRadius: 14,
      offset: const Offset(0, 5),
    ),
  ];

  static List<BoxShadow> accentButton = [
    BoxShadow(
      color: AppColors.accent.withValues(alpha: 0.20),
      blurRadius: 14,
      offset: const Offset(0, 5),
    ),
  ];
}

/// ThemeData global opcional. Si quieres aplicar estos estilos a toda
/// la app automáticamente, usa `theme: AppTheme.themeData` en tu
/// MaterialApp (main.dart).
class AppTheme {
  AppTheme._();

  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      fontFamily: 'Roboto',
    );
  }
}

/// Fondo con degradado suave reutilizable para pantallas completas.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: AppColors.background),
      child: child,
    );
  }
}

/// AppBar curvo con degradado, usado en todas las pantallas para dar
/// identidad visual consistente.
class AppGradientHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget>? actions;
  final double height;

  const AppGradientHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions,
    this.height = 140,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        left: 20,
        right: 12,
        bottom: 16,
      ),
      decoration: const BoxDecoration(
        gradient: AppGradients.header,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x1F3E5A7D),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}

/// Botón principal con degradado y sombra, con animación al presionar.
class AppGradientButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final Gradient gradient;
  final List<BoxShadow>? shadow;

  const AppGradientButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.loading = false,
    this.gradient = AppGradients.primary,
    this.shadow,
  });

  @override
  State<AppGradientButton> createState() => _AppGradientButtonState();
}

class _AppGradientButtonState extends State<AppGradientButton> {
  double _scale = 1;

  void _setScale(double s) {
    if (widget.onPressed == null) return;
    setState(() => _scale = s);
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null;
    return GestureDetector(
      onTapDown: (_) => _setScale(0.97),
      onTapUp: (_) => _setScale(1),
      onTapCancel: () => _setScale(1),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 54,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: disabled
                ? LinearGradient(
                    colors: [
                      AppColors.textMuted.withValues(alpha: 0.5),
                      AppColors.textMuted.withValues(alpha: 0.5),
                    ],
                  )
                : widget.gradient,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: disabled ? [] : (widget.shadow ?? AppShadows.button),
          ),
          child: Center(
            child: widget.loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                      ],
                      Text(
                        widget.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Botón secundario (outline) con estilo consistente.
class AppOutlineButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;

  const AppOutlineButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon != null
            ? Icon(icon, size: 18, color: color)
            : const SizedBox.shrink(),
        label: Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color.withValues(alpha: 0.35), width: 1.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
      ),
    );
  }
}

/// Tarjeta blanca redondeada con sombra suave, con animación de
/// entrada (fade + slide) para dar sensación de app "viva".
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final int animationIndex;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin = const EdgeInsets.symmetric(vertical: 8),
    this.animationIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return AppFadeIn(
      delayMs: animationIndex * 60,
      child: Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppShadows.soft,
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: child,
      ),
    );
  }
}

/// Título de sección con acento de color, usado dentro de las tarjetas.
class AppSectionTitle extends StatelessWidget {
  final String title;
  final IconData? icon;

  const AppSectionTitle({super.key, required this.title, this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: AppGradients.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: 0.1,
            ),
          ),
        ),
      ],
    );
  }
}

/// Wrapper simple de animación de entrada (fade + slide hacia arriba),
/// sin dependencias externas.
class AppFadeIn extends StatelessWidget {
  final Widget child;
  final int delayMs;
  final Duration duration;

  const AppFadeIn({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.duration = const Duration(milliseconds: 420),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration + Duration(milliseconds: delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        // Aplica un pequeño retardo simulado dentro de la misma curva.
        final adjusted = delayMs == 0
            ? value
            : Curves.easeOutCubic.transform(
                ((value * (duration.inMilliseconds + delayMs)) - delayMs)
                        .clamp(0, duration.inMilliseconds)
                        .toDouble() /
                    duration.inMilliseconds,
              );
        return Opacity(
          opacity: adjusted.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - adjusted.clamp(0.0, 1.0)) * 16),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Chip de estado (éxito / error / pendiente) reutilizable.
class AppStatusChip extends StatelessWidget {
  final String label;
  final bool? success; // null = pendiente/neutral

  const AppStatusChip({super.key, required this.label, required this.success});

  @override
  Widget build(BuildContext context) {
    final Color color = success == null
        ? AppColors.textMuted
        : (success! ? AppColors.success : AppColors.error);
    final Color bg = success == null
        ? AppColors.surfaceAlt
        : (success! ? AppColors.successBg : AppColors.errorBg);
    final IconData icon = success == null
        ? Icons.hourglass_top_rounded
        : (success! ? Icons.check_circle_rounded : Icons.error_rounded);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Decoración estándar para TextFormField / Dropdown, estilo "app
/// moderna": fondo gris muy suave, bordes redondeados, sin bordes
/// duros por defecto y acento de color al enfocar.
InputDecoration appInputDecoration({
  required String label,
  String? hint,
  IconData? icon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: icon != null
        ? Icon(icon, color: AppColors.primary, size: 20)
        : null,
    filled: true,
    fillColor: AppColors.surfaceAlt,
    labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: const BorderSide(color: AppColors.border, width: 1.2),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: const BorderSide(color: AppColors.error, width: 1.4),
    ),
  );
}
