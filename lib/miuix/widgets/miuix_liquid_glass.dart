// Miuix liquid glass — rewritten/extended for JMComic3 from the Miuix glass
// design language (compose-miuix-ui/miuix, Apache-2.0).
//
// On Impeller (Android release default, iOS) the backdrop is refracted through
// a custom ImageFilter shader: a flat interior, a curved meniscus at the rim,
// chromatic dispersion and a cool specular glint. On Skia (widget tests and
// legacy devices) the panel degrades to blur + saturation + tint + rim, never
// throwing or drawing an unstyled fallback.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../shape/squircle_border.dart';
import '../theme/miuix_theme.dart';

enum MiuixGlassTone {
  /// Follow the active light/dark Miuix theme.
  auto,

  /// Milky light glass (explicit, regardless of the current theme).
  light,

  /// Smoked dark glass for overlay chrome over imagery (e.g. the reader).
  dark,
}

/// A reusable liquid-glass panel.
///
/// Keep this on chrome and floating surfaces (bars, dialogs, sheets, popups).
/// Never place it on every list row or on top of the reader canvas: the
/// backdrop snapshot is an offscreen pass, and long lists would pay for every
/// row on screen.
class MiuixLiquidGlass extends StatefulWidget {
  const MiuixLiquidGlass({
    super.key,
    required this.child,
    this.cornerRadius = 24,
    this.topLeft = 0,
    this.topRight = 0,
    this.bottomRight = 0,
    this.bottomLeft = 0,
    this.blurSigma = 20,
    this.refraction = 10,
    this.dispersion = 0.12,
    this.edgeWidth = 24,
    this.saturation = 1.35,
    this.specular = 0.10,
    this.tone = MiuixGlassTone.auto,
    this.tintColor,
    this.shadow = true,
    this.shadowBlur = 24,
    this.shadowOffset = const Offset(0, 10),
    this.shadowOpacity = 0.18,
    this.rimHighlight = true,
    this.enabled = true,
  });

  final Widget child;

  /// Squircle corner radius in logical pixels.
  final double cornerRadius;
  final double topLeft;
  final double topRight;
  final double bottomRight;
  final double bottomLeft;

  /// Backdrop blur, in logical pixels. Miuix converts a dp radius to
  /// sigma with a 0.45 factor; this parameter is already the sigma.
  final double blurSigma;

  /// Maximum rim displacement in logical pixels. 0 disables refraction and
  /// leaves only blur + tint (useful for very large panels).
  final double refraction;
  final double dispersion;

  /// Width of the bevel band where refraction happens, in logical pixels.
  final double edgeWidth;

  /// Backdrop saturation multiplier. Values above 1.0 are intentional here.
  final double saturation;
  final double specular;

  final MiuixGlassTone tone;

  /// Optional explicit tint overlay. When supplied the base gradient is
  /// replaced by this color; alpha is respected as given.
  final Color? tintColor;

  final bool shadow;
  final double shadowBlur;
  final Offset shadowOffset;
  final double shadowOpacity;
  final bool rimHighlight;
  final bool enabled;

  @override
  State<MiuixLiquidGlass> createState() => _MiuixLiquidGlassState();
}

class _MiuixLiquidGlassState extends State<MiuixLiquidGlass> {
  static Future<ui.FragmentProgram?>? _programFuture;

  ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;

  static Future<ui.FragmentProgram?> _loadProgram() {
    return _programFuture ??= ui.FragmentProgram.fromAsset(
      'shaders/miuix_liquid_glass.frag',
    ).then<ui.FragmentProgram?>((program) => program).catchError((
      Object error,
    ) {
      return null;
    });
  }

  @override
  void initState() {
    super.initState();
    if (ui.ImageFilter.isShaderFilterSupported) {
      _loadProgram().then((program) {
        if (mounted && program != null) {
          setState(() => _program = program);
        }
      });
    }
  }

  @override
  void dispose() {
    _shader?.dispose();
    _shader = null;
    super.dispose();
  }

