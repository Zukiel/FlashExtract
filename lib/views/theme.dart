import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Warm Pastel Yellow & Cream Light Surfaces
  static const Color background = Color(0xFFFDFBF4); // soft ivory-cream canvas
  static const Color surface = Color(0xFFF7F2E2); // pastel butter sidebar/panels
  static const Color surfaceElevated = Color(0xFFFFFDF7); // crisp matte cards
  static const Color surfaceAlt = Color(0xFFEFE7CE); // warm sand pills/tracks
  static const Color surfaceHighlight = Color(0xFFFAF0D1); // pastel yellow hover

  // Hairlines & Borders
  static const Color border = Color(0xFFE5DCC2);
  static const Color borderStrong = Color(0xFFD0C39E);

  // Pastel Matte Yellow Accents
  static const Color accent = Color(0xFFE8C55A); // primary pastel butter-gold
  static const Color accentHover = Color(0xFFF0D16E); // warm sunlit hover
  static const Color accentPressed = Color(0xFFD4AF42); // tactile pressed gold
  static const Color accentMuted = Color(0xFFF7EBC3); // toggled pastel lemon fill
  static const Color accentBorder = Color(0xFFC9A236); // active/hover border
  static const Color accentInk = Color(0xFF7A580C); // high-contrast ochre text
  static const Color onAccent = Color(0xFF181611); // matte charcoal-black ink

  // High-Contrast Matte Charcoal Typography
  static const Color ink = Color(0xFF181611); // primary text / icons
  static const Color textSecondary = Color(0xFF5C5749);
  static const Color textTertiary = Color(0xFF8C8574);

  // Semantic & Deck Accents
  static const Color easy = Color(0xFF3B6BB5);
  static const Color easyTint = Color(0xFFE8F0FC);
  static const Color hard = Color(0xFF8E4CA6);
  static const Color hardTint = Color(0xFFF4E9F8);

  static const Color success = Color(0xFF3E8E6E);
  static const Color error = Color(0xFFC43830);

  // Pastel Yellow Note / File Card Tokens
  static const Color paper = Color(0xFFFCF3D4);
  static const Color paperBorder = Color(0xFFDFC472);
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.accent,
    onPrimary: AppColors.onAccent,
    primaryContainer: AppColors.accentMuted,
    onPrimaryContainer: AppColors.ink,
    secondary: AppColors.textSecondary,
    onSecondary: AppColors.surfaceElevated,
    surface: AppColors.surfaceElevated,
    onSurface: AppColors.ink,
    surfaceTint: Colors.transparent,
    outline: AppColors.borderStrong,
    outlineVariant: AppColors.border,
    error: AppColors.error,
    onError: Colors.white,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Inter',
    fontFamilyFallback: const [
      'SF Pro Text',
      'Helvetica Neue',
      'Roboto',
      'Arial',
    ],
    splashFactory: NoSplash.splashFactory,
    highlightColor: AppColors.accent.withValues(alpha: 0.16),
    hoverColor: AppColors.accent.withValues(alpha: 0.12),
    dividerColor: AppColors.border,
    iconTheme: const IconThemeData(color: AppColors.textSecondary),
  );

  final shape12 = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(shape12),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.surface.withValues(alpha: 0.6);
          }
          if (states.contains(WidgetState.selected)) {
            return AppColors.accent;
          }
          if (states.contains(WidgetState.pressed)) {
            return AppColors.accentMuted;
          }
          if (states.contains(WidgetState.hovered)) {
            return AppColors.surfaceHighlight;
          }
          return AppColors.surfaceElevated;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.textTertiary;
          }
          return AppColors.ink;
        }),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(color: AppColors.accentBorder, width: 1.3);
          }
          if (states.contains(WidgetState.hovered)) {
            return const BorderSide(color: AppColors.accentBorder, width: 1.25);
          }
          return const BorderSide(color: AppColors.borderStrong);
        }),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStatePropertyAll(shape12),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.accent.withValues(alpha: 0.45);
          }
          if (states.contains(WidgetState.pressed)) {
            return AppColors.accentPressed;
          }
          if (states.contains(WidgetState.hovered)) {
            return AppColors.accentHover;
          }
          return AppColors.accent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.onAccent.withValues(alpha: 0.5);
          }
          return AppColors.onAccent;
        }),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return BorderSide.none;
          }
          if (states.contains(WidgetState.hovered)) {
            return const BorderSide(color: AppColors.ink, width: 1.2);
          }
          return const BorderSide(color: AppColors.accentBorder, width: 1.1);
        }),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(shape12),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.accentMuted;
          }
          if (states.contains(WidgetState.pressed)) {
            return AppColors.accentMuted;
          }
          if (states.contains(WidgetState.hovered)) {
            return AppColors.surfaceHighlight;
          }
          return AppColors.surfaceElevated;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.textTertiary;
          }
          return AppColors.ink;
        }),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const BorderSide(color: AppColors.accentBorder, width: 1.3);
          }
          if (states.contains(WidgetState.hovered)) {
            return const BorderSide(color: AppColors.accentBorder, width: 1.25);
          }
          return const BorderSide(color: AppColors.borderStrong);
        }),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(shape12),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return AppColors.accentMuted;
          }
          if (states.contains(WidgetState.hovered)) {
            return AppColors.surfaceHighlight;
          }
          return Colors.transparent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return AppColors.textTertiary;
          }
          if (states.contains(WidgetState.hovered)) {
            return AppColors.accentInk;
          }
          return AppColors.ink;
        }),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.accentMuted;
          }
          if (states.contains(WidgetState.pressed)) {
            return AppColors.accentMuted;
          }
          if (states.contains(WidgetState.hovered)) {
            return AppColors.surfaceHighlight;
          }
          return Colors.transparent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected) ||
              states.contains(WidgetState.hovered)) {
            return AppColors.ink;
          }
          return AppColors.textSecondary;
        }),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceElevated,
      hoverColor: AppColors.surfaceHighlight,
      labelStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.textTertiary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.borderStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.borderStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accentBorder, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.borderStrong),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: const TextStyle(color: AppColors.background, fontSize: 13),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.accentBorder),
      ),
      elevation: 0,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.borderStrong),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.borderStrong),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfaceElevated,
      selectedColor: AppColors.accentMuted,
      checkmarkColor: AppColors.ink,
      labelStyle: const TextStyle(color: AppColors.ink, fontSize: 12),
      secondaryLabelStyle: const TextStyle(
        color: AppColors.ink,
        fontSize: 12,
      ),
      side: const BorderSide(color: AppColors.borderStrong),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.accent
            : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(AppColors.onAccent),
      side: const BorderSide(color: AppColors.borderStrong, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.accentInk
            : AppColors.borderStrong,
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: const TextStyle(color: AppColors.background, fontSize: 11),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.dragged)) {
          return AppColors.accentBorder;
        }
        return AppColors.ink.withValues(alpha: 0.18);
      }),
      radius: const Radius.circular(8),
    ),
  );
}

