// Squircle path geometry — rewritten from Miuix (compose-miuix-ui/miuix).
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0
//
// Port of miuix-material/.../internal/SquircleGeometry.kt (623 lines) to Dart.
// The 45-degree normalized corner is six cubic Bezier segments (19 points),
// with span clamping re-solving smoothing and Float32-rounding convexity repair
// so Skia's zero-tolerance Path.isConvex stays true.

import 'dart:math' as math;
import 'dart:typed_data';

import 'dart:ui' as material;

const double kDefaultSquircleExtension = 1.1;
const double kMinSquircleExtension = 1.0;
const double kMaxSquircleExtension = 2.0;
const double _circularDiagonalInset = 0.29289323;
const double _lnHalf = -0.6931472;
const int _halfCornerSegments = 3;
const int _halfCornerPointCount = _halfCornerSegments * 3 + 1;
const int kSquircleCornerPointCount = _halfCornerSegments * 2 * 3 + 1;
const int _anchorCount = _halfCornerSegments * 2 + 1;
const double _floatUlpScale = 1.1920929e-7;
const double _floatMinNormal = 1.1754944e-38;

double sanitizeSquircleExtension(double extension) {
  if (extension.isNaN) return kDefaultSquircleExtension;
  return extension.clamp(kMinSquircleExtension, kMaxSquircleExtension);
}

double _ln1p(double x) => math.log(1 + x);

double _expm1(double x) {
  if (x.abs() < 1e-5) {
    // Taylor series avoids catastrophic cancellation near zero.
    return x + x * x / 2 + x * x * x / 6 + x * x * x * x / 24;
  }
  return math.exp(x) - 1;
}

double smoothingForScale(double scale) {
  if (scale > 1) {
    final v = _lnHalf / _ln1p(-_circularDiagonalInset / scale) - 2;
    return v < 0 ? 0 : v;
  }
  return 0;
}

double squircleSmoothingForExtension(double extension) =>
    extension == kDefaultSquircleExtension
        ? smoothingForScale(kDefaultSquircleExtension)
        : smoothingForScale(extension);

final double defaultSquircleSmoothing = smoothingForScale(
  kDefaultSquircleExtension,
);

double squircleCornerSpan(double radius, double halfAxis, double extension) {
  if (radius <= 0) return 0;
  if (extension > 1) {
    return math.min(radius * extension, radius + (halfAxis - radius) * 0.5);
  }
  return radius;
}

/// Returns (spanX, spanY, smoothingX, smoothingY).
({double spanX, double spanY, double smoothingX, double smoothingY})
withSquircleCorner(
  double halfWidth,
  double halfHeight,
  double radius,
  double extension,
  double smoothing,
) {
  if (radius == 0) return (spanX: 0, spanY: 0, smoothingX: 0, smoothingY: 0);
  final desiredSpan = radius * extension;
  final x = squircleCornerSpan(radius, halfWidth, extension);
  final y = squircleCornerSpan(radius, halfHeight, extension);
  final smoothingX = x == desiredSpan ? smoothing : smoothingForScale(x / radius);
  final double smoothingY;
  if (y == x) {
    smoothingY = smoothingX;
  } else if (y == desiredSpan) {
    smoothingY = smoothing;
  } else {
    smoothingY = smoothingForScale(y / radius);
  }
  return (
    spanX: x,
    spanY: y,
    smoothingX: smoothingX,
    smoothingY: smoothingY,
  );
}

class _UnitCorner {
  _UnitCorner(this.x, this.y);
  final Float64List x;
  final Float64List y;
}

_UnitCorner _buildUnitCorner(double smoothingX, double smoothingY) {
  final unitX = Float64List(kSquircleCornerPointCount);
  final unitY = Float64List(kSquircleCornerPointCount);
  _populateUnitCorner(smoothingX, smoothingY, unitX, unitY);
  return _UnitCorner(unitX, unitY);
}