  static List<double> _saturationMatrix(double s) {
    const lr = 0.2126;
    const lg = 0.7152;
    const lb = 0.0722;
    final inv = 1 - s;
    return <double>[
      lr * inv + s, lg * inv, lb * inv, 0, 0, //
      lr * inv, lg * inv + s, lb * inv, 0, 0, //
      lr * inv, lg * inv, lb * inv + s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }

  ui.ImageFilter _buildFilter(double dpr) {
    final blur = ui.ImageFilter.blur(
      sigmaX: math.max(0, widget.blurSigma) * dpr,
      sigmaY: math.max(0, widget.blurSigma) * dpr,
      tileMode: ui.TileMode.clamp,
    );
    final saturation = ui.ColorFilter.matrix(
      _saturationMatrix(widget.saturation),
    );
    final program = _program;
    if (program != null && ui.ImageFilter.isShaderFilterSupported) {
      try {
        _shader?.dispose();
        final shader = program.fragmentShader();
        _shader = shader;
        shader.setFloat(2, math.max(0, widget.refraction) * dpr);
        shader.setFloat(3, widget.dispersion.clamp(0.0, 0.5));
        shader.setFloat(4, widget.cornerRadius * dpr);
        shader.setFloat(5, widget.edgeWidth * dpr);
        shader.setFloat(6, widget.specular);
        final refraction = ui.ImageFilter.shader(
          shader,
          filterQuality: ui.FilterQuality.medium,
        );
        return ui.ImageFilter.compose(
          outer: saturation,
          inner: ui.ImageFilter.compose(outer: refraction, inner: blur),
        );
      } catch (_) {
        // Fall through to the universal blur/tint path.
      }
    }
    return ui.ImageFilter.compose(outer: saturation, inner: blur);
  }

  @override
  Widget build(BuildContext context) {
    final theme = MiuixTheme.of(context);
    final explicitDark = widget.tone == MiuixGlassTone.dark;
    final explicitLight = widget.tone == MiuixGlassTone.light;
    final dark = explicitDark || (!explicitLight && theme.isDark);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final squircleEnabled = MiuixSquircleEnabled.of(context);
    final clipper = MiuixSquircleClipper(
      cornerRadius: widget.cornerRadius,
      topLeft: widget.topLeft,
      topRight: widget.topRight,
      bottomRight: widget.bottomRight,
      bottomLeft: widget.bottomLeft,
      squircleEnabled: squircleEnabled,
    );

    Widget body = widget.child;
    final filter = widget.enabled ? _buildFilter(dpr) : null;

    if (filter != null) {
      body = ClipPath(
        clipper: clipper,
        child: BackdropFilter(
          filter: filter,
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(
                child: _GlassTint(
                  dark: dark,
                  explicitDark: explicitDark,
                  explicitLight: explicitLight,
                  tintColor: widget.tintColor,
                ),
              ),
              widget.child,
              if (widget.rimHighlight)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _LiquidGlassRimPainter(
                        clipper: clipper,
                        dark: dark,
                        strength: widget.shadow ? 1.0 : 0.85,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    } else {
      body = ClipPath(
        clipper: clipper,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: _GlassTint(
                dark: dark,
                explicitDark: explicitDark,
                explicitLight: explicitLight,
                tintColor: widget.tintColor,
              ),
            ),
            widget.child,
          ],
        ),
      );
    }

    Widget result = body;
    if (widget.shadow) {
      result = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(widget.cornerRadius),
            topRight: Radius.circular(widget.cornerRadius),
            bottomRight: Radius.circular(widget.cornerRadius),
            bottomLeft: Radius.circular(widget.cornerRadius),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF000000).withValues(
                alpha: widget.shadowOpacity,
              ),
              blurRadius: widget.shadowBlur,
              offset: widget.shadowOffset,
            ),
          ],
        ),
        child: result,
      );
    }
    return RepaintBoundary(child: result);
  }
}

class _GlassTint extends StatelessWidget {
  const _GlassTint({
    required this.dark,
    required this.explicitDark,
    required this.explicitLight,
    this.tintColor,
  });