/// Matte pastel card container with warm yellow hover highlight, border illumination,
/// subtle upward lift, and tactile press state.
class MatteHoverCard extends StatefulWidget {
  final Widget Function(BuildContext context, bool isHovered) builder;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final bool isSelected;
  final Color? baseColor;
  final Color? hoverColor;
  final Color? selectedColor;
  final Color? baseBorderColor;
  final bool liftOnHover;

  const MatteHoverCard({
    super.key,
    required this.builder,
    this.onTap,
    this.padding,
    this.borderRadius = 14,
    this.isSelected = false,
    this.baseColor,
    this.hoverColor,
    this.selectedColor,
    this.baseBorderColor,
    this.liftOnHover = true,
  });

  @override
  State<MatteHoverCard> createState() => _MatteHoverCardState();
}

class _MatteHoverCardState extends State<MatteHoverCard> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.isSelected
        ? (widget.selectedColor ?? AppColors.accentMuted)
        : _pressed
            ? AppColors.accentMuted
            : _hovered
                ? (widget.hoverColor ?? AppColors.surfaceHighlight)
                : (widget.baseColor ?? AppColors.surfaceElevated);

    final borderColor = widget.isSelected
        ? AppColors.accentBorder
        : _hovered
            ? AppColors.accentBorder
            : (widget.baseBorderColor ?? AppColors.border);

    final double offsetY =
        (widget.liftOnHover && _hovered && !_pressed) ? -2.0 : 0.0;

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap != null
            ? (_) => setState(() => _pressed = true)
            : null,
        onTapUp: widget.onTap != null
            ? (_) => setState(() => _pressed = false)
            : null,
        onTapCancel: widget.onTap != null
            ? () => setState(() => _pressed = false)
            : null,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, offsetY, 0),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: borderColor,
              width: (widget.isSelected || _hovered) ? 1.3 : 1.0,
            ),
            boxShadow: (_hovered || widget.isSelected)
                ? [
                    BoxShadow(
                      color: AppColors.accentBorder.withValues(alpha: 0.14),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : const [],
          ),
          child: widget.builder(context, _hovered),
        ),
      ),
    );
  }
}

