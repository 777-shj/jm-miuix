// Miuix theme access — rewritten from Miuix (compose-miuix-ui/miuix).
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0

import 'package:material_ui/material_ui.dart';

import 'miuix_colors.dart';
import 'miuix_scheme.dart';
import 'miuix_text_styles.dart';

@immutable
class MiuixTheme {
  const MiuixTheme({
    required this.colors,
    required this.textStyles,
    required this.isDark,
  });

  final MiuixColors colors;
  final MiuixTextStyles textStyles;
  final bool isDark;
  Brightness get brightness => isDark ? Brightness.dark : Brightness.light;
  MiuixColorScheme get colorScheme =>
      MiuixColorScheme.from(colors, isDark: isDark);

  static MiuixTheme of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_MiuixThemeInherited>();
    if (scope != null) {
      return MiuixTheme(
        colors: scope.colors,
        textStyles: const MiuixTextStyles(),
        isDark: scope.isDark,
      );
    }
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return MiuixTheme(
      colors:
          theme.extension<MiuixColors>() ??
          (dark ? MiuixColors.dark : MiuixColors.light),
      textStyles: const MiuixTextStyles(),
      isDark: dark,
    );
  }

  /// Convenience for widgets that only need the 53 color roles.
  static MiuixColors colorsOf(BuildContext context) => of(context).colors;

  static MiuixTextStyles textStylesOf(BuildContext context) =>
      const MiuixTextStyles();

  /// Legacy typography hook for widgets that historically derived layout
  /// metrics from Theme.textTheme.bodyMedium (e.g. ChapterFlow).
  static TextStyle textThemeBodyMedium(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
  }
}

/// Provides Miuix colors below MaterialApp so every route can resolve them.
/// The scope keeps the same element across theme changes; only its fields
/// change, so the subtree is not rebuilt wholesale.
class MiuixThemeScope extends StatelessWidget {
  const MiuixThemeScope({super.key, required this.child, this.isDarkOverride});

  final Widget child;
  final bool? isDarkOverride;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = isDarkOverride ?? theme.brightness == Brightness.dark;
    final colors =
        theme.extension<MiuixColors>() ??
        (dark ? MiuixColors.dark : MiuixColors.light);
    return _MiuixThemeInherited(
      colors: colors,
      isDark: dark,
      child: child,
    );
  }
}

class _MiuixThemeInherited extends InheritedWidget {
  const _MiuixThemeInherited({
    required this.colors,
    required this.isDark,
    required super.child,
  });

  final MiuixColors colors;
  final bool isDark;

  @override
  bool updateShouldNotify(covariant _MiuixThemeInherited oldWidget) {
    return oldWidget.isDark != isDark || oldWidget.colors != colors;
  }
}
