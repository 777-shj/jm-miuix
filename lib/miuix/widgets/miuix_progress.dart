// Miuix progress indicators — rewritten from Miuix.
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/miuix_theme.dart';

class MiuixLinearProgress extends StatefulWidget {
  const MiuixLinearProgress({
    super.key,
    this.value,
    this.height = 6,
    this.color,
    this.backgroundColor,
  });

  /// Null means indeterminate.
  final double? value;
  final double height;
  final Color? color;
  final Color? backgroundColor;

  @override
  State<MiuixLinearProgress> createState() => _MiuixLinearProgressState();
}

class _MiuixLinearProgressState extends State<MiuixLinearProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    );
    if (widget.value == null) _controller.repeat();
  }

  @override
  void didUpdateWidget(MiuixLinearProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == null && !_controller.isAnimating) {
      _controller.repeat();
    } else if (widget.value != null && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final fg = widget.color ?? c.primary;
    final bg = widget.backgroundColor ?? c.secondaryContainer;
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: widget.value != null
          ? CustomPaint(
              painter: _LinearProgressPainter(
                progress: widget.value!.clamp(0.0, 1.0),
                color: fg,
                backgroundColor: bg,
                height: widget.height,
              ),
            )
          : AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _LinearProgressPainter(
                  progress: _controller.value,
                  color: fg,
                  backgroundColor: bg,
                  height: widget.height,
                  indeterminate: true,
                ),
              ),
            ),
    );
  }
}

class _LinearProgressPainter extends CustomPainter {
  const _LinearProgressPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
    required this.height,
    this.indeterminate = false,
  });

  final double progress;
  final Color color;
  final Color backgroundColor;
  final double height;
  final bool indeterminate;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(height / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, r),
      Paint()..color = backgroundColor,
    );
    if (!indeterminate) {
      final w = height + (size.width - height) * progress;
      if (w > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, size.height), r),
          Paint()..color = color,
        );
      }
      return;
    }
    final segmentWidth = size.width * 0.45;
    final travel = size.width + segmentWidth;
    final start = -segmentWidth + travel * progress;
    final rect = Rect.fromLTWH(start, 0, segmentWidth, size.height)
        .intersect(const Rect.fromLTWH(0, 0, double.infinity, double.infinity));
    if (rect.width <= 0) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(start, 0, segmentWidth, size.height),
        r,
      ),
      Paint()..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LinearProgressPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.height != height ||
      oldDelegate.indeterminate != indeterminate;
}

class MiuixCircularProgress extends StatefulWidget {
  const MiuixCircularProgress({
    super.key,
    this.value,
    this.size = 30,
    this.strokeWidth = 4,
    this.color,
    this.backgroundColor,
  });

  final double? value;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? backgroundColor;

  @override
  State<MiuixCircularProgress> createState() => _MiuixCircularProgressState();
}

class _MiuixCircularProgressState extends State<MiuixCircularProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    if (widget.value == null) _controller.repeat();
  }

  @override
  void didUpdateWidget(MiuixCircularProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == null && !_controller.isAnimating) {
      _controller.repeat();
    } else if (widget.value != null && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final fg = widget.color ?? c.primary;
    final bg = widget.backgroundColor ?? c.secondaryContainer;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: widget.value != null
          ? CustomPaint(
              painter: _CircularProgressPainter(
                progress: widget.value!.clamp(0.0, 1.0),
                color: fg,
                backgroundColor: bg,
                strokeWidth: widget.strokeWidth,
                rotation: 0,
              ),
            )
          : AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _CircularProgressPainter(
                  progress: null,
                  color: fg,
                  backgroundColor: bg,
                  strokeWidth: widget.strokeWidth,
                  rotation: _controller.value * 2 * math.pi,
                ),
              ),
            ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  const _CircularProgressPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
    required this.strokeWidth,
    required this.rotation,
  });

  final double? progress;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;
  final double rotation;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, bgPaint);
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    if (progress != null) {
      final sweep = (0.1 + (360 - 0.1) * progress!) * math.pi / 180;
      canvas.drawArc(rect, -math.pi / 2, sweep, false, fgPaint);
    } else {
      final t = rotation / (2 * math.pi);
      final sweepDeg = t < 0.5 ? 120 * (t * 2) : 120 - 90 * ((t - 0.5) * 2);
      canvas.drawArc(
        rect,
        rotation,
        sweepDeg * math.pi / 180,
        false,
        fgPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_CircularProgressPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.rotation != rotation;
}

class MiuixInfiniteProgress extends StatefulWidget {
  const MiuixInfiniteProgress({
    super.key,
    this.size = 20,
    this.strokeWidth = 2,
    this.dotSize = 2,
    this.color,
  });

  final double size;
  final double strokeWidth;
  final double dotSize;
  final Color? color;

  @override
  State<MiuixInfiniteProgress> createState() => _MiuixInfiniteProgressState();
}

class _MiuixInfiniteProgressState extends State<MiuixInfiniteProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final fg = widget.color ?? c.primary;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _InfinitePainter(
            rotation: _controller.value * 2 * math.pi,
            color: fg,
            strokeWidth: widget.strokeWidth,
            dotSize: widget.dotSize,
          ),
        ),
      ),
    );
  }
}

class _InfinitePainter extends CustomPainter {
  const _InfinitePainter({
    required this.rotation,
    required this.color,
    required this.strokeWidth,
    required this.dotSize,
  });

  final double rotation;
  final Color color;
  final double strokeWidth;
  final double dotSize;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - strokeWidth;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, paint);
    final dotCenter = Offset(
      center.dx + math.cos(rotation) * (radius - dotSize),
      center.dy + math.sin(rotation) * (radius - dotSize),
    );
    canvas.drawCircle(
      dotCenter,
      dotSize,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_InfinitePainter oldDelegate) =>
      oldDelegate.rotation != rotation ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dotSize != dotSize;
}
