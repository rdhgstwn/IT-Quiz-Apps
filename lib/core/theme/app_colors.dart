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
    success: Color(0xFF1B7A43),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFD8F3E2),
    onSuccessContainer: Color(0xFF0A381D),
    warning: Color(0xFF9A5B00),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFEBC7),
    onWarningContainer: Color(0xFF472800),
  );

  static const dark = AppSemanticColors(
    success: Color(0xFF6DD595),
    onSuccess: Color(0xFF06381C),
    successContainer: Color(0xFF144D2B),
    onSuccessContainer: Color(0xFFD0F5DD),
    warning: Color(0xFFF6B95E),
    onWarning: Color(0xFF432600),
    warningContainer: Color(0xFF5D3700),
    onWarningContainer: Color(0xFFFFEBC7),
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

/// Brand seed & curated neutral surfaces inspired by the original IT Quiz
/// terracotta (#D48166) and warm charcoal (#373A36), tuned for WCAG AA contrast.
abstract final class AppPalette {
  static const Color lightPrimary = Color(0xFFB55638);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFFFDBD0);
  static const Color lightOnPrimaryContainer = Color(0xFF3E1407);
  static const Color lightSurface = Color(0xFFF7F5F2);
  static const Color lightSurfaceLow = Color(0xFFFFFFFF);
  static const Color lightSurfaceHigh = Color(0xFFEDE9E3);
  static const Color lightOnSurface = Color(0xFF1F211E);
  static const Color lightOnSurfaceVariant = Color(0xFF545852);
  static const Color lightOutline = Color(0xFF7B8078);
  static const Color lightOutlineVariant = Color(0xFFD8D3CB);
  static const Color lightError = Color(0xFFB3261E);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFF9DEDC);
  static const Color lightOnErrorContainer = Color(0xFF410E0B);

  static const Color darkPrimary = Color(0xFFE5957A);
  static const Color darkOnPrimary = Color(0xFF3E1508);
  static const Color darkPrimaryContainer = Color(0xFF6B2D1A);
  static const Color darkOnPrimaryContainer = Color(0xFFFFDBD0);
  static const Color darkSurface = Color(0xFF191B18);
  static const Color darkSurfaceLow = Color(0xFF232622);
  static const Color darkSurfaceHigh = Color(0xFF2E322D);
  static const Color darkOnSurface = Color(0xFFF1EFEA);
  static const Color darkOnSurfaceVariant = Color(0xFFC2C6BE);
  static const Color darkOutline = Color(0xFF8A8F86);
  static const Color darkOutlineVariant = Color(0xFF3E423C);
  static const Color darkError = Color(0xFFF2B8B5);
  static const Color darkOnError = Color(0xFF601410);
  static const Color darkErrorContainer = Color(0xFF8C1D18);
  static const Color darkOnErrorContainer = Color(0xFFF9DEDC);
}

extension ThemeSemanticX on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;
}
