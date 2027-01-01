// Miuix press feedback — rewritten from Miuix (compose-miuix-ui/miuix).
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0
//
// Miuix does not use ripple: it overlays a rectangular color block and
// optionally sinks (scale 0.94) or tilts (8 degrees) the whole surface.

import 'dart:async';

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../theme/miuix_motion.dart';
import '../theme/miuix_theme.dart';
import '../shape/squircle_border.dart';

/// Pure visual overlay: a rectangular translucent block (not a circular ripple).
class MiuixIndication extends StatelessWidget {
  const MiuixIndication({
    super.key,
    required this.pressed,
    this.hovered = false,
    this.focused = false,
    this.borderRadius = 0,
    this.color,
    this.child,
  });

  final bool pressed;
  final bool hovered;
  final bool focused;
  final double borderRadius;
  final Color? color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final miuix = MiuixTheme.of(context);
    final isDark = miuix.isDark;
    final base = color ?? miuix.colors.onBackground;
    final pressAlpha = isDark ? 36 / 255 : 20 / 255;
    final hoverAlpha = isDark ? 0.06 : 0.08;
    final focusAlpha = isDark ? 0.12 : 0.08;
    final alpha = pressed
        ? pressAlpha
        : focused
        ? focusAlpha
        : hovered
        ? hoverAlpha
        : 0.0;
    return Stack(
      children: [
        ?child,
        if (alpha > 0)
          Positioned.fill(
            child: IgnorePointer(
              child: ClipPath(
                clipper: MiuixSquircleClipper(cornerRadius: borderRadius),
                child: ColoredBox(color: base.withValues(alpha: alpha)),
              ),
            ),
          ),
      ],
    );
  }
}

/// Wraps any tappable surface with Miuix rectangular press feedback.
class MiuixPressable extends StatefulWidget {
  const MiuixPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.borderRadius = 16,
    this.sink = false,
    this.tilt = false,
    this.pressed,
    this.semanticLabel,
    this.selected,
    this.semanticTooltip,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool enabled;
  final double borderRadius;
  final bool sink;
  final bool tilt;
  final ValueChanged<bool>? pressed;
  final String? semanticLabel;
  final bool? selected;
  final String? semanticTooltip;

  @override
  State<MiuixPressable> createState() => _MiuixPressableState();
}