final _UnitCorner _defaultSymmetric = _buildUnitCorner(
  defaultSquircleSmoothing,
  defaultSquircleSmoothing,
);
final _UnitCorner _defaultHorizontalCap = _buildUnitCorner(
  defaultSquircleSmoothing,
  0,
);
final _UnitCorner _defaultVerticalCap = _buildUnitCorner(
  0,
  defaultSquircleSmoothing,
);

double _cachedSmoothingX = double.nan;
double _cachedSmoothingY = double.nan;
_UnitCorner? _cachedUnit;

_UnitCorner _unitCorner(double smoothingX, double smoothingY) {
  if (smoothingX == defaultSquircleSmoothing) {
    if (smoothingY == defaultSquircleSmoothing) return _defaultSymmetric;
    if (smoothingY == 0) return _defaultHorizontalCap;
  }
  if (smoothingX == 0 && smoothingY == defaultSquircleSmoothing) {
    return _defaultVerticalCap;
  }
  if (smoothingX == _cachedSmoothingX && smoothingY == _cachedSmoothingY) {
    return _cachedUnit!;
  }
  final built = _buildUnitCorner(smoothingX, smoothingY);
  _cachedSmoothingX = smoothingX;
  _cachedSmoothingY = smoothingY;
  _cachedUnit = built;
  return built;
}

void _populateUnitCorner(
  double smoothingX,
  double smoothingY,
  Float64List unitX,
  Float64List unitY,
) {
  final ex = 2 + smoothingX;
  final ey = 2 + smoothingY;
  final midInsetX = -_expm1(_lnHalf / ex);
  final midInsetY = smoothingX == smoothingY
      ? midInsetX
      : -_expm1(_lnHalf / ey);

  _writeUnitCornerHalf(
    smoothing: smoothingX,
    exponent: ex,
    otherExponent: ey,
    end: 1 - midInsetX,
    midInset: midInsetX,
    otherMidInset: midInsetY,
    forward: true,
    unitX: unitX,
    unitY: unitY,
  );
  if (smoothingX == smoothingY) {
    for (var i = 0; i < _halfCornerPointCount - 1; i++) {
      final mirror = kSquircleCornerPointCount - 1 - i;
      unitX[mirror] = unitY[i];
      unitY[mirror] = unitX[i];
    }
  } else {
    _writeUnitCornerHalf(
      smoothing: smoothingY,
      exponent: ey,
      otherExponent: ex,
      end: 1 - midInsetY,
      midInset: midInsetY,
      otherMidInset: midInsetX,
      forward: false,
      unitX: unitX,
      unitY: unitY,
    );
  }
}

void _writeUnitCornerHalf({
  required double smoothing,
  required double exponent,
  required double otherExponent,
  required double end,
  required double midInset,
  required double otherMidInset,
  required bool forward,
  required Float64List unitX,
  required Float64List unitY,
}) {
  void setUnit(int halfIndex, double alongInset, double edgeInset) {
    if (forward) {
      unitX[halfIndex] = alongInset;
      unitY[halfIndex] = edgeInset;
    } else {
      final target = kSquircleCornerPointCount - 1 - halfIndex;
      unitX[target] = edgeInset;
      unitY[target] = alongInset;
    }
  }

  setUnit(0, 1, 0);
  var q = 0.0;
  var inset = 0.0;
  var slope = 0.0;
  for (var step = 1; step <= _halfCornerSegments; step++) {
    final isMid = step == _halfCornerSegments;
    final nextQ = isMid ? end : end * (step / _halfCornerSegments);
    final nextInset = isMid
        ? otherMidInset
        : _cornerInset(nextQ, exponent, otherExponent);
    final nextSlope = _cornerInsetSlope(
      nextQ,
      nextInset,
      exponent,
      otherExponent,
    );
    double u1;
    double d1;
    double u2;
    double d2;
    if (step == 1 && smoothing > 0) {
      final joinU = nextSlope > 0
          ? (nextQ - nextInset / nextSlope).clamp(0.0, nextQ)
          : nextQ * (2 / 3);
      final midD = nextInset * 0.125;
      final exactMidU = midD > 0
          ? math
                .pow(-_expm1(otherExponent * _ln1p(-midD)), 1 / exponent)
                .toDouble()
          : 0.0;
      u1 = ((8 * exactMidU - nextQ) / 3 - joinU).clamp(0.0, joinU);
      d1 = 0;
      u2 = joinU;
      d2 = 0;
    } else {
      final handle = (nextQ - q) / 3;
      final apexU = nextSlope > slope
          ? ((nextInset - inset + slope * q - nextSlope * nextQ) /
                    (slope - nextSlope))
                .clamp(q, nextQ)
          : (q + nextQ) * 0.5;
      final h1 = math.min(handle, apexU - q);
      final h2 = math.min(handle, nextQ - apexU);
      u1 = q + h1;
      d1 = (inset + h1 * slope).clamp(inset, nextInset);
      u2 = nextQ - h2;
      d2 = (nextInset - h2 * nextSlope).clamp(inset, nextInset);
    }
    final base = (step - 1) * 3;
    setUnit(base + 1, 1 - u1, d1);
    setUnit(base + 2, 1 - u2, d2);
    if (!isMid) {
      setUnit(base + 3, 1 - nextQ, nextInset);
    } else if (forward) {
      setUnit(base + 3, midInset, nextInset);
    }
    q = nextQ;
    inset = nextInset;
    slope = nextSlope;
  }
}

