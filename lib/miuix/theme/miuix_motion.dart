// Miuix motion — rewritten from Miuix (compose-miuix-ui/miuix).
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0
//
// Source: miuix-ui/.../theme/MiuixEasing.kt, DialogMotion.kt, SheetMotion.kt,
// GlassMotion.kt, ListPopupDefaults, Switch/Slider/Checkbox defaults.

import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/physics.dart';

/// The single spring parameterization used by Miuix:
///   angularFrequency = TAU / response
///   stiffness        = angularFrequency^2
///   damping          = 2 * dampingRatio * angularFrequency
SpringDescription folmeSpring(double damping, double response) {
  final w = 2 * math.pi / response;
  return SpringDescription(
    mass: 1.0,
    stiffness: w * w,
    damping: 2 * damping * w,
  );
}

/// Explicit settle tolerances (Miuix deliberately uses far tighter thresholds
/// than Flutter's default 0.01 distance tolerance).
class MiuixSettle {
  const MiuixSettle._();

  static const Tolerance dialog = Tolerance(
    distance: 0.001,
    velocity: 0.001,
  );
  static const Tolerance sheet = Tolerance(
    distance: 0.00005,
    velocity: 0.00005,
  );
  static const Tolerance transform = Tolerance(
    distance: 0.0015,
    velocity: 0.0015,
  );
  static const Tolerance slider = Tolerance(
    distance: 0.001,
    velocity: 0.001,
  );
  static const Tolerance sliderDrag = Tolerance(
    distance: 0.0001,
    velocity: 0.0001,
  );
}

/// Named spring constants (damping, response) from the Miuix source tables.
class MiuixMotion {
  const MiuixMotion._();

  // Press feedback.
  static const pressEnter = (0.99, 0.15);
  static const pressExit = (0.99, 0.30);
  static const hoverEnter = (1.0, 0.60);
  static const hoverExit = (0.96, 0.20);
  static const sink = (0.8, 0.6); // spring(0.8, 600)
  static const tilt = (0.6, 0.4); // spring(0.6, 400)
  static const pressReleaseHoldMs = 200;

  // Switch.
  static const switchThumb = (0.6, 0.346);
  static const switchThumbScale = (0.6, 0.1); // spring(0.6, 987)
  static const switchTrackColor = (0.99, 0.3); // spring(0.99, 438.6)

  // Slider.
  static const sliderThumb = (0.6, 0.1); // spring(0.6, 987)
  static const sliderDrag = (0.9, 0.0475); // spring(0.9, 1755)
  static const sliderRelease = (0.96, 0.11); // spring(0.96, 322)

  // Dialog.
  static const dialogSheetEnter = (0.82, 0.3);
  static const dialogGlassSheetEnter = (0.84, 0.3);
  static const dialogCenteredEnter = (0.8, 0.3);
  static const dialogGlassExit = (0.97, 0.33);
  static const dialogGlassExitInterrupted = (0.97, 0.45);

  // Sheet.
  static const sheetEnter = (0.9, 0.38);
  static const sheetBack = (0.85, 0.4);
  static const sheetGlassBack = (0.85, 0.35);
  static const sheetGlassDismiss = (0.9, 0.38);

  // Popup / list popup.
  static const listPopupSize = (0.82, 0.3625); // spring(0.82, 362.5)
  static const popupEnter = (0.8, 0.28);
  static const popupExit = (0.95, 0.2);
  static const popupPressExit = (1.0, 0.15);
  static const popupMorph = (0.82, 0.33);
  static const transformBoundsIn = (0.8, 0.4);
  static const transformBoundsOut = (0.8, 0.28);
  static const transformCenterIn = (0.8, 0.25);
  static const transformCenterOut = (0.8, 0.4);

  // Navigation.
  static const navIndicator = (0.7, 0.4);
  static const navIndicatorTrail = (0.75, 0.5);
  static const navDragFollow = (1.0, 0.15);
  static const navPressEnter = (1.0, 0.2);
  static const navPressExit = (0.95, 0.35);
  static const navShowHide = (1.0, 0.3);
  static const barExpand = (1.0, 0.3);
  static const barCollapse = (1.0, 0.15);
  static const barTrack = (1.0, 0.6);

  static const transformVisibilityThreshold = 0.0015;
  static const dialogProgressThreshold = 0.001;
  static const sheetProgressThreshold = 0.00005;
  static const topBarSnapStiffness = 2500.0;
  static const topBarSnapDampingRatio = 1.0;
  static const navPressScale = 0.9;
  static const navHideScale = 0.6;
}

SpringDescription springOf((double, double) spec) =>
    folmeSpring(spec.$1, spec.$2);

SpringSimulation simulationOf(
  (double, double) spec, {
  required double from,
  required double to,
  double velocity = 0,
  Tolerance tolerance = const Tolerance(distance: 0.001, velocity: 0.001),
}) {
  return SpringSimulation(
    springOf(spec),
    from,
    to,
    velocity,
    tolerance: tolerance,
  );
}

double accelerateEasing(double t, [double factor = 1]) =>
    math.pow(t, 2 * factor).toDouble();

double decelerateEasing(double t, [double factor = 1]) =>
    1 - math.pow(1 - t, 2 * factor).toDouble();

double sinOutEasing(double t) => math.sin(t * math.pi / 2);

// Common tween curves used by Miuix components.
const Curve miuixStandardCurve = Cubic(0.33, 0, 0.67, 1);
const Curve miuixFastOutSlowIn = Curves.fastOutSlowIn;
