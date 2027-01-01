// Miuix text & icon primitives — rewritten from Miuix (compose-miuix-ui/miuix).
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/widgets.dart';

import '../theme/miuix_text_styles.dart';
import '../theme/miuix_theme.dart';

class MiuixText extends StatelessWidget {
  const MiuixText(
    this.data, {
    super.key,
    this.style,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final resolved = (style ?? MiuixTextStyles.main).copyWith(
      color: color ?? style?.color ?? c.onBackground,
    );
    return Text(
      data,
      style: resolved,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      textScaler: textScaler,
    );
  }
}

class MiuixIcon extends StatelessWidget {
  const MiuixIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
  });

  final IconData icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: color ?? MiuixTheme.colorsOf(context).onSurface,
    );
  }
}