double _cornerInset(double q, double exponent, double otherExponent) {
  if (q <= 0) return 0;
  return -_expm1(_ln1p(-math.pow(q, exponent).toDouble()) / otherExponent);
}

double _cornerInsetSlope(
  double q,
  double inset,
  double exponent,
  double otherExponent,
) {
  if (q <= 0) return 0;
  return exponent *
      math.pow(q, exponent - 1).toDouble() /
      (otherExponent *
          math.pow(1 - inset, otherExponent - 1).toDouble());
}

class _SquircleCorner {
  const _SquircleCorner(
    this.width,
    this.height,
    this.smoothingX,
    this.smoothingY,
  );
  final double width;
  final double height;
  final double smoothingX;
  final double smoothingY;
  static const empty = _SquircleCorner(0, 0, 0, 0);
}

void _enforceConvexCorner(Float64List px, Float64List py, Int32List hull) {
  const last = kSquircleCornerPointCount - 1;
  final xAsc = px[last] >= px[0];
  final yAsc = py[last] >= py[0];
  for (var i = 1; i < last; i++) {
    px[i] = xAsc
        ? px[i].clamp(px[i - 1], px[last])
        : px[i].clamp(px[last], px[i - 1]);
    py[i] = yAsc
        ? py[i].clamp(py[i - 1], py[last])
        : py[i].clamp(py[last], py[i - 1]);
  }

  _enforceAnchorHull(px, py, hull);

  for (var pass = 0; pass < kSquircleCornerPointCount; pass++) {
    var m = 0;
    for (var i = 0; i <= last; i++) {
      if (m > 0 &&
          px[i] == px[hull[m - 1]] &&
          py[i] == py[hull[m - 1]]) {
        if (i % 3 == 0) hull[m - 1] = i;
        continue;
      }
      hull[m++] = i;
    }

    var collapsed = false;
    var k = 0;
    while (k <= m - 3) {
      final a = hull[k];
      final b = hull[k + 1];
      final c = hull[k + 2];
      if (_isConvexTurn(px[a], py[a], px[b], py[b], px[c], py[c])) {
        k++;
        continue;
      }
      if (b % 3 == 0) {
        final fixed =
            (a % 3 != 0 &&
                _pullHandleInward(px, py, hull, m, k, beforeAnchor: true)) ||
            (c % 3 != 0 &&
                _pullHandleInward(px, py, hull, m, k + 2, beforeAnchor: false));
        if (fixed) {
          k++;
          continue;
        }
        if (a % 3 != 0) {
          _replaceHandle(px, py, a, px[b], py[b]);
        } else if (c % 3 != 0) {
          _replaceHandle(px, py, c, px[b], py[b]);
        } else {
          for (var idx = a + 1; idx < c; idx++) {
            px[idx] = px[a];
            py[idx] = py[a];
          }
        }
      } else {
        final segStart = (b ~/ 3) * 3;
        final anchorIdx = (b - segStart == 1) ? segStart : segStart + 3;
        _replaceHandle(px, py, b, px[anchorIdx], py[anchorIdx]);
      }
      collapsed = true;
      break;
    }
    if (!collapsed) return;
  }
}

