// Squircle widgets & ShapeBorder — rewritten from Miuix (compose-miuix-ui/miuix).
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0

import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import 'squircle_path.dart';

class MiuixSquircleEnabled extends InheritedWidget {
  const MiuixSquircleEnabled({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  static bool of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<MiuixSquircleEnabled>();
    return scope?.enabled ?? true;
  }

  @override
  bool updateShouldNotify(MiuixSquircleEnabled oldWidget) =>
      oldWidget.enabled != enabled;
}

class _PathCache {
  static final Map<String, Path> _cache = <String, Path>{};

  static Path get(
    double width,
    double height, {
    double cornerRadius = 0,
    double topLeft = 0,
    double topRight = 0,
    double bottomRight = 0,
    double bottomLeft = 0,
    double extension = kDefaultSquircleExtension,
    bool enabled = true,
  }) {
    final key =
        '$width|$height|$cornerRadius|$topLeft|$topRight|$bottomRight|$bottomLeft|$extension|$enabled';
    final hit = _cache[key];
    if (hit != null) return hit;
    final path = buildSquirclePath(
      width: width,
      height: height,
      cornerRadius: cornerRadius,
      topLeft: topLeft,
      topRight: topRight,
      bottomRight: bottomRight,
      bottomLeft: bottomLeft,
      extension: extension,
      squircleEnabled: enabled,
    );
    if (_cache.length > 96) _cache.clear();
    _cache[key] = path;
    return path;
  }
}

@immutable
class MiuixSquircleBorder extends ShapeBorder {
  const MiuixSquircleBorder({
    this.cornerRadius = 0,
    this.topLeft = 0,
    this.topRight = 0,
    this.bottomRight = 0,
    this.bottomLeft = 0,
    this.extension = kDefaultSquircleExtension,
    this.squircleEnabled = true,
    this.side = BorderSide.none,
  });

  final double cornerRadius;
  final double topLeft;
  final double topRight;
  final double bottomRight;
  final double bottomLeft;
  final double extension;
  final bool squircleEnabled;
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final path = _PathCache.get(
      rect.width,
      rect.height,
      cornerRadius: cornerRadius,
      topLeft: topLeft,
      topRight: topRight,
      bottomRight: bottomRight,
      bottomLeft: bottomLeft,
      extension: extension,
      enabled: squircleEnabled,
    );
    return rect.topLeft == Offset.zero ? path : path.shift(rect.topLeft);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return getOuterPath(rect.deflate(side.width), textDirection: textDirection);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    final paint = side.toPaint();
    canvas.drawPath(getOuterPath(rect, textDirection: textDirection), paint);
  }

  @override
  ShapeBorder scale(double t) => MiuixSquircleBorder(
    cornerRadius: cornerRadius * t,
    topLeft: topLeft * t,
    topRight: topRight * t,
    bottomRight: bottomRight * t,
    bottomLeft: bottomLeft * t,
    extension: extension,
    squircleEnabled: squircleEnabled,
    side: side.scale(t),
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is MiuixSquircleBorder) {
      return MiuixSquircleBorder(
        cornerRadius: lerpDouble(cornerRadius, a.cornerRadius, t) ?? 0,
        topLeft: lerpDouble(topLeft, a.topLeft, t) ?? 0,
        topRight: lerpDouble(topRight, a.topRight, t) ?? 0,
        bottomRight: lerpDouble(bottomRight, a.bottomRight, t) ?? 0,
        bottomLeft: lerpDouble(bottomLeft, a.bottomLeft, t) ?? 0,
        extension: lerpDouble(extension, a.extension, t) ?? extension,
        squircleEnabled: squircleEnabled,
        side: BorderSide.lerp(side, a.side, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is MiuixSquircleBorder) return b.lerpFrom(this, 1 - t);
    return super.lerpTo(b, t);
  }
}

class MiuixSquircleClipper extends CustomClipper<Path> {
  const MiuixSquircleClipper({
    this.cornerRadius = 0,
    this.topLeft = 0,
    this.topRight = 0,
    this.bottomRight = 0,
    this.bottomLeft = 0,
    this.extension = kDefaultSquircleExtension,
    this.squircleEnabled = true,
  });

  final double cornerRadius;
  final double topLeft;
  final double topRight;
  final double bottomRight;
  final double bottomLeft;
  final double extension;
  final bool squircleEnabled;

  @override
  Path getClip(Size size) => _PathCache.get(
    size.width,
    size.height,
    cornerRadius: cornerRadius,
    topLeft: topLeft,
    topRight: topRight,
    bottomRight: bottomRight,
    bottomLeft: bottomLeft,
    extension: extension,
    enabled: squircleEnabled,
  );