class _MiuixPressableState extends State<MiuixPressable>
    with TickerProviderStateMixin {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;
  Offset _pressPosition = Offset.zero;
  Timer? _holdTimer;
  late final AnimationController _scaleController;
  late final AnimationController _tiltController;
  double _tiltX = 0;
  double _tiltY = 0;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController.unbounded(vsync: this);
    _tiltController = AnimationController.unbounded(vsync: this);
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _scaleController.dispose();
    _tiltController.dispose();
    super.dispose();
  }

  void _animate(AnimationController controller, double to, (double, double) spec) {
    controller.animateWith(
      SpringSimulation(
        folmeSpring(spec.$1, spec.$2),
        controller.value,
        to,
        controller.velocity,
        tolerance: MiuixSettle.transform,
      ),
    );
  }

  void _setPressed(bool value, {Offset? position}) {
    if (!widget.enabled) return;
    if (position != null) _pressPosition = position;
    if (value) {
      _holdTimer?.cancel();
      if (!_pressed) {
        setState(() => _pressed = true);
        widget.pressed?.call(true);
        if (widget.sink) _animate(_scaleController, 0.94, MiuixMotion.sink);
        if (widget.tilt) {
          _tiltX = (_pressPosition.dy - 100) / 100 * 8 * 0.0174532925;
          _tiltY = -(_pressPosition.dx - 100) / 100 * 8 * 0.0174532925;
          _animate(_tiltController, 1, MiuixMotion.tilt);
        }
      }
    } else {
      // Miuix keeps the pressed look for 200ms after release.
      _holdTimer?.cancel();
      _holdTimer = Timer(
        const Duration(milliseconds: MiuixMotion.pressReleaseHoldMs),
        () {
          if (!mounted) return;
          setState(() => _pressed = false);
          widget.pressed?.call(false);
          if (widget.sink) _animate(_scaleController, 1, MiuixMotion.sink);
          if (widget.tilt) _animate(_tiltController, 0, MiuixMotion.tilt);
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget child = widget.child;
    if (widget.tilt) {
      child = AnimatedBuilder(
        animation: _tiltController,
        child: child,
        builder: (context, child) {
          final t = _tiltController.value;
          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(_tiltX * t)
            ..rotateY(_tiltY * t);
          return Transform(alignment: Alignment.center, transform: matrix, child: child);
        },
      );
    }
    if (widget.sink) {
      child = AnimatedBuilder(
        animation: _scaleController,
        child: child,
        builder: (context, child) => Transform.scale(
          scale: _scaleController.value == 0 ? 1 : _scaleController.value,
          child: child,
        ),
      );
    }
    child = MiuixIndication(
      pressed: _pressed,
      hovered: _hovered,
      focused: _focused,
      borderRadius: widget.borderRadius,
      child: child,
    );
    return Semantics(
      button: widget.onTap != null,
      selected: widget.selected,
      label: widget.semanticLabel,
      tooltip: widget.semanticTooltip,
      child: MouseRegion(
        cursor: widget.enabled && widget.onTap != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: FocusableActionDetector(
          enabled: widget.enabled,
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          child: Listener(
            onPointerDown: (event) => _setPressed(true, position: event.localPosition),
            onPointerUp: (_) => _setPressed(false),
            onPointerCancel: (_) => _setPressed(false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.enabled ? widget.onTap : null,
              onLongPress: widget.enabled ? widget.onLongPress : null,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// SinkFeedback: scales its child to 0.94 while pressed, with intensity
/// attenuated by size (2 / (1 + sizeRatio), reference side 160dp).
class SinkFeedback extends StatefulWidget {
  const SinkFeedback({
    super.key,
    required this.child,
    this.enabled = true,
    this.onTap,
    this.referenceSide = 160,
  });

  final Widget child;
  final bool enabled;
  final VoidCallback? onTap;
  final double referenceSide;

  @override
  State<SinkFeedback> createState() => _SinkFeedbackState();
}

class _SinkFeedbackState extends State<SinkFeedback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _target = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 1);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _down() {
    if (!widget.enabled) return;
    setState(() => _target = 0.94);
    _animate();
  }

  void _up() {
    setState(() => _target = 1);
    _animate();
  }

  void _animate() {
    _controller.animateWith(
      SpringSimulation(
        folmeSpring(MiuixMotion.sink.$1, MiuixMotion.sink.$2),
        _controller.value,
        _target,
        _controller.velocity,
        tolerance: MiuixSettle.transform,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _down(),
      onTapUp: (_) => _up(),
      onTapCancel: _up,
      onTap: widget.enabled ? widget.onTap : null,
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) =>
            Transform.scale(scale: _controller.value, child: child),
      ),
    );
  }
}

/// TiltFeedback: tilts up to 8 degrees toward the press point.
class TiltFeedback extends StatefulWidget {
  const TiltFeedback({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<TiltFeedback> createState() => _TiltFeedbackState();
}

class _TiltFeedbackState extends State<TiltFeedback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _rx = 0;
  double _ry = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animate(double to) {
    _controller.animateWith(
      SpringSimulation(
        folmeSpring(MiuixMotion.tilt.$1, MiuixMotion.tilt.$2),
        _controller.value,
        to,
        _controller.velocity,
        tolerance: MiuixSettle.transform,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        if (!widget.enabled) return;
        final size = context.size ?? Size.zero;
        final dx = size.width == 0 ? 0.0 : (event.localPosition.dx / size.width - 0.5) * 2;
        final dy = size.height == 0 ? 0.0 : (event.localPosition.dy / size.height - 0.5) * 2;
        _rx = dy * 8 * 0.0174532925;
        _ry = -dx * 8 * 0.0174532925;
        _animate(1);
      },
      onPointerUp: (_) => _animate(0),
      onPointerCancel: (_) => _animate(0),
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final t = _controller.value;
          final matrix = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(_rx * t)
            ..rotateY(_ry * t);
          return Transform(alignment: Alignment.center, transform: matrix, child: child);
        },
      ),
    );
  }
}
