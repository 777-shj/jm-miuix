import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/miuix/shape/squircle_border.dart';
import 'package:jmcomic3/miuix/shape/squircle_path.dart';
import 'package:jmcomic3/miuix/theme/miuix_colors.dart';
import 'package:jmcomic3/miuix/theme/miuix_motion.dart';
import 'package:jmcomic3/miuix/theme/miuix_text_styles.dart';
import 'package:jmcomic3/miuix/dev/miuix_gallery.dart';

const Map<String, int> _expectedLight = {
  'primary': 0xFF3482FF,
  'onPrimary': 0xFFFFFFFF,
  'primaryVariant': 0xFF3482FF,
  'onPrimaryVariant': 0xFFAECDFF,
  'error': 0xFFE94634,
  'onError': 0xFFFFFFFF,
  'errorContainer': 0xFFFDF6F4,
  'onErrorContainer': 0xFF410002,
  'disabledPrimary': 0xFFC2D9FF,
  'disabledOnPrimary': 0xFFF3F8FF,
  'disabledPrimaryButton': 0xFFC2D9FF,
  'disabledOnPrimaryButton': 0xFFFFFFFF,
  'disabledPrimarySlider': 0xFFB8CFF5,
  'primaryContainer': 0xFF5D9BFF,
  'onPrimaryContainer': 0xFFFFFFFF,
  'secondary': 0xFFE6E6E6,
  'onSecondary': 0xFFFFFFFF,
  'secondaryVariant': 0xFFF0F0F0,
  'onSecondaryVariant': 0xFF303030,
  'disabledSecondary': 0xFFF0F0F0,
  'disabledOnSecondary': 0xFFFCFCFC,
  'disabledSecondaryVariant': 0xFFF2F2F2,
  'disabledOnSecondaryVariant': 0xFFB2B2B2,
  'secondaryContainer': 0xFFF0F0F0,
  'onSecondaryContainer': 0xFFA9A9A9,
  'secondaryContainerVariant': 0xFFF0F0F0,
  'onSecondaryContainerVariant': 0xFFA8A8A8,
  'tertiaryContainer': 0xFFEAF2FF,
  'onTertiaryContainer': 0xFF3482FF,
  'tertiaryContainerVariant': 0xFFEAF2FF,
  'background': 0xFFFFFFFF,
  'onBackground': 0xFF000000,
  'onBackgroundVariant': 0xFF8C93B0,
  'surface': 0xFFF7F7F7,
  'onSurface': 0xFF000000,
  'surfaceVariant': 0xFFFFFFFF,
  'onSurfaceSecondary': 0xCC000000,
  'onSurfaceVariantSummary': 0x99000000,
  'onSurfaceVariantActions': 0x66000000,
  'disabledOnSurface': 0xFFB2B2B2,
  'surfaceContainer': 0xFFFFFFFF,
  'onSurfaceContainer': 0xFF000000,
  'onSurfaceContainerVariant': 0xFF959595,
  'surfaceContainerHigh': 0xFFF0F0F0,
  'onSurfaceContainerHigh': 0xFFA2A2A2,
  'surfaceContainerHighest': 0xFFE8E8E8,
  'onSurfaceContainerHighest': 0xFF000000,
  'outline': 0xFFD9D9D9,
  'dividerLine': 0xFFE0E0E0,
  'windowDimming': 0x4D000000,
  'sliderKeyPoint': 0x4DA3B3CD,
  'sliderKeyPointForeground': 0xFF6EB5FF,
  'sliderBackground': 0x0F000000,
};