void _enforceAnchorHull(Float64List px, Float64List py, Int32List hull) {
  const last = kSquircleCornerPointCount - 1;
  var n = 0;
  for (var a = 0; a <= last; a += 3) {
    final xi = px[a];
    final yi = py[a];
    if (n > 0 && xi == px[hull[n - 1]] && yi == py[hull[n - 1]]) {
      hull[_anchorCount + n - 1] = a;
      continue;
    }
    while (n >= 2 &&
        !_isConvexTurn(
          px[hull[n - 2]],
          py[hull[n - 2]],
          px[hull[n - 1]],
          py[hull[n - 1]],
          xi,
          yi,
        )) {
      n--;
    }
    hull[n] = a;
    hull[_anchorCount + n] = a;
    n++;
  }
  for (var i = 0; i < n - 1; i++) {
    final curEnd = hull[_anchorCount + i];
    final nxtStart = hull[i + 1];
    if (nxtStart > curEnd + 3) {
      final cx = px[curEnd];
      final cy = py[curEnd];
      for (var j = curEnd + 1; j < nxtStart; j++) {
        px[j] = cx;
        py[j] = cy;
      }
    }
  }
}

bool _pullHandleInward(
  Float64List px,
  Float64List py,
  Int32List hull,
  int m,
  int hPos, {
  required bool beforeAnchor,
}) {
  final dir = beforeAnchor ? -1 : 1;
  final tPos = hPos + dir;
  if (tPos < 0 || tPos >= m) return false;
  final oPos = hPos + dir * 2;
  final h = hull[hPos];
  final target = hull[tPos];
  final anchor = hull[hPos - dir];
  final other = hull[hPos - dir * 2];
  final outer = (oPos >= 0 && oPos < m) ? hull[oPos] : -1;
  final hx = px[h];
  final hy = py[h];
  final tx = px[target];
  final ty = py[target];
  final ax = px[anchor];
  final ay = py[anchor];
  final ox = px[other];
  final oy = py[other];

  final vx = ox - ax;
  final vy = oy - ay;
  final sign = -dir.toDouble();
  final dx = tx - hx;
  final dy = ty - hy;
  final rate = sign * (-dx * vy + dy * vx);
  if (!(rate > 0)) return false;
  final c0 = sign * ((ax - hx) * vy - (ay - hy) * vx);
  final tCross = c0 < 0 ? -c0 / rate : 0.0;
  if (!(tCross < 1)) return false;

  bool valid(double qx, double qy) {
    if ((qx == tx && qy == ty) || (qx == ax && qy == ay)) return false;
    if (beforeAnchor) {
      return (outer < 0 ||
              _isConvexTurn(px[outer], py[outer], tx, ty, qx, qy)) &&
          _isConvexTurn(tx, ty, qx, qy, ax, ay) &&
          _isConvexTurn(qx, qy, ax, ay, ox, oy);
    }
    return _isConvexTurn(ox, oy, ax, ay, qx, qy) &&
        _isConvexTurn(ax, ay, qx, qy, tx, ty) &&
        (outer < 0 ||
            _isConvexTurn(qx, qy, tx, ty, px[outer], py[outer]));
  }

  double lerpClamped(double a, double b, double t) {
    final v = a + (b - a) * t;
    return a <= b ? v.clamp(a, b) : v.clamp(b, a);
  }

  final absDx = dx.abs();
  final absDy = dy.abs();
  final ulpX = absDx > 0
      ? math.max(hx.abs() * _floatUlpScale, _floatMinNormal) / absDx
      : double.infinity;
  final ulpY = absDy > 0
      ? math.max(hy.abs() * _floatUlpScale, _floatMinNormal) / absDy
      : double.infinity;
  var lo = 0.0;
  var hi = 1.0;
  var bestX = double.nan;
  var bestY = double.nan;
  var t = math.max(
    tCross * 0.5,
    math.min(math.min(ulpX, ulpY) * 0.5, 0.25),
  );
  if (t < 1e-7) t = 1e-7;
  var found = false;
  while (t < 1) {
    final qx = lerpClamped(hx, tx, t);
    final qy = lerpClamped(hy, ty, t);
    if (valid(qx, qy)) {
      hi = t;
      bestX = qx;
      bestY = qy;
      found = true;
      break;
    }
    if (qx == tx && qy == ty) break;
    lo = t;
    final nextT = t < 0.5 ? t * 2 : (t + 1) * 0.5;
    if (nextT <= t) break;
    t = nextT;
  }
  if (!found) return false;

  for (var i = 0; i < 3; i++) {
    final mid = (lo + hi) * 0.5;
    if (mid <= lo || mid >= hi) continue;
    final qx = lerpClamped(hx, tx, mid);
    final qy = lerpClamped(hy, ty, mid);
    if (valid(qx, qy)) {
      hi = mid;
      bestX = qx;
      bestY = qy;
    } else {
      lo = mid;
    }
  }
  _replaceHandle(px, py, h, bestX, bestY);
  return true;
}

