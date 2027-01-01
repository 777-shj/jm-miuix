// Miuix overscroll — rewritten from Miuix (compose-miuix-ui/miuix).
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0
//
// Source: utils/SpringUtils.kt. Critical damping; high velocity (>5000) uses a
// 0.55s period instead of the standard 0.4s.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

const double kMiuixMaxFrameDeltaSeconds = 0.016;
const double kMiuixOverscrollMin = 0.001;
const double kMiuixHighVelocityThreshold = 5000.0;
const double kMiuixStandardSpringPeriod = 0.4;
const double kMiuixSlowerSpringPeriod = 0.55;

/// Damping distance for a normalized overscroll fraction x in [0, 1].
double obtainDampingDistance(double x, double range) {
  final t = x.clamp(0.0, 1.0);
  return (t - t * t + t * t * t / 3) * range;
}

/// Inverse of [obtainDampingDistance] for an offset.
double obtainTouchDistance(double offset, double range) {
  if (range == 0) return 0;
  final base = range - 3 * offset.abs();
  final sign = offset >= 0 ? 1.0 : -1.0;
  final magnitude = base <= 0
      ? 0.0
      : range - math.pow(range, 2 / 3).toDouble() *
                math.pow(base, 1 / 3).toDouble();
  return sign * magnitude;
}

/// Critical-damping spring operator (Euler integration) used by Miuix.
class SpringOperator {
  SpringOperator({this.velocity = 0, double naturalPeriod = 0.4}) {
    final omega = 2 * math.pi / naturalPeriod;
    stiffness = omega * omega;
    damping = 2 * omega;
  }

  double velocity;
  late final double stiffness;
  late final double damping;

  double update(double displacement, double dt) {
    final clamped = dt.clamp(0.0, kMiuixMaxFrameDeltaSeconds);
    final acceleration = -stiffness * displacement - damping * velocity;
    velocity += acceleration * clamped;
    return velocity;
  }

  double naturalPeriodForVelocity(double velocity) =>
      velocity.abs() > kMiuixHighVelocityThreshold
      ? kMiuixSlowerSpringPeriod
      : kMiuixStandardSpringPeriod;
}

class MiuixOverscrollPhysics extends BouncingScrollPhysics {
  const MiuixOverscrollPhysics({super.parent});

  @override
  MiuixOverscrollPhysics applyTo(ScrollPhysics? ancestor) {
    return MiuixOverscrollPhysics(parent: buildParent(ancestor));
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    if (!position.outOfRange) return offset;
    final range = position.hasContentDimensions && position.maxScrollExtent > 0
        ? position.maxScrollExtent
        : 1.0;
    final x = (offset.abs() / range).clamp(0.0, 1.0);
    final damped = obtainDampingDistance(x, range);
    return offset.isNegative ? -damped : damped;
  }

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: math.pow(2 * math.pi / kMiuixStandardSpringPeriod, 2).toDouble(),
    ratio: 1.0,
  );
}

class MiuixOverscrollBehavior extends ScrollBehavior {
  const MiuixOverscrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const MiuixOverscrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

class MiuixOverscroll extends StatelessWidget {
  const MiuixOverscroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ScrollConfiguration(
      behavior: const MiuixOverscrollBehavior(),
      child: child,
    );
  }
}
