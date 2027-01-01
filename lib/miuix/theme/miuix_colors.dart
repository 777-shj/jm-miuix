// Miuix color tokens — rewritten from Miuix (compose-miuix-ui/miuix).
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0
//
// Ported to Flutter for JMComic3. Values verified against
// miuix-ui/.../theme/Colors.kt lightColorScheme()/darkColorScheme().

import 'package:material_ui/material_ui.dart';

@immutable
class MiuixColors extends ThemeExtension<MiuixColors> {
  const MiuixColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryVariant,
    required this.onPrimaryVariant,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.disabledPrimary,
    required this.disabledOnPrimary,
    required this.disabledPrimaryButton,
    required this.disabledOnPrimaryButton,
    required this.disabledPrimarySlider,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryVariant,
    required this.onSecondaryVariant,
    required this.disabledSecondary,
    required this.disabledOnSecondary,
    required this.disabledSecondaryVariant,
    required this.disabledOnSecondaryVariant,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.secondaryContainerVariant,
    required this.onSecondaryContainerVariant,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.tertiaryContainerVariant,
    required this.background,
    required this.onBackground,
    required this.onBackgroundVariant,
    required this.surface,
    required this.onSurface,
    required this.surfaceVariant,
    required this.onSurfaceSecondary,
    required this.onSurfaceVariantSummary,
    required this.onSurfaceVariantActions,
    required this.disabledOnSurface,
    required this.surfaceContainer,
    required this.onSurfaceContainer,
    required this.onSurfaceContainerVariant,
    required this.surfaceContainerHigh,
    required this.onSurfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.onSurfaceContainerHighest,
    required this.outline,
    required this.dividerLine,
    required this.windowDimming,
    required this.sliderKeyPoint,
    required this.sliderKeyPointForeground,
    required this.sliderBackground,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryVariant;
  final Color onPrimaryVariant;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color disabledPrimary;
  final Color disabledOnPrimary;
  final Color disabledPrimaryButton;
  final Color disabledOnPrimaryButton;
  final Color disabledPrimarySlider;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryVariant;
  final Color onSecondaryVariant;
  final Color disabledSecondary;
  final Color disabledOnSecondary;
  final Color disabledSecondaryVariant;
  final Color disabledOnSecondaryVariant;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color secondaryContainerVariant;
  final Color onSecondaryContainerVariant;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color tertiaryContainerVariant;
  final Color background;
  final Color onBackground;
  final Color onBackgroundVariant;
  final Color surface;
  final Color onSurface;
  final Color surfaceVariant;
  final Color onSurfaceSecondary;
  final Color onSurfaceVariantSummary;
  final Color onSurfaceVariantActions;
  final Color disabledOnSurface;
  final Color surfaceContainer;
  final Color onSurfaceContainer;
  final Color onSurfaceContainerVariant;
  final Color surfaceContainerHigh;
  final Color onSurfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color onSurfaceContainerHighest;
  final Color outline;
  final Color dividerLine;
  final Color windowDimming;
  final Color sliderKeyPoint;
  final Color sliderKeyPointForeground;
  final Color sliderBackground;

