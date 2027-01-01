// Thin Tooltip bridge: keeps semantics and `find.byTooltip` compatibility for
// migrated buttons while business pages avoid importing material_ui.
// Compatibility bridge: flutter_test's `find.byTooltip` recognizes only the
// SDK Material `Tooltip` type, so this single file isolates that dependency.
import 'package:flutter/material.dart' show Tooltip;
import 'package:flutter/widgets.dart';

class MiuixTooltip extends StatelessWidget {
  const MiuixTooltip({
    super.key,
    required this.message,
    required this.child,
    this.excludeFromSemantics = false,
  });

  final String message;
  final Widget child;
  final bool excludeFromSemantics;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: message,
    excludeFromSemantics: true,
    child: Semantics(
      tooltip: message,
      child: child,
    ),
  );
}