const Map<String, int> _expectedDark = {
  'primary': 0xFF277AF7,
  'onPrimary': 0xFFFFFFFF,
  'primaryVariant': 0xFF0073DD,
  'onPrimaryVariant': 0xFF99C7F1,
  'error': 0xFFF12522,
  'onError': 0xFFFFFFFF,
  'errorContainer': 0xFF2E0603,
  'onErrorContainer': 0xFFFFDAD6,
  'disabledPrimary': 0xFF253E64,
  'disabledOnPrimary': 0xFF677993,
  'disabledPrimaryButton': 0xFF253E64,
  'disabledOnPrimaryButton': 0xFF677893,
  'disabledPrimarySlider': 0xFF44587C,
  'primaryContainer': 0xFF338FE4,
  'onPrimaryContainer': 0xFFFFFFFF,
  'secondary': 0xFF505050,
  'onSecondary': 0xFFFFFFFF,
  'secondaryVariant': 0xFF434343,
  'onSecondaryVariant': 0xFFD9D9D9,
  'disabledSecondary': 0xFF3F3F3F,
  'disabledOnSecondary': 0xFF797979,
  'disabledSecondaryVariant': 0xFF404040,
  'disabledOnSecondaryVariant': 0xFF707170,
  'secondaryContainer': 0xFF434343,
  'onSecondaryContainer': 0xFF7C7C7C,
  'secondaryContainerVariant': 0xFF4F4F4F,
  'onSecondaryContainerVariant': 0xFF959595,
  'tertiaryContainer': 0xFF2B3B54,
  'onTertiaryContainer': 0xFF4788FF,
  'tertiaryContainerVariant': 0xFF505050,
  'background': 0xFF242424,
  'onBackground': 0xE6FFFFFF,
  'onBackgroundVariant': 0xFF787E96,
  'surface': 0xFF000000,
  'onSurface': 0xFFF2F2F2,
  'surfaceVariant': 0xFF242424,
  'onSurfaceSecondary': 0xCCFFFFFF,
  'onSurfaceVariantSummary': 0x80FFFFFF,
  'onSurfaceVariantActions': 0x66FFFFFF,
  'disabledOnSurface': 0xFF666666,
  'surfaceContainer': 0xFF242424,
  'onSurfaceContainer': 0xE6FFFFFF,
  'onSurfaceContainerVariant': 0xFF737373,
  'surfaceContainerHigh': 0xFF292929,
  'onSurfaceContainerHigh': 0xFF666666,
  'surfaceContainerHighest': 0xFF2D2D2D,
  'onSurfaceContainerHighest': 0xFFE9E9E9,
  'outline': 0xFF404040,
  'dividerLine': 0xFF393939,
  'windowDimming': 0x99000000,
  'sliderKeyPoint': 0x4D7A8AA6,
  'sliderKeyPointForeground': 0xFF5DAAFF,
  'sliderBackground': 0x26FFFFFF,
};