  static const MiuixColors light = MiuixColors(
    primary: Color(0xFF3482FF),
    onPrimary: Color(0xFFFFFFFF),
    primaryVariant: Color(0xFF3482FF),
    onPrimaryVariant: Color(0xFFAECDFF),
    error: Color(0xFFE94634),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFDF6F4),
    onErrorContainer: Color(0xFF410002),
    disabledPrimary: Color(0xFFC2D9FF),
    disabledOnPrimary: Color(0xFFF3F8FF),
    disabledPrimaryButton: Color(0xFFC2D9FF),
    disabledOnPrimaryButton: Color(0xFFFFFFFF),
    disabledPrimarySlider: Color(0xFFB8CFF5),
    primaryContainer: Color(0xFF5D9BFF),
    onPrimaryContainer: Color(0xFFFFFFFF),
    secondary: Color(0xFFE6E6E6),
    onSecondary: Color(0xFFFFFFFF),
    secondaryVariant: Color(0xFFF0F0F0),
    onSecondaryVariant: Color(0xFF303030),
    disabledSecondary: Color(0xFFF0F0F0),
    disabledOnSecondary: Color(0xFFFCFCFC),
    disabledSecondaryVariant: Color(0xFFF2F2F2),
    disabledOnSecondaryVariant: Color(0xFFB2B2B2),
    secondaryContainer: Color(0xFFF0F0F0),
    onSecondaryContainer: Color(0xFFA9A9A9),
    secondaryContainerVariant: Color(0xFFF0F0F0),
    onSecondaryContainerVariant: Color(0xFFA8A8A8),
    tertiaryContainer: Color(0xFFEAF2FF),
    onTertiaryContainer: Color(0xFF3482FF),
    tertiaryContainerVariant: Color(0xFFEAF2FF),
    background: Color(0xFFFFFFFF),
    onBackground: Color(0xFF000000),
    onBackgroundVariant: Color(0xFF8C93B0),
    surface: Color(0xFFF7F7F7),
    onSurface: Color(0xFF000000),
    surfaceVariant: Color(0xFFFFFFFF),
    onSurfaceSecondary: Color(0xCC000000),
    onSurfaceVariantSummary: Color(0x99000000),
    onSurfaceVariantActions: Color(0x66000000),
    disabledOnSurface: Color(0xFFB2B2B2),
    surfaceContainer: Color(0xFFFFFFFF),
    onSurfaceContainer: Color(0xFF000000),
    onSurfaceContainerVariant: Color(0xFF959595),
    surfaceContainerHigh: Color(0xFFF0F0F0),
    onSurfaceContainerHigh: Color(0xFFA2A2A2),
    surfaceContainerHighest: Color(0xFFE8E8E8),
    onSurfaceContainerHighest: Color(0xFF000000),
    outline: Color(0xFFD9D9D9),
    dividerLine: Color(0xFFE0E0E0),
    windowDimming: Color(0x4D000000),
    sliderKeyPoint: Color(0x4DA3B3CD),
    sliderKeyPointForeground: Color(0xFF6EB5FF),
    sliderBackground: Color(0x0F000000),
  );

  static const MiuixColors dark = MiuixColors(
    primary: Color(0xFF277AF7),
    onPrimary: Color(0xFFFFFFFF),
    primaryVariant: Color(0xFF0073DD),
    onPrimaryVariant: Color(0xFF99C7F1),
    error: Color(0xFFF12522),
    // Source of truth: darkColorScheme() uses Color.White (docs say #FF690005).
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFF2E0603),
    onErrorContainer: Color(0xFFFFDAD6),
    disabledPrimary: Color(0xFF253E64),
    disabledOnPrimary: Color(0xFF677993),
    disabledPrimaryButton: Color(0xFF253E64),
    disabledOnPrimaryButton: Color(0xFF677893),
    disabledPrimarySlider: Color(0xFF44587C),
    primaryContainer: Color(0xFF338FE4),
    onPrimaryContainer: Color(0xFFFFFFFF),
    secondary: Color(0xFF505050),
    onSecondary: Color(0xFFFFFFFF),
    secondaryVariant: Color(0xFF434343),
    onSecondaryVariant: Color(0xFFD9D9D9),
    disabledSecondary: Color(0xFF3F3F3F),
    disabledOnSecondary: Color(0xFF797979),
    disabledSecondaryVariant: Color(0xFF404040),
    disabledOnSecondaryVariant: Color(0xFF707170),
    secondaryContainer: Color(0xFF434343),
    onSecondaryContainer: Color(0xFF7C7C7C),
    secondaryContainerVariant: Color(0xFF4F4F4F),
    onSecondaryContainerVariant: Color(0xFF959595),
    tertiaryContainer: Color(0xFF2B3B54),
    onTertiaryContainer: Color(0xFF4788FF),
    tertiaryContainerVariant: Color(0xFF505050),
    background: Color(0xFF242424),
    onBackground: Color(0xE6FFFFFF),
    onBackgroundVariant: Color(0xFF787E96),
    surface: Color(0xFF000000),
    onSurface: Color(0xFFF2F2F2),
    surfaceVariant: Color(0xFF242424),
    onSurfaceSecondary: Color(0xCCFFFFFF),
    onSurfaceVariantSummary: Color(0x80FFFFFF),
    onSurfaceVariantActions: Color(0x66FFFFFF),
    disabledOnSurface: Color(0xFF666666),
    surfaceContainer: Color(0xFF242424),
    onSurfaceContainer: Color(0xE6FFFFFF),
    onSurfaceContainerVariant: Color(0xFF737373),
    surfaceContainerHigh: Color(0xFF292929),
    onSurfaceContainerHigh: Color(0xFF666666),
    surfaceContainerHighest: Color(0xFF2D2D2D),
    onSurfaceContainerHighest: Color(0xFFE9E9E9),
    outline: Color(0xFF404040),
    dividerLine: Color(0xFF393939),
    windowDimming: Color(0x99000000),
    sliderKeyPoint: Color(0x4D7A8AA6),
    sliderKeyPointForeground: Color(0xFF5DAAFF),
    sliderBackground: Color(0x26FFFFFF),
  );

  static MiuixColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<MiuixColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  /// Named role table, used by the gallery and the token unit test.
  Map<String, Color> toMap() => <String, Color>{
    'primary': primary,
    'onPrimary': onPrimary,
    'primaryVariant': primaryVariant,
    'onPrimaryVariant': onPrimaryVariant,
    'error': error,
    'onError': onError,
    'errorContainer': errorContainer,
    'onErrorContainer': onErrorContainer,
    'disabledPrimary': disabledPrimary,
    'disabledOnPrimary': disabledOnPrimary,
    'disabledPrimaryButton': disabledPrimaryButton,
    'disabledOnPrimaryButton': disabledOnPrimaryButton,
    'disabledPrimarySlider': disabledPrimarySlider,
    'primaryContainer': primaryContainer,
    'onPrimaryContainer': onPrimaryContainer,
    'secondary': secondary,
    'onSecondary': onSecondary,
    'secondaryVariant': secondaryVariant,
    'onSecondaryVariant': onSecondaryVariant,
    'disabledSecondary': disabledSecondary,
    'disabledOnSecondary': disabledOnSecondary,
    'disabledSecondaryVariant': disabledSecondaryVariant,
    'disabledOnSecondaryVariant': disabledOnSecondaryVariant,
    'secondaryContainer': secondaryContainer,
    'onSecondaryContainer': onSecondaryContainer,
    'secondaryContainerVariant': secondaryContainerVariant,
    'onSecondaryContainerVariant': onSecondaryContainerVariant,
    'tertiaryContainer': tertiaryContainer,
    'onTertiaryContainer': onTertiaryContainer,
    'tertiaryContainerVariant': tertiaryContainerVariant,
    'background': background,
    'onBackground': onBackground,
    'onBackgroundVariant': onBackgroundVariant,
    'surface': surface,
    'onSurface': onSurface,
    'surfaceVariant': surfaceVariant,
    'onSurfaceSecondary': onSurfaceSecondary,
    'onSurfaceVariantSummary': onSurfaceVariantSummary,
    'onSurfaceVariantActions': onSurfaceVariantActions,
    'disabledOnSurface': disabledOnSurface,
    'surfaceContainer': surfaceContainer,
    'onSurfaceContainer': onSurfaceContainer,
    'onSurfaceContainerVariant': onSurfaceContainerVariant,
    'surfaceContainerHigh': surfaceContainerHigh,
    'onSurfaceContainerHigh': onSurfaceContainerHigh,
    'surfaceContainerHighest': surfaceContainerHighest,
    'onSurfaceContainerHighest': onSurfaceContainerHighest,
    'outline': outline,
    'dividerLine': dividerLine,
    'windowDimming': windowDimming,
    'sliderKeyPoint': sliderKeyPoint,
    'sliderKeyPointForeground': sliderKeyPointForeground,
    'sliderBackground': sliderBackground,
  };

  @override
  MiuixColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryVariant,
    Color? onPrimaryVariant,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? disabledPrimary,
    Color? disabledOnPrimary,
    Color? disabledPrimaryButton,
    Color? disabledOnPrimaryButton,
    Color? disabledPrimarySlider,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? secondaryVariant,
    Color? onSecondaryVariant,
    Color? disabledSecondary,
    Color? disabledOnSecondary,
    Color? disabledSecondaryVariant,
    Color? disabledOnSecondaryVariant,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? secondaryContainerVariant,
    Color? onSecondaryContainerVariant,
    Color? tertiaryContainer,
    Color? onTertiaryContainer,
    Color? tertiaryContainerVariant,
    Color? background,
    Color? onBackground,
    Color? onBackgroundVariant,
    Color? surface,
    Color? onSurface,
    Color? surfaceVariant,
    Color? onSurfaceSecondary,
    Color? onSurfaceVariantSummary,
    Color? onSurfaceVariantActions,
    Color? disabledOnSurface,
    Color? surfaceContainer,
    Color? onSurfaceContainer,
    Color? onSurfaceContainerVariant,
    Color? surfaceContainerHigh,
    Color? onSurfaceContainerHigh,
    Color? surfaceContainerHighest,
    Color? onSurfaceContainerHighest,
    Color? outline,
    Color? dividerLine,
    Color? windowDimming,
    Color? sliderKeyPoint,
    Color? sliderKeyPointForeground,
    Color? sliderBackground,
  }) => MiuixColors(
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    primaryVariant: primaryVariant ?? this.primaryVariant,
    onPrimaryVariant: onPrimaryVariant ?? this.onPrimaryVariant,
    error: error ?? this.error,
    onError: onError ?? this.onError,
    errorContainer: errorContainer ?? this.errorContainer,
    onErrorContainer: onErrorContainer ?? this.onErrorContainer,
    disabledPrimary: disabledPrimary ?? this.disabledPrimary,
    disabledOnPrimary: disabledOnPrimary ?? this.disabledOnPrimary,
    disabledPrimaryButton: disabledPrimaryButton ?? this.disabledPrimaryButton,
    disabledOnPrimaryButton:
        disabledOnPrimaryButton ?? this.disabledOnPrimaryButton,
    disabledPrimarySlider: disabledPrimarySlider ?? this.disabledPrimarySlider,
    primaryContainer: primaryContainer ?? this.primaryContainer,
    onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
    secondary: secondary ?? this.secondary,
    onSecondary: onSecondary ?? this.onSecondary,
    secondaryVariant: secondaryVariant ?? this.secondaryVariant,
    onSecondaryVariant: onSecondaryVariant ?? this.onSecondaryVariant,
    disabledSecondary: disabledSecondary ?? this.disabledSecondary,
    disabledOnSecondary: disabledOnSecondary ?? this.disabledOnSecondary,
    disabledSecondaryVariant:
        disabledSecondaryVariant ?? this.disabledSecondaryVariant,
    disabledOnSecondaryVariant:
        disabledOnSecondaryVariant ?? this.disabledOnSecondaryVariant,
    secondaryContainer: secondaryContainer ?? this.secondaryContainer,
    onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
    secondaryContainerVariant:
        secondaryContainerVariant ?? this.secondaryContainerVariant,
    onSecondaryContainerVariant:
        onSecondaryContainerVariant ?? this.onSecondaryContainerVariant,
    tertiaryContainer: tertiaryContainer ?? this.tertiaryContainer,
    onTertiaryContainer: onTertiaryContainer ?? this.onTertiaryContainer,
    tertiaryContainerVariant:
        tertiaryContainerVariant ?? this.tertiaryContainerVariant,
    background: background ?? this.background,
    onBackground: onBackground ?? this.onBackground,
    onBackgroundVariant: onBackgroundVariant ?? this.onBackgroundVariant,
    surface: surface ?? this.surface,
    onSurface: onSurface ?? this.onSurface,
    surfaceVariant: surfaceVariant ?? this.surfaceVariant,
    onSurfaceSecondary: onSurfaceSecondary ?? this.onSurfaceSecondary,
    onSurfaceVariantSummary:
        onSurfaceVariantSummary ?? this.onSurfaceVariantSummary,
    onSurfaceVariantActions:
        onSurfaceVariantActions ?? this.onSurfaceVariantActions,
    disabledOnSurface: disabledOnSurface ?? this.disabledOnSurface,
    surfaceContainer: surfaceContainer ?? this.surfaceContainer,
    onSurfaceContainer: onSurfaceContainer ?? this.onSurfaceContainer,
    onSurfaceContainerVariant:
        onSurfaceContainerVariant ?? this.onSurfaceContainerVariant,
    surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
    onSurfaceContainerHigh:
        onSurfaceContainerHigh ?? this.onSurfaceContainerHigh,
    surfaceContainerHighest:
        surfaceContainerHighest ?? this.surfaceContainerHighest,
    onSurfaceContainerHighest:
        onSurfaceContainerHighest ?? this.onSurfaceContainerHighest,
    outline: outline ?? this.outline,
    dividerLine: dividerLine ?? this.dividerLine,
    windowDimming: windowDimming ?? this.windowDimming,
    sliderKeyPoint: sliderKeyPoint ?? this.sliderKeyPoint,
    sliderKeyPointForeground:
        sliderKeyPointForeground ?? this.sliderKeyPointForeground,
    sliderBackground: sliderBackground ?? this.sliderBackground,
  );

  @override
  MiuixColors lerp(ThemeExtension<MiuixColors>? other, double t) {
    if (other is! MiuixColors) return this;
    return MiuixColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryVariant: Color.lerp(primaryVariant, other.primaryVariant, t)!,
      onPrimaryVariant: Color.lerp(onPrimaryVariant, other.onPrimaryVariant, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      onErrorContainer: Color.lerp(onErrorContainer, other.onErrorContainer, t)!,
      disabledPrimary: Color.lerp(disabledPrimary, other.disabledPrimary, t)!,
      disabledOnPrimary:
          Color.lerp(disabledOnPrimary, other.disabledOnPrimary, t)!,
      disabledPrimaryButton:
          Color.lerp(disabledPrimaryButton, other.disabledPrimaryButton, t)!,
      disabledOnPrimaryButton:
          Color.lerp(disabledOnPrimaryButton, other.disabledOnPrimaryButton, t)!,
      disabledPrimarySlider:
          Color.lerp(disabledPrimarySlider, other.disabledPrimarySlider, t)!,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimaryContainer:
          Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      secondaryVariant: Color.lerp(secondaryVariant, other.secondaryVariant, t)!,
      onSecondaryVariant:
          Color.lerp(onSecondaryVariant, other.onSecondaryVariant, t)!,
      disabledSecondary:
          Color.lerp(disabledSecondary, other.disabledSecondary, t)!,
      disabledOnSecondary:
          Color.lerp(disabledOnSecondary, other.disabledOnSecondary, t)!,
      disabledSecondaryVariant:
          Color.lerp(disabledSecondaryVariant, other.disabledSecondaryVariant, t)!,
      disabledOnSecondaryVariant:
          Color.lerp(disabledOnSecondaryVariant, other.disabledOnSecondaryVariant, t)!,
      secondaryContainer:
          Color.lerp(secondaryContainer, other.secondaryContainer, t)!,
      onSecondaryContainer:
          Color.lerp(onSecondaryContainer, other.onSecondaryContainer, t)!,
      secondaryContainerVariant:
          Color.lerp(secondaryContainerVariant, other.secondaryContainerVariant, t)!,
      onSecondaryContainerVariant:
          Color.lerp(onSecondaryContainerVariant, other.onSecondaryContainerVariant, t)!,
      tertiaryContainer:
          Color.lerp(tertiaryContainer, other.tertiaryContainer, t)!,
      onTertiaryContainer:
          Color.lerp(onTertiaryContainer, other.onTertiaryContainer, t)!,
      tertiaryContainerVariant:
          Color.lerp(tertiaryContainerVariant, other.tertiaryContainerVariant, t)!,
      background: Color.lerp(background, other.background, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      onBackgroundVariant:
          Color.lerp(onBackgroundVariant, other.onBackgroundVariant, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      onSurfaceSecondary:
          Color.lerp(onSurfaceSecondary, other.onSurfaceSecondary, t)!,
      onSurfaceVariantSummary:
          Color.lerp(onSurfaceVariantSummary, other.onSurfaceVariantSummary, t)!,
      onSurfaceVariantActions:
          Color.lerp(onSurfaceVariantActions, other.onSurfaceVariantActions, t)!,
      disabledOnSurface:
          Color.lerp(disabledOnSurface, other.disabledOnSurface, t)!,
      surfaceContainer:
          Color.lerp(surfaceContainer, other.surfaceContainer, t)!,
      onSurfaceContainer:
          Color.lerp(onSurfaceContainer, other.onSurfaceContainer, t)!,
      onSurfaceContainerVariant:
          Color.lerp(onSurfaceContainerVariant, other.onSurfaceContainerVariant, t)!,
      surfaceContainerHigh:
          Color.lerp(surfaceContainerHigh, other.surfaceContainerHigh, t)!,
      onSurfaceContainerHigh:
          Color.lerp(onSurfaceContainerHigh, other.onSurfaceContainerHigh, t)!,
      surfaceContainerHighest:
          Color.lerp(surfaceContainerHighest, other.surfaceContainerHighest, t)!,
      onSurfaceContainerHighest:
          Color.lerp(onSurfaceContainerHighest, other.onSurfaceContainerHighest, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      dividerLine: Color.lerp(dividerLine, other.dividerLine, t)!,
      windowDimming: Color.lerp(windowDimming, other.windowDimming, t)!,
      sliderKeyPoint: Color.lerp(sliderKeyPoint, other.sliderKeyPoint, t)!,
      sliderKeyPointForeground:
          Color.lerp(sliderKeyPointForeground, other.sliderKeyPointForeground, t)!,
      sliderBackground:
          Color.lerp(sliderBackground, other.sliderBackground, t)!,
    );
  }
}
