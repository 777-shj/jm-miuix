// Miuix buttons & chips — rewritten from Miuix.
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/widgets.dart';

import '../feedback/miuix_indication.dart';
import '../shape/squircle_border.dart';
import '../theme/miuix_text_styles.dart';
import '../theme/miuix_theme.dart';
import 'miuix_tooltip.dart';

class MiuixButton extends StatelessWidget {
  const MiuixButton({
    super.key,
    this.onClick,
    this.child,
    this.label,
    this.primary = false,
    this.enabled = true,
    this.minWidth = 58,
    this.minHeight = 40,
    this.cornerRadius = 16,
    this.insideMargin = const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    this.backgroundColor,
    this.foregroundColor,
    this.textStyle,
    this.expanded = false,
  }) : assert(child != null || label != null);

  final VoidCallback? onClick;
  final Widget? child;
  final String? label;
  final bool primary;
  final bool enabled;
  final double minWidth;
  final double minHeight;
  final double cornerRadius;
  final EdgeInsetsGeometry insideMargin;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final TextStyle? textStyle;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final bg = enabled
        ? (backgroundColor ?? (primary ? c.primary : c.secondaryVariant))
        : (primary ? c.disabledPrimaryButton : c.disabledSecondaryVariant);
    final fg = enabled
        ? (foregroundColor ?? (primary ? c.onPrimary : c.onSecondaryVariant))
        : (primary ? c.disabledOnPrimaryButton : c.disabledOnSecondaryVariant);
    final Widget labelChild =
        child ??
        Text(
          label!,
          style: (textStyle ?? MiuixTextStyles.button).copyWith(color: fg),
        );
    Widget content = labelChild;
    content = DefaultTextStyle.merge(
      style: TextStyle(color: fg),
      child: IconTheme.merge(
        data: IconThemeData(color: fg, size: 20),
        child: content,
      ),
    );
    content = ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth, minHeight: minHeight),
      child: Padding(
        padding: insideMargin,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final buttonChild = constraints.hasBoundedWidth
                ? Flexible(child: labelChild)
                : labelChild;
            return Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [buttonChild],
            );
          },
        ),
      ),
    );
    final surface = MiuixPressable(
      enabled: enabled && onClick != null,
      borderRadius: cornerRadius,
      onTap: onClick,
      child: squircleSurface(color: bg, cornerRadius: cornerRadius, child: content),
    );
    return expanded
        ? SizedBox(width: double.infinity, child: surface)
        : surface;
  }
}

class MiuixTextButton extends StatelessWidget {
  const MiuixTextButton({
    super.key,
    this.onClick,
    this.child,
    this.label,
    this.primary = false,
    this.enabled = true,
    this.cornerRadius = 16,
    this.insideMargin = const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    this.foregroundColor,
    this.textStyle,
  }) : assert(child != null || label != null);

  final VoidCallback? onClick;
  final Widget? child;
  final String? label;
  final bool primary;
  final bool enabled;
  final double cornerRadius;
  final EdgeInsetsGeometry insideMargin;
  final Color? foregroundColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final fg = enabled
        ? (foregroundColor ?? (primary ? c.primary : c.onSecondaryVariant))
        : c.disabledOnSecondaryVariant;
    final content =
        child ??
        Text(
          label!,
          style: (textStyle ?? MiuixTextStyles.button).copyWith(color: fg),
        );
    return MiuixPressable(
      enabled: enabled && onClick != null,
      borderRadius: cornerRadius,
      onTap: onClick,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 58, minHeight: 40),
        child: Padding(
          padding: insideMargin,
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: DefaultTextStyle.merge(
              style: TextStyle(color: fg),
              child: IconTheme.merge(
                data: IconThemeData(color: fg, size: 20),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MiuixIconButton extends StatelessWidget {
  const MiuixIconButton({
    super.key,
    this.onClick,
    this.icon,
    this.child,
    this.iconSize = 24,
    this.color,
    this.backgroundColor,
    this.enabled = true,
    this.size = 40,
    this.semanticLabel,
    this.tooltip,
    this.disabledColor,
  }) : assert(icon != null || child != null);

  final VoidCallback? onClick;
  final IconData? icon;
  final Widget? child;
  final double iconSize;
  final Color? color;
  final Color? backgroundColor;
  final bool enabled;
  final double size;
  final String? semanticLabel;
  final String? tooltip;
  final Color? disabledColor;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final fg = enabled
        ? (color ?? c.onSurface)
        : (disabledColor ?? c.disabledOnSurface);
    Widget content = child ?? Icon(icon, size: iconSize, color: fg);
    if (backgroundColor != null) {
      content = squircleSurface(
        color: backgroundColor!,
        cornerRadius: size / 2,
        child: content,
      );
    }
    final button = MiuixPressable(
      enabled: enabled && onClick != null,
      borderRadius: size / 2,
      onTap: onClick,
      semanticLabel: semanticLabel ?? tooltip,
      semanticTooltip: tooltip,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(child: content),
      ),
    );
    return tooltip == null
        ? button
        : MiuixTooltip(
            message: tooltip!,
            excludeFromSemantics: true,
            child: button,
          );
  }
}

class MiuixFab extends StatelessWidget {
  const MiuixFab({
    super.key,
    required this.onClick,
    this.icon,
    this.child,
    this.backgroundColor,
    this.foregroundColor,
  });

  final VoidCallback? onClick;
  final IconData? icon;
  final Widget? child;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final fg = foregroundColor ?? c.onPrimary;
    return MiuixPressable(
      borderRadius: 30,
      sink: true,
      onTap: onClick,
      child: squircleSurface(
        color: backgroundColor ?? c.primary,
        cornerRadius: 30,
        child: SizedBox(
          width: 60,
          height: 60,
          child: Center(
            child: child ?? Icon(icon, size: 26, color: fg),
          ),
        ),
      ),
    );
  }
}

class MiuixFloatingToolbar extends StatelessWidget {
  const MiuixFloatingToolbar({
    super.key,
    required this.child,
    this.color,
    this.cornerRadius = 50,
    this.outsidePadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  });

  final Widget child;
  final Color? color;
  final double cornerRadius;
  final EdgeInsetsGeometry outsidePadding;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return Padding(
      padding: outsidePadding,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: squircleSurface(
          color: color ?? c.surfaceContainer,
          cornerRadius: cornerRadius,
          child: child,
        ),
      ),
    );
  }
}

class MiuixChip extends StatelessWidget {
  const MiuixChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onClick,
    this.enabled = true,
    this.leading,
    this.cornerRadius = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
  });

  final String label;
  final bool selected;
  final VoidCallback? onClick;
  final bool enabled;
  final Widget? leading;
  final double cornerRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final bg = selected ? c.primaryContainer : c.surfaceContainer;
    final fg = selected
        ? c.onPrimaryContainer
        : (enabled ? c.onSurfaceContainer : c.disabledOnSurface);
    return MiuixPressable(
      enabled: enabled && onClick != null,
      borderRadius: cornerRadius,
      onTap: onClick,
      child: squircleBackground(
        color: bg,
        cornerRadius: cornerRadius,
        side: BorderSide(color: c.dividerLine, width: 0.75),
        child: Padding(
          padding: padding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 6)],
              Text(
                label,
                style: MiuixTextStyles.body2.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