void _replaceHandle(
  Float64List px,
  Float64List py,
  int h,
  double newX,
  double newY,
) {
  final hx = px[h];
  final hy = py[h];
  final segStart = (h ~/ 3) * 3;
  for (var idx = segStart + 1; idx <= segStart + 2; idx++) {
    if (px[idx] == hx && py[idx] == hy) {
      px[idx] = newX;
      py[idx] = newY;
    }
  }
}

bool _isConvexTurn(
  double ax,
  double ay,
  double bx,
  double by,
  double cx,
  double cy,
) {
  if ((ay == by && by == cy) || (ax == bx && bx == cx)) return true;
  final dx1 = bx - ax;
  final dy1 = by - ay;
  final dx2 = cx - bx;
  final dy2 = cy - by;
  return dx1 * dy2 - dy1 * dx2 > 0;
}

void _addCorner(
  material.Path path,
  _SquircleCorner corner,
  double ox,
  double oy,
  double sx,
  double sy, {
  required bool horizontalFirst,
}) {
  if (corner.width == 0) return;
  final unit = _unitCorner(corner.smoothingX, corner.smoothingY);
  final px = Float64List(kSquircleCornerPointCount);
  final py = Float64List(kSquircleCornerPointCount);
  final hull = Int32List(kSquircleCornerPointCount);
  if (horizontalFirst) {
    for (var i = 0; i < kSquircleCornerPointCount; i++) {
      px[i] = ox + sx * unit.x[i];
      py[i] = oy + sy * unit.y[i];
    }
  } else {
    for (var i = 0; i < kSquircleCornerPointCount; i++) {
      final src = kSquircleCornerPointCount - 1 - i;
      px[i] = ox + sx * unit.x[src];
      py[i] = oy + sy * unit.y[src];
    }
  }
  _enforceConvexCorner(px, py, hull);
  for (var i = 1; i < kSquircleCornerPointCount; i += 3) {
    path.cubicTo(px[i], py[i], px[i + 1], py[i + 1], px[i + 2], py[i + 2]);
  }
}

