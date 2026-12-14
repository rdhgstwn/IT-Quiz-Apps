import 'package:material_ui/material_ui.dart';

/// Semantic colors beyond Material 3 [ColorScheme] for quiz feedback states.
/// All raw hex palette values live exclusively inside `lib/core/theme/`.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  static const light = AppSemanticColors(
    success: Color(0xFF047857),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFDCFCE7),
    onSuccessContainer: Color(0xFF064E3B),
    warning: Color(0xFFB45309),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF78350F),
  );

  static const dark = AppSemanticColors(
    success: Color(0xFF10B981),
    onSuccess: Color(0xFF0A0A0C),
    successContainer: Color(0xFF064E3B),
    onSuccessContainer: Color(0xFFD1FAE5),
    warning: Color(0xFFD97706),
    onWarning: Color(0xFF0A0A0C),
    warningContainer: Color(0xFF78350F),
    onWarningContainer: Color(0xFFFEF3C7),
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) {
      return this;
    }
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t) ?? success,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t) ?? onSuccess,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t) ??
              successContainer,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t) ??
              onSuccessContainer,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      onWarning: Color.lerp(onWarning, other.onWarning, t) ?? onWarning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
              warningContainer,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t) ??
              onWarningContainer,
    );
  }
}

/// Graphite Pro neutral surfaces (Pure Clean White light & Space Graphite dark)
/// paired with solid non-neon functional feedback colors, tuned for WCAG AA contrast.
abstract final class AppPalette {
  static const Color lightPrimary = Color(0xFF1D1D1F);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFE8E8ED);
  static const Color lightOnPrimaryContainer = Color(0xFF1D1D1F);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFF5F5F7);
  static const Color lightSurfaceHigh = Color(0xFFE8E8ED);
  static const Color lightOnSurface = Color(0xFF1D1D1F);
  static const Color lightOnSurfaceVariant = Color(0xFF515154);
  static const Color lightOutline = Color(0xFF86868B);
  static const Color lightOutlineVariant = Color(0xFFE5E5EA);
  static const Color lightError = Color(0xFFB91C1C);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFEE2E2);
  static const Color lightOnErrorContainer = Color(0xFF7F1D1D);

  static const Color darkPrimary = Color(0xFFF5F5F7);
  static const Color darkOnPrimary = Color(0xFF0A0A0C);
  static const Color darkPrimaryContainer = Color(0xFF222226);
  static const Color darkOnPrimaryContainer = Color(0xFFF5F5F7);
  static const Color darkSurface = Color(0xFF0A0A0C);
  static const Color darkSurfaceLow = Color(0xFF161618);
  static const Color darkSurfaceHigh = Color(0xFF222226);
  static const Color darkOnSurface = Color(0xFFF5F5F7);
  static const Color darkOnSurfaceVariant = Color(0xFFA1A1A6);
  static const Color darkOutline = Color(0xFF6E6E73);
  static const Color darkOutlineVariant = Color(0xFF2A2A2E);
  static const Color darkError = Color(0xFFEF4444);
  static const Color darkOnError = Color(0xFF0A0A0C);
  static const Color darkErrorContainer = Color(0xFF7F1D1D);
  static const Color darkOnErrorContainer = Color(0xFFFEE2E2);
}

extension ThemeSemanticX on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;
}
