// Miuix selection controls — rewritten from Miuix.
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/miuix_theme.dart';

class MiuixSwitch extends StatefulWidget {
  const MiuixSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.activeColor,
    this.inactiveColor,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool enabled;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  State<MiuixSwitch> createState() => _MiuixSwitchState();
}

class _MiuixSwitchState extends State<MiuixSwitch> {
  bool _pressed = false;
  double? _dragPosition;

  bool get _enabled => widget.enabled && widget.onChanged != null;

  void _toggle() {
    if (!_enabled) return;
    widget.onChanged!(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final checked = widget.value;
    final track = !_enabled
        ? (checked ? c.disabledPrimary : c.disabledSecondary)
        : (checked ? (widget.activeColor ?? c.primary) : (widget.inactiveColor ?? c.secondary));
    final thumb = !_enabled
        ? (checked ? c.disabledOnPrimary : c.disabledOnSecondary)
        : (checked ? c.onPrimary : c.onSecondary);
    final position = _dragPosition ?? (checked ? 1.0 : 0.0);
    return Semantics(
      toggled: checked,
      enabled: _enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onHorizontalDragStart: _enabled
            ? (details) => setState(() {
                _pressed = true;
                _dragPosition = (details.localPosition.dx - 4 - 10) / 21;
              })
            : null,
        onHorizontalDragUpdate: _enabled
            ? (details) => setState(() {
                _dragPosition = ((details.localPosition.dx - 4 - 10) / 21)
                    .clamp(0.0, 1.0);
              })
            : null,
        onHorizontalDragEnd: _enabled
            ? (details) {
                final target = (_dragPosition ?? 0) >= 0.5;
                setState(() {
                  _pressed = false;
                  _dragPosition = null;
                });
                if (target != widget.value) widget.onChanged!(target);
              }
            : null,
        onHorizontalDragCancel: _enabled
            ? () => setState(() {
                _pressed = false;
                _dragPosition = null;
              })
            : null,
        child: SizedBox(
          width: 49,
          height: 28,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: track,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 4 + 21 * position,
                  top: 4,
                  child: AnimatedScale(
                    scale: _pressed ? 1.127 : 1.0,
                    duration: const Duration(milliseconds: 120),
                    curve: Curves.easeOut,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: thumb,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox(width: 20, height: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MiuixCheckbox extends StatefulWidget {
  const MiuixCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.tristate = false,
    this.size = 26,
  });

  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final bool enabled;
  final bool tristate;
  final double size;

  @override
  State<MiuixCheckbox> createState() => _MiuixCheckboxState();
}

class _MiuixCheckboxState extends State<MiuixCheckbox> {
  bool _pressed = false;

  bool get _enabled => widget.enabled && widget.onChanged != null;

  void _toggle() {
    if (!_enabled) return;
    if (widget.tristate) {
      final next = widget.value == null
          ? true
          : widget.value!
          ? false
          : null;
      widget.onChanged!(next);
    } else {
      widget.onChanged!(!(widget.value ?? false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final checked = widget.value == true;
    final indeterminate = widget.value == null;
    final bg = !_enabled
        ? (checked ? c.disabledPrimary : c.disabledSecondary)
        : (checked || indeterminate ? c.primary : c.secondary);
    final fg = !_enabled
        ? c.disabledOnPrimary
        : (checked || indeterminate ? c.onPrimary : c.secondary);
    return Semantics(
      checked: checked,
      mixed: indeterminate,
      enabled: _enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toggle,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.85 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.fastOutSlowIn,
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: checked
                ? CustomPaint(painter: _CheckPainter(color: fg))
                : indeterminate
                ? Center(
                    child: Container(
                      width: widget.size * 0.5,
                      height: widget.size * 0.09,
                      color: fg,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 26.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(5 * scale, 9.4 * scale)
      ..lineTo(10.3 * scale, 14.9 * scale)
      ..lineTo(17.9 * scale, 5.1 * scale);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) => oldDelegate.color != color;
}

class MiuixRadioButton extends StatelessWidget {
  const MiuixRadioButton({
    super.key,
    required this.selected,
    required this.onClick,
    this.enabled = true,
    this.size = 22,
  });

  final bool selected;
  final VoidCallback? onClick;
  final bool enabled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final active = enabled && onClick != null;
    final color = !active
        ? c.disabledPrimary
        : (selected ? c.primary : c.outline);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: active ? onClick : null,
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RadioPainter(color: color, selected: selected, size: size),
          ),
        ),
      ),
    );
  }
}

class _RadioPainter extends CustomPainter {
  const _RadioPainter({
    required this.color,
    required this.selected,
    required this.size,
  });
  final Color color;
  final bool selected;
  final double size;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final center = Offset(size / 2, size / 2);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawCircle(center, size / 2 - 1, stroke);
    if (selected) {
      canvas.drawCircle(
        center,
        size * 0.27,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(_RadioPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.selected != selected ||
      oldDelegate.size != size;
}

class MiuixSlider extends StatefulWidget {
  const MiuixSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.enabled = true,
    this.height = 28,
    this.activeColor,
    this.inactiveColor,
    this.thumbColor,
    this.thumbRadius,
    this.trackHeight,
    this.semanticFormatterCallback,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;
  final bool enabled;
  final double height;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? thumbColor;
  final double? thumbRadius;
  final double? trackHeight;
  final String Function(double value)? semanticFormatterCallback;

  @override
  State<MiuixSlider> createState() => _MiuixSliderState();
}

class _MiuixSliderState extends State<MiuixSlider> {
  bool _dragging = false;

  bool get _enabled => widget.enabled && widget.onChanged != null;

  double _snap(double raw) {
    final clamped = raw.clamp(widget.min, widget.max);
    if (widget.divisions != null && widget.divisions! > 0) {
      final step = (widget.max - widget.min) / widget.divisions!;
      return (widget.min + ((clamped - widget.min) / step).round() * step)
          .clamp(widget.min, widget.max);
    }
    return clamped;
  }

  double _valueAt(double dx, double width, double radius) {
    final usable = math.max(1.0, width - radius * 2);
    final fraction = ((dx - radius) / usable).clamp(0.0, 1.0);
    return _snap(widget.min + (widget.max - widget.min) * fraction);
  }

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final active = _enabled
        ? (widget.activeColor ?? c.primary)
        : c.disabledPrimarySlider;
    final inactive = widget.inactiveColor ?? c.sliderBackground;
    final thumb = _enabled
        ? (widget.thumbColor ?? c.onPrimary)
        : c.disabledOnPrimary;
    final fraction = widget.max == widget.min
        ? 0.0
        : ((widget.value - widget.min) / (widget.max - widget.min))
              .clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final radius = widget.thumbRadius ?? widget.height * 0.36;
        void update(double dx) {
          final v = _valueAt(dx, width, radius);
          if (v != widget.value) widget.onChanged!(v);
        }

        return Semantics(
          slider: true,
          enabled: _enabled,
          value:
              widget.semanticFormatterCallback?.call(widget.value) ??
              '${widget.value}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _enabled
                ? (details) {
                    widget.onChangeStart?.call(widget.value);
                    update(details.localPosition.dx);
                    widget.onChangeEnd?.call(widget.value);
                  }
                : null,
            onHorizontalDragStart: _enabled
                ? (details) {
                    setState(() => _dragging = true);
                    widget.onChangeStart?.call(widget.value);
                    update(details.localPosition.dx);
                  }
                : null,
            onHorizontalDragUpdate: _enabled
                ? (details) => update(details.localPosition.dx)
                : null,
            onHorizontalDragEnd: _enabled
                ? (_) {
                    setState(() => _dragging = false);
                    widget.onChangeEnd?.call(widget.value);
                  }
                : null,
            onHorizontalDragCancel: _enabled
                ? () {
                    setState(() => _dragging = false);
                    widget.onChangeEnd?.call(widget.value);
                  }
                : null,
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: CustomPaint(
                painter: _SliderPainter(
                  fraction: fraction,
                  activeColor: active,
                  inactiveColor: inactive,
                  thumbColor: thumb,
                  thumbRadius: radius,
                  dragging: _dragging,
                  trackHeight: widget.trackHeight ?? widget.height * 0.214,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SliderPainter extends CustomPainter {
  const _SliderPainter({
    required this.fraction,
    required this.activeColor,
    required this.inactiveColor,
    required this.thumbColor,
    required this.thumbRadius,
    required this.dragging,
    required this.trackHeight,
  });

  final double fraction;
  final Color activeColor;
  final Color inactiveColor;
  final Color thumbColor;
  final double thumbRadius;
  final bool dragging;
  final double trackHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final r = thumbRadius;
    final trackHeight = this.trackHeight;
    final left = r;
    final right = size.width - r;
    final trackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, cy - trackHeight / 2, right - left, trackHeight),
      Radius.circular(trackHeight / 2),
    );
    canvas.drawRRect(trackRect, Paint()..color = inactiveColor);
    final centerX = left + (right - left) * fraction;
    final activeRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(left, cy - trackHeight / 2, centerX, cy + trackHeight / 2),
      Radius.circular(trackHeight / 2),
    );
    canvas.drawRRect(activeRect, Paint()..color = activeColor);
    final thumbR = dragging ? r * 1.127 : r;
    canvas.drawCircle(Offset(centerX, cy), thumbR, Paint()..color = thumbColor);
  }

  @override
  bool shouldRepaint(_SliderPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.inactiveColor != inactiveColor ||
      oldDelegate.thumbColor != thumbColor ||
      oldDelegate.thumbRadius != thumbRadius ||
      oldDelegate.dragging != dragging ||
      oldDelegate.trackHeight != trackHeight;
}