  @override
  bool shouldReclip(MiuixSquircleClipper oldClipper) =>
      oldClipper.cornerRadius != cornerRadius ||
      oldClipper.topLeft != topLeft ||
      oldClipper.topRight != topRight ||
      oldClipper.bottomRight != bottomRight ||
      oldClipper.bottomLeft != bottomLeft ||
      oldClipper.extension != extension ||
      oldClipper.squircleEnabled != squircleEnabled;
}

/// Filled squircle surface without clipping children (cheapest option).
Widget squircleBackground({
  required Color color,
  required double cornerRadius,
  double topLeft = 0,
  double topRight = 0,
  double bottomRight = 0,
  double bottomLeft = 0,
  double extension = kDefaultSquircleExtension,
  BorderSide side = BorderSide.none,
  Widget? child,
}) {
  return DecoratedBox(
    decoration: ShapeDecoration(
      color: color,
      shape: MiuixSquircleBorder(
        cornerRadius: cornerRadius,
        topLeft: topLeft,
        topRight: topRight,
        bottomRight: bottomRight,
        bottomLeft: bottomLeft,
        extension: extension,
        side: side,
      ),
    ),
    child: child,
  );
}

/// Filled squircle that also clips its children to the squircle contour.
Widget squircleSurface({
  required Color color,
  required double cornerRadius,
  double topLeft = 0,
  double topRight = 0,
  double bottomRight = 0,
  double bottomLeft = 0,
  double extension = kDefaultSquircleExtension,
  BorderSide side = BorderSide.none,
  Widget? child,
}) {
  return ClipPath(
    clipper: MiuixSquircleClipper(
      cornerRadius: cornerRadius,
      topLeft: topLeft,
      topRight: topRight,
      bottomRight: bottomRight,
      bottomLeft: bottomLeft,
      extension: extension,
    ),
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: color,
        shape: MiuixSquircleBorder(
          cornerRadius: cornerRadius,
          topLeft: topLeft,
          topRight: topRight,
          bottomRight: bottomRight,
          bottomLeft: bottomLeft,
          extension: extension,
          side: side,
        ),
      ),
      child: child,
    ),
  );
}

Widget squircleClip({
  required double cornerRadius,
  double topLeft = 0,
  double topRight = 0,
  double bottomRight = 0,
  double bottomLeft = 0,
  double extension = kDefaultSquircleExtension,
  Widget? child,
}) {
  return ClipPath(
    clipper: MiuixSquircleClipper(
      cornerRadius: cornerRadius,
      topLeft: topLeft,
      topRight: topRight,
      bottomRight: bottomRight,
      bottomLeft: bottomLeft,
      extension: extension,
    ),
    child: child,
  );
}

Widget squircleBorder({
  required double width,
  required Color color,
  required double cornerRadius,
  double topLeft = 0,
  double topRight = 0,
  double bottomRight = 0,
  double bottomLeft = 0,
  double extension = kDefaultSquircleExtension,
  Widget? child,
}) {
  return CustomPaint(
    foregroundPainter: _SquircleBorderPainter(
      cornerRadius: cornerRadius,
      topLeft: topLeft,
      topRight: topRight,
      bottomRight: bottomRight,
      bottomLeft: bottomLeft,
      extension: extension,
      side: BorderSide(color: color, width: width),
    ),
    child: child,
  );
}

class _SquircleBorderPainter extends CustomPainter {
  const _SquircleBorderPainter({
    required this.cornerRadius,
    required this.topLeft,
    required this.topRight,
    required this.bottomRight,
    required this.bottomLeft,
    required this.extension,
    required this.side,
  });

  final double cornerRadius;
  final double topLeft;
  final double topRight;
  final double bottomRight;
  final double bottomLeft;
  final double extension;
  final BorderSide side;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _PathCache.get(
      size.width,
      size.height,
      cornerRadius: cornerRadius,
      topLeft: topLeft,
      topRight: topRight,
      bottomRight: bottomRight,
      bottomLeft: bottomLeft,
      extension: extension,
    );
    canvas.drawPath(path, side.toPaint());
  }

  @override
  bool shouldRepaint(_SquircleBorderPainter oldDelegate) =>
      oldDelegate.cornerRadius != cornerRadius ||
      oldDelegate.topLeft != topLeft ||
      oldDelegate.topRight != topRight ||
      oldDelegate.bottomRight != bottomRight ||
      oldDelegate.bottomLeft != bottomLeft ||
      oldDelegate.extension != extension ||
      oldDelegate.side != side;
}
