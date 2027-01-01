// Miuix component gallery — the design-system reference sheet.
// Rewritten from Miuix (compose-miuix-ui/miuix), Apache-2.0.

import 'package:flutter/widgets.dart';

import '../feedback/miuix_indication.dart';
import '../shape/squircle_border.dart';
import '../theme/miuix_text_styles.dart';
import '../theme/miuix_theme.dart';

class MiuixGallery extends StatelessWidget {
  const MiuixGallery({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = MiuixTheme.of(context);
    final c = theme.colors;
    return ColoredBox(
      color: c.surface,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
              child: Text(
                'Miuix Gallery',
                style: MiuixTextStyles.title2.copyWith(color: c.onBackground),
              ),
            ),
            _SectionTitle('53 Color Roles', color: c.onBackgroundVariant),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final entry in c.toMap().entries)
                    _ColorSwatch(name: entry.key, color: entry.value),
                ],
              ),
            ),
            _SectionTitle('14 Text Styles', color: c.onBackgroundVariant),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final entry in MiuixTextStyles.all.entries)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        '${entry.key} · 17sp / 中文排版示例',
                        style: entry.value.copyWith(color: c.onBackground),
                      ),
                    ),
                ],
              ),
            ),
            _SectionTitle('Squircle Radius Scale', color: c.onBackgroundVariant),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final r in [0.0, 12.0, 16.0, 20.0, 28.0, 32.0, 50.0])
                    squircleSurface(
                      color: c.surfaceContainer,
                      cornerRadius: r,
                      side: BorderSide(color: c.dividerLine, width: 0.75),
                      child: SizedBox(
                        width: 92,
                        height: 64,
                        child: Center(
                          child: Text(
                            'r ${r.toInt()}',
                            style: MiuixTextStyles.body2.copyWith(
                              color: c.onSurfaceContainer,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            _SectionTitle('Press Feedback', color: c.onBackgroundVariant),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  MiuixPressable(
                    borderRadius: 16,
                    onTap: () {},
                    child: squircleBackground(
                      color: c.secondaryVariant,
                      cornerRadius: 16,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 13,
                        ),
                        child: Text(
                          'Miuix Button',
                          style: MiuixTextStyles.button.copyWith(
                            color: c.onSecondaryVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  MiuixPressable(
                    borderRadius: 16,
                    sink: true,
                    onTap: () {},
                    child: squircleBackground(
                      color: c.primary,
                      cornerRadius: 16,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 13,
                        ),
                        child: Text(
                          'Primary',
                          style: MiuixTextStyles.button.copyWith(
                            color: c.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 8),
      child: Text(
        text,
        style: MiuixTextStyles.subtitle.copyWith(color: color),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.name, required this.color});
  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        squircleSurface(
          color: color,
          cornerRadius: 10,
          side: BorderSide(color: c.dividerLine, width: 0.5),
          child: const SizedBox(width: 64, height: 40),
        ),
        const SizedBox(height: 2),
        SizedBox(
          width: 72,
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: MiuixTextStyles.footnote2.copyWith(
              color: c.onBackgroundVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Convenience helper for tests and preview routes.
Widget miuixGalleryForBrightness({required Brightness brightness}) {
  final dark = brightness == Brightness.dark;
  return MiuixThemeScope(
    isDarkOverride: dark,
    child: const MiuixGallery(),
  );
}