/// Appends a squircle-rounded rectangle to [path].
void addSquircleRect(
  material.Path path, {
  required double width,
  required double height,
  double cornerRadius = 0,
  double topLeft = 0,
  double topRight = 0,
  double bottomRight = 0,
  double bottomLeft = 0,
  double extension = kDefaultSquircleExtension,
  bool squircleEnabled = true,
}) {
  if (width <= 0 || height <= 0) return;
  final ext = sanitizeSquircleExtension(extension);
  final halfMin = math.min(width, height) * 0.5;
  double sanitize(double r) => r > 0 ? math.min(r, halfMin) : 0.0;
  final tl = sanitize(topLeft == 0 ? cornerRadius : topLeft);
  final tr = sanitize(topRight == 0 ? cornerRadius : topRight);
  final br = sanitize(bottomRight == 0 ? cornerRadius : bottomRight);
  final bl = sanitize(bottomLeft == 0 ? cornerRadius : bottomLeft);

  if (!squircleEnabled || ext == 1.0) {
    path.addRRect(
      material.RRect.fromRectAndCorners(
        material.Rect.fromLTWH(0, 0, width, height),
        topLeft: material.Radius.circular(tl),
        topRight: material.Radius.circular(tr),
        bottomRight: material.Radius.circular(br),
        bottomLeft: material.Radius.circular(bl),
      ),
    );
    return;
  }
  if (math.max(math.max(tl, tr), math.max(br, bl)) == 0) {
    path.addRect(material.Rect.fromLTWH(0, 0, width, height));
    return;
  }

  final halfWidth = width * 0.5;
  final halfHeight = height * 0.5;
  final smoothing = squircleSmoothingForExtension(ext);
  _SquircleCorner resolve(double radius) {
    if (radius == 0) return _SquircleCorner.empty;
    final r = withSquircleCorner(
      halfWidth,
      halfHeight,
      radius,
      ext,
      smoothing,
    );
    return _SquircleCorner(
      r.spanX,
      r.spanY,
      r.smoothingX,
      r.smoothingY,
    );
  }

  final ctl = resolve(tl);
  final ctr = tr == tl ? ctl : resolve(tr);
  final cbr = br == tl ? ctl : resolve(br);
  final cbl = bl == tl ? ctl : resolve(bl);

  if (width == height &&
      ctl.width == halfWidth &&
      ctl.width == ctr.width &&
      ctl.width == cbr.width &&
      ctl.width == cbl.width) {
    path.addOval(material.Rect.fromLTWH(0, 0, width, height));
    return;
  }

  path.moveTo(ctl.width, 0);
  if (width - ctr.width > ctl.width) path.lineTo(width - ctr.width, 0);
  _addCorner(
    path,
    ctr,
    width,
    0,
    -ctr.width,
    ctr.height,
    horizontalFirst: true,
  );
  if (height - cbr.height > ctr.height) {
    path.lineTo(width, height - cbr.height);
  }
  _addCorner(
    path,
    cbr,
    width,
    height,
    -cbr.width,
    -cbr.height,
    horizontalFirst: false,
  );
  if (width - cbr.width > cbl.width) path.lineTo(cbl.width, height);
  _addCorner(
    path,
    cbl,
    0,
    height,
    cbl.width,
    -cbl.height,
    horizontalFirst: true,
  );
  if (height - cbl.height > ctl.height) {
    path.lineTo(0, ctl.height);
  }
  _addCorner(
    path,
    ctl,
    0,
    0,
    ctl.width,
    ctl.height,
    horizontalFirst: false,
  );
  path.close();
}

/// Builds a fresh squircle [Path] (for CustomPainter / ShapeBorder use).
material.Path buildSquirclePath({
  required double width,
  required double height,
  double cornerRadius = 0,
  double topLeft = 0,
  double topRight = 0,
  double bottomRight = 0,
  double bottomLeft = 0,
  double extension = kDefaultSquircleExtension,
  bool squircleEnabled = true,
}) {
  final path = material.Path();
  addSquircleRect(
    path,
    width: width,
    height: height,
    cornerRadius: cornerRadius,
    topLeft: topLeft,
    topRight: topRight,
    bottomRight: bottomRight,
    bottomLeft: bottomLeft,
    extension: extension,
    squircleEnabled: squircleEnabled,
  );
  return path;
}
