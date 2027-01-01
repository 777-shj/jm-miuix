import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jmcomic3/miuix/dev/miuix_gallery.dart';

void main() {
  testWidgets('gallery light golden', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: miuixGalleryForBrightness(brightness: Brightness.light),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MiuixGallery),
      matchesGoldenFile('goldens/miuix_gallery_light.png'),
    );
  });

  testWidgets('gallery dark golden', (tester) async {
    await tester.binding.setSurfaceSize(const Size(900, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: miuixGalleryForBrightness(brightness: Brightness.dark),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MiuixGallery),
      matchesGoldenFile('goldens/miuix_gallery_dark.png'),
    );
  });
}