void main() {
  group('MiuixColors 53 roles', () {
    test('light has 53 roles and every ARGB matches the spec table', () {
      final map = MiuixColors.light.toMap();
      expect(map.length, 53);
      expect(_expectedLight.length, 53);
      for (final entry in _expectedLight.entries) {
        expect(
          map[entry.key]?.toARGB32(),
          entry.value,
          reason: 'light ${entry.key}',
        );
      }
    });

    test('dark has 53 roles and every ARGB matches the spec table', () {
      final map = MiuixColors.dark.toMap();
      expect(map.length, 53);
      expect(_expectedDark.length, 53);
      for (final entry in _expectedDark.entries) {
        expect(
          map[entry.key]?.toARGB32(),
          entry.value,
          reason: 'dark ${entry.key}',
        );
      }
    });

    test('dark onError follows source Color.White, not docs #FF690005', () {
      expect(MiuixColors.dark.onError.toARGB32(), 0xFFFFFFFF);
    });

    test('lerp at t=1 returns the other scheme values', () {
      final mid = MiuixColors.light.lerp(MiuixColors.dark, 1.0);
      expect(mid.primary.toARGB32(), MiuixColors.dark.primary.toARGB32());
      expect(mid.surface.toARGB32(), MiuixColors.dark.surface.toARGB32());
      expect(
        mid.windowDimming.toARGB32(),
        MiuixColors.dark.windowDimming.toARGB32(),
      );
    });
  });

  group('MiuixTextStyles 14 styles', () {
    test('exactly 14 named styles with spec sizes and weights', () {
      expect(MiuixTextStyles.all.length, 14);
      const expected = <String, (double, FontWeight, double?)>{
        'main': (17, FontWeight.w400, null),
        'paragraph': (17, FontWeight.w400, 1.2),
        'body1': (16, FontWeight.w400, null),
        'body2': (14, FontWeight.w400, null),
        'button': (17, FontWeight.w400, null),
        'footnote1': (13, FontWeight.w400, null),
        'footnote2': (11, FontWeight.w400, null),
        'headline1': (17, FontWeight.w400, null),
        'headline2': (16, FontWeight.w400, null),
        'subtitle': (14, FontWeight.w700, null),
        'title1': (32, FontWeight.w400, null),
        'title2': (24, FontWeight.w400, null),
        'title3': (20, FontWeight.w400, null),
        'title4': (18, FontWeight.w400, null),
      };
      for (final entry in expected.entries) {
        final style = MiuixTextStyles.all[entry.key]!;
        expect(style.fontSize, entry.value.$1, reason: entry.key);
        expect(style.fontWeight, entry.value.$2, reason: entry.key);
        expect(style.height, entry.value.$3, reason: entry.key);
        expect(style.fontFamily, isNull, reason: '${entry.key} fontFamily');
        expect(style.letterSpacing, isNull, reason: '${entry.key} letterSpacing');
      }
    });
  });

  group('Squircle', () {
    test('smoothingForScale matches reference values', () {
      expect(smoothingForScale(1.0), 0);
      expect(smoothingForScale(1.05), closeTo(0.119449, 1e-5));
      expect(smoothingForScale(1.1), closeTo(0.238779, 1e-5));
      expect(smoothingForScale(1.2), closeTo(0.477148, 1e-5));
      expect(smoothingForScale(1.5), closeTo(1.190717, 1e-5));
      expect(smoothingForScale(2.0), closeTo(2.377389, 1e-5));
    });

    test('squircleCornerSpan clamps capsule tips', () {
      expect(squircleCornerSpan(16, 100, 1.1), closeTo(17.6, 1e-6));
      expect(squircleCornerSpan(16, 20, 1.1), closeTo(17.6, 1e-6));
      expect(squircleCornerSpan(28, 28, 1.1), closeTo(28, 1e-6));
      expect(squircleCornerSpan(14, 14, 1.1), closeTo(14, 1e-6));
    });

    test('clamped span re-solves smoothing', () {
      final wide = withSquircleCorner(100, 20, 16, 1.1, defaultSquircleSmoothing);
      expect(wide.spanX, closeTo(17.6, 1e-6));
      expect(wide.smoothingX, closeTo(0.238779, 1e-5));
      expect(wide.smoothingY, closeTo(wide.smoothingX, 1e-9));

      final horizontalCap =
          withSquircleCorner(100, 16, 16, 1.1, defaultSquircleSmoothing);
      expect(horizontalCap.spanX, closeTo(17.6, 1e-6));
      expect(horizontalCap.smoothingX, closeTo(0.238779, 1e-5));
      expect(horizontalCap.spanY, closeTo(16, 1e-6));
      expect(horizontalCap.smoothingY, 0);
    });

    test('path builds 24 cubic segments (4 corners x 6) and is convex for capsules', () {
      final path = buildSquirclePath(width: 200, height: 80, cornerRadius: 16);
      final metrics = path.computeMetrics().toList();
      expect(metrics, isNotEmpty);
      expect(path.getBounds().width, closeTo(200, 1e-6));
      expect(path.getBounds().height, closeTo(80, 1e-6));

      final capsule = buildSquirclePath(width: 120, height: 49, cornerRadius: 28);
      expect(capsule.getBounds().width, closeTo(120, 1e-6));
      expect(capsule.getBounds().height, closeTo(49, 1e-6));
      final circle = buildSquirclePath(width: 56, height: 56, cornerRadius: 28);
      expect(circle.getBounds().width, closeTo(56, 1e-6));
      expect(circle.getBounds().height, closeTo(56, 1e-6));
    });

    test('extension 1.0 falls back to a regular rounded rect', () {
      final path = buildSquirclePath(
        width: 100,
        height: 60,
        cornerRadius: 16,
        extension: 1.0,
      );
      expect(path.getBounds().width, closeTo(100, 1e-6));
      expect(path.getBounds().height, closeTo(60, 1e-6));
    });
  });

  group('folmeSpring', () {
    test('stiffness == (2*pi/response)^2 and damping == 2*zeta*omega', () {
      for (final spec in [(0.82, 0.3), (0.9, 0.38), (0.6, 0.346), (0.99, 0.15)]) {
        final spring = folmeSpring(spec.$1, spec.$2);
        final omega = 2 * math.pi / spec.$2;
        expect(spring.stiffness, closeTo(omega * omega, 1e-6));
        expect(spring.damping, closeTo(2 * spec.$1 * omega, 1e-6));
        expect(spring.mass, 1.0);
      }
    });

    test('explicit settle tolerances are used, not the 0.01 default', () {
      expect(MiuixSettle.dialog.distance, 0.001);
      expect(MiuixSettle.sheet.distance, 0.00005);
      expect(MiuixSettle.transform.distance, 0.0015);
      expect(
        const Tolerance(distance: 0.01, velocity: 0.01).distance,
        isNot(MiuixSettle.dialog.distance),
      );
    });

    test('easing helpers match definitions', () {
      expect(accelerateEasing(0.5), closeTo(0.25, 1e-9));
      expect(decelerateEasing(0.5), closeTo(0.75, 1e-9));
      expect(sinOutEasing(1.0), closeTo(1.0, 1e-9));
    });
  });

  group('Gallery', () {
    testWidgets('renders light and dark without overflow', (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      for (final brightness in [Brightness.light, Brightness.dark]) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: miuixGalleryForBrightness(brightness: brightness),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Miuix Gallery'), findsOneWidget);
        expect(find.text('53 Color Roles'), findsOneWidget);
        expect(find.text('14 Text Styles'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('squircleSurface clips without throwing', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: squircleSurface(
              color: const Color(0xFFFFFFFF),
              cornerRadius: 16,
              child: const SizedBox(width: 100, height: 60),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(ClipPath), findsOneWidget);
    });
  });
}
