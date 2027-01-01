import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jmcomic3/miuix/miuix.dart';

import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold, Colors;

void main() {
  testWidgets('liquid glass renders content with a backdrop filter', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.indigo,
          body: Center(
            child: SizedBox(
              width: 320,
              height: 96,
              child: MiuixLiquidGlass(
                cornerRadius: 48,
                child: Center(
                  child: Text(
                    'Liquid glass',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Liquid glass'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disabled liquid glass skips the backdrop pass', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 96,
            child: MiuixLiquidGlass(
              enabled: false,
              child: const Center(child: Text('No backdrop')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('No backdrop'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('glass card stays tappable and respects its margin', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: MiuixGlassCard(
              cornerRadius: 24,
              insideMargin: const EdgeInsets.all(16),
              onClick: () => taps++,
              child: const Text('Glass card'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Glass card'));
    await tester.pump();
    expect(taps, 1);
    expect(tester.getSize(find.byType(MiuixLiquidGlass)).height, greaterThan(32));
    expect(tester.takeException(), isNull);
  });

  testWidgets('glass dialogs and bottom sheets use the glass panel', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                GestureDetector(
                  onTap: () => showMiuixDialog<void>(
                    context: context,
                    title: 'Glass dialog',
                  ),
                  child: const Text('Open dialog'),
                ),
                GestureDetector(
                  onTap: () => showMiuixBottomSheet<void>(
                    context: context,
                    title: 'Glass sheet',
                    builder: (_) => const Text('Sheet body'),
                  ),
                  child: const Text('Open sheet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    expect(find.text('Glass dialog'), findsOneWidget);
    expect(find.byType(MiuixLiquidGlass), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Glass sheet'), findsOneWidget);
    expect(find.text('Sheet body'), findsOneWidget);
    expect(find.byType(MiuixLiquidGlass), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
