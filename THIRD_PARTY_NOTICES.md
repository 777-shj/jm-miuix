# Third-Party Notices

## Miuix

The Miuix-style design system in `lib/miuix/` and the UI migrations in `lib/screens/`
are **rewritten from / adapted from Miuix** (`compose-miuix-ui/miuix`).

- Copyright 2025/2026, compose-miuix-ui contributors
- SPDX-License-Identifier: Apache-2.0
- Source reference: https://github.com/compose-miuix-ui/miuix
- License: https://www.apache.org/licenses/LICENSE-2.0
- Local full license text: `third_party/miuix/LICENSE`

The following files carry the Miuix copyright/SPDX header and are derivative works:

```
lib/miuix/theme/miuix_colors.dart
lib/miuix/theme/miuix_text_styles.dart
lib/miuix/theme/miuix_theme.dart
lib/miuix/theme/miuix_motion.dart
lib/miuix/theme/miuix_palette.dart
lib/miuix/theme/miuix_scheme.dart
lib/miuix/shape/squircle_path.dart
lib/miuix/shape/squircle_border.dart
lib/miuix/feedback/miuix_indication.dart
lib/miuix/feedback/miuix_overscroll.dart
lib/miuix/widgets/*.dart
lib/miuix/dev/miuix_gallery.dart
lib/miuix/perf/miuix_perf_profile.dart
lib/miuix/navigation.dart
lib/miuix/icons/miuix_icons.dart
shaders/miuix_liquid_glass.frag (liquid-glass backdrop filter, independent implementation)
```

The liquid glass widget (`lib/miuix/widgets/miuix_liquid_glass.dart`) and its
fragment shader implement refraction, chromatic dispersion, tint and rim
lighting inspired by Miuix's glass optics. The shader is a compact independent
Flutter `ImageFilter` implementation, not a copy of the Compose/Metal shaders;
it is distributed under the same Apache-2.0 terms.

This project is an independent rewrite. **It is not affiliated with, endorsed by, or
sponsored by Xiaomi, HyperOS, MIUI, or JetBrains.** "Miuix" refers only to the
open-source Compose UI library whose design language inspired this work. No MiSans
font files, no Xiaomi/HyperOS logos, no `miuix-motion` promotional app screenshots,
and no Unsplash photographs are included.

## JMComic3 / JMComic3-flutter

- MIT License — original `LICENSE` file is kept unchanged in this repository.
- UI shell and presentation components were replaced; backend bridge method names,
  entities, configuration keys/value domains, localization keys/copy, and business
  logic were preserved.

## Flutter / Material

`material_ui` is only used as a framework/compatibility dependency for the root
`MaterialApp`/`ThemeData`, route/tooltip compatibility shims, and the legacy
boundary that keeps `modal_bottom_sheet`, `filesystem_picker`, and
`flutter_markdown_plus` themed correctly. No `material_ui` import remains in
business page/component/config code other than the compatibility boundary and
the framework glue files listed in `README-MIUIX.md`.