  final bool dark;
  final bool explicitDark;
  final bool explicitLight;
  final Color? tintColor;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final Color top;
    final Color bottom;
    if (tintColor != null) {
      top = tintColor!;
      bottom = tintColor!;
    } else if (explicitDark) {
      // Smoked glass for the reader: white chrome must stay readable over any
      // manga page (including pure white spreads).
      top = const Color(0xBF1B1C21);
      bottom = const Color(0xB30D0E12);
    } else if (explicitLight) {
      top = const Color(0xD9FFFFFF);
      bottom = const Color(0xCCF2F3F7);
    } else if (dark) {
      top = Color.lerp(
        c.surfaceContainerHigh,
        const Color(0xFFFFFFFF),
        0.06,
      )!.withValues(alpha: 0.72);
      bottom = c.background.withValues(alpha: 0.60);
    } else {
      top = Color.lerp(
        c.background,
        const Color(0xFFFFFFFF),
        0.32,
      )!.withValues(alpha: 0.78);
      bottom = c.surfaceContainer.withValues(alpha: 0.64);
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [top, bottom],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.85, -1.0),
            radius: 1.35,
            colors: [
              const Color(0xFFFFFFFF).withValues(alpha: dark ? 0.16 : 0.34),
              const Color(0x00FFFFFF),
            ],
            stops: const [0.0, 0.62],
          ),
        ),
      ),
    );
  }
}

class _LiquidGlassRimPainter extends CustomPainter {
  const _LiquidGlassRimPainter({
    required this.clipper,
    required this.dark,
    required this.strength,
  });

  final MiuixSquircleClipper clipper;
  final bool dark;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final path = clipper.getClip(size);
    final light = const Color(0xFFFFFFFF);

    // Soft inner bevel glow, clipped to the glass contour.
    canvas.save();
    canvas.clipPath(path);
    final bevelRect = Rect.fromLTWH(
      -size.width * 0.18,
      -size.height * 0.9,
      size.width * 1.36,
      size.height * 1.55,
    );
    final bevelPaint = Paint()
      ..color = light.withValues(alpha: dark ? 0.075 : 0.10)
      ..maskFilter = ui.MaskFilter.blur(
        ui.BlurStyle.normal,
        math.max(6, math.min(size.width, size.height) * 0.08),
      );
    canvas.drawOval(bevelRect, bevelPaint);
    canvas.restore();

    // Broad bevel edge (1.6px) plus a crisp 1px specular rim.
    final bounds = Offset.zero & size;
    final broad = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          light.withValues(alpha: (dark ? 0.26 : 0.42) * strength),
          light.withValues(alpha: (dark ? 0.05 : 0.10) * strength),
          light.withValues(alpha: (dark ? 0.02 : 0.04) * strength),
          light.withValues(alpha: (dark ? 0.14 : 0.24) * strength),
        ],
        stops: const [0.0, 0.36, 0.64, 1.0],
      ).createShader(bounds);
    canvas.drawPath(path, broad);

    final crisp = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          light.withValues(alpha: (dark ? 0.42 : 0.78) * strength),
          light.withValues(alpha: (dark ? 0.10 : 0.22) * strength),
          light.withValues(alpha: (dark ? 0.05 : 0.12) * strength),
          light.withValues(alpha: (dark ? 0.20 : 0.42) * strength),
        ],
        stops: const [0.0, 0.32, 0.64, 1.0],
      ).createShader(bounds);
    canvas.drawPath(path, crisp);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassRimPainter oldDelegate) {
    return oldDelegate.dark != dark ||
        oldDelegate.strength != strength ||
        oldDelegate.clipper.cornerRadius != clipper.cornerRadius ||
        oldDelegate.clipper.topLeft != clipper.topLeft ||
        oldDelegate.clipper.topRight != clipper.topRight ||
        oldDelegate.clipper.bottomLeft != clipper.bottomLeft ||
        oldDelegate.clipper.bottomRight != clipper.bottomRight;
  }
}

/// Glass card with the same padding/hit behaviour as [MiuixCard], intended for
/// floating summaries and dialogs rather than for rows inside scrolling lists.
class MiuixGlassCard extends StatelessWidget {
  const MiuixGlassCard({
    super.key,
    required this.child,
    this.cornerRadius = 24,
    this.insideMargin = EdgeInsets.zero,
    this.tone = MiuixGlassTone.auto,
    this.onClick,
    this.enabled = true,
  });

  final Widget child;
  final double cornerRadius;
  final EdgeInsetsGeometry insideMargin;
  final MiuixGlassTone tone;
  final VoidCallback? onClick;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    Widget content = Padding(padding: insideMargin, child: child);
    if (onClick != null) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onClick,
        child: content,
      );
    }
    return MiuixLiquidGlass(
      cornerRadius: cornerRadius,
      tone: tone,
      enabled: enabled,
      child: content,
    );
  }
}