/// Matte pastel toggle/action button with distinct idle, hovered, pressed, and toggled states.
class MatteToggleButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool isToggled;
  final bool isPrimary;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double fontSize;
  final double letterSpacing;

  const MatteToggleButton({
    super.key,
    required this.label,
    this.icon,
    this.isToggled = false,
    this.isPrimary = false,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    this.borderRadius = 12,
    this.fontSize = 11,
    this.letterSpacing = 0.8,
  });

  @override
  State<MatteToggleButton> createState() => _MatteToggleButtonState();
}

class _MatteToggleButtonState extends State<MatteToggleButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool filled = widget.isToggled || widget.isPrimary;
    final bool disabled = widget.onTap == null;

    final Color bg;
    final Color fg;
    final Color border;

    if (disabled) {
      bg = AppColors.surface;
      fg = AppColors.textTertiary;
      border = AppColors.border;
    } else if (filled) {
      bg = _pressed
          ? AppColors.accentPressed
          : _hovered
              ? AppColors.accentHover
              : AppColors.accent;
      fg = AppColors.onAccent;
      border = _hovered ? AppColors.ink : AppColors.accentBorder;
    } else {
      bg = _pressed
          ? AppColors.accentMuted
          : _hovered
              ? AppColors.surfaceHighlight
              : AppColors.surfaceElevated;
      fg = AppColors.ink;
      border = _hovered ? AppColors.accentBorder : AppColors.borderStrong;
    }

    return MouseRegion(
      cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
        onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
        onTapCancel: disabled ? null : () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(
            0,
            (!disabled && _hovered && !_pressed) ? -1.0 : 0.0,
            0,
          ),
          padding: widget.padding,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(color: border, width: 1.2),
            boxShadow: (!disabled && (_hovered || widget.isToggled))
                ? [
                    BoxShadow(
                      color: AppColors.accentBorder.withValues(
                        alpha: filled ? 0.22 : 0.14,
                      ),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : const [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: widget.fontSize + 4, color: fg),
                const SizedBox(width: 7),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w600,
                  letterSpacing: widget.letterSpacing,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hoverable icon button with warm pastel yellow highlight feedback.
class MatteIconAction extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final double size;
  final Color? color;
  final Color? hoverColor;

  const MatteIconAction({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.size = 17,
    this.color,
    this.hoverColor,
  });

  @override
  State<MatteIconAction> createState() => _MatteIconActionState();
}

class _MatteIconActionState extends State<MatteIconAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final child = MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.accentMuted : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hovered ? AppColors.accentBorder : Colors.transparent,
            ),
          ),
          child: Icon(
            widget.icon,
            size: widget.size,
            color: _hovered
                ? (widget.hoverColor ?? AppColors.ink)
                : (widget.color ?? AppColors.textSecondary),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(message: widget.tooltip!, child: child);
    }
    return child;
  }
}