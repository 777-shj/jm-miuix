// Miuix surface, card, list primitives — rewritten from Miuix.
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/widgets.dart';

import '../feedback/miuix_indication.dart';
import '../shape/squircle_border.dart';
import '../theme/miuix_text_styles.dart';
import '../theme/miuix_theme.dart';

class MiuixSurface extends StatelessWidget {
  const MiuixSurface({
    super.key,
    this.color,
    this.contentColor,
    this.cornerRadius = 0,
    this.border,
    this.shadowElevation = 0,
    this.child,
  });

  final Color? color;
  final Color? contentColor;
  final double cornerRadius;
  final BorderSide? border;
  final double shadowElevation;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    Widget content = child ?? const SizedBox.shrink();
    if (contentColor != null) {
      content = DefaultTextStyle(
        style: MiuixTextStyles.main.copyWith(color: contentColor),
        child: IconTheme.merge(
          data: IconThemeData(color: contentColor, size: 24),
          child: content,
        ),
      );
    }
    final surface = squircleBackground(
      color: color ?? c.surface,
      cornerRadius: cornerRadius,
      side: border ?? BorderSide.none,
      child: content,
    );
    if (shadowElevation <= 0) return surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: const Color(0x1A000000),
            blurRadius: shadowElevation * 2.5,
            offset: Offset(0, shadowElevation * 0.5),
          ),
        ],
      ),
      child: surface,
    );
  }
}

class MiuixCard extends StatelessWidget {
  const MiuixCard({
    super.key,
    required this.child,
    this.cornerRadius = 16,
    this.insideMargin = EdgeInsets.zero,
    this.color,
    this.onClick,
    this.onLongPress,
    this.showIndication = false,
    this.sink = false,
  });

  final Widget child;
  final double cornerRadius;
  final EdgeInsetsGeometry insideMargin;
  final Color? color;
  final VoidCallback? onClick;
  final VoidCallback? onLongPress;
  final bool showIndication;
  final bool sink;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    Widget content = Padding(padding: insideMargin, child: child);
    if (onClick != null || onLongPress != null) {
      if (showIndication || sink) {
        content = MiuixPressable(
          borderRadius: cornerRadius,
          sink: sink,
          onTap: onClick,
          onLongPress: onLongPress,
          child: content,
        );
      } else {
        content = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onClick,
          onLongPress: onLongPress,
          child: content,
        );
      }
    }
    return squircleSurface(
      color: color ?? c.surfaceContainer,
      cornerRadius: cornerRadius,
      child: content,
    );
  }
}

class MiuixSmallTitle extends StatelessWidget {
  const MiuixSmallTitle(
    this.text, {
    super.key,
    this.textColor,
    this.insideMargin = const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
  });

  final String text;
  final Color? textColor;
  final EdgeInsetsGeometry insideMargin;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return Padding(
      padding: insideMargin,
      child: Text(
        text,
        style: MiuixTextStyles.subtitle.copyWith(
          color: textColor ?? c.onBackgroundVariant,
        ),
      ),
    );
  }
}

class MiuixDivider extends StatelessWidget {
  const MiuixDivider({
    super.key,
    this.thickness = 0.75,
    this.color,
    this.indent = 0,
    this.endIndent = 0,
  });

  final double thickness;
  final Color? color;
  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return Padding(
      padding: EdgeInsetsDirectional.only(start: indent, end: endIndent),
      child: SizedBox(
        height: thickness,
        child: ColoredBox(color: color ?? c.dividerLine),
      ),
    );
  }
}

class MiuixBadge extends StatelessWidget {
  const MiuixBadge({
    super.key,
    this.count,
    this.dot = false,
    this.color,
    this.textColor,
  });

  final String? count;
  final bool dot;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    if (dot || count == null || count!.isEmpty) {
      return squircleBackground(
        color: color ?? c.error,
        cornerRadius: 3,
        child: const SizedBox(width: 6, height: 6),
      );
    }
    return squircleBackground(
      color: color ?? c.error,
      cornerRadius: 8,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Center(
            child: Text(
              count!,
              textScaler: const TextScaler.linear(1.0).clamp(maxScaleFactor: 1.2),
              style: MiuixTextStyles.footnote2.copyWith(
                color: textColor ?? c.onError,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MiuixBadgedBox extends StatelessWidget {
  const MiuixBadgedBox({
    super.key,
    required this.child,
    required this.badge,
    this.offset = const Offset(6, -6),
  });

  final Widget child;
  final Widget badge;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(right: -offset.dx, top: offset.dy, child: badge),
      ],
    );
  }
}

/// List item primitive: min height 56dp, title 17sp Medium, summary 14sp,
/// start/end actions with the end action hard-capped at 60% of remaining width.
class MiuixBasicComponent extends StatelessWidget {
  const MiuixBasicComponent({
    super.key,
    this.title,
    this.summary,
    this.titleColor,
    this.summaryColor,
    this.startAction,
    this.endActions,
    this.bottomAction,
    this.insideMargin = const EdgeInsets.all(16),
    this.onClick,
    this.onLongPress,
    this.enabled = true,
    this.showIndication = true,
    this.minHeight = 56,
    this.content,
  });

  final String? title;
  final String? summary;
  final Color? titleColor;
  final Color? summaryColor;
  final Widget? startAction;
  final Widget? endActions;
  final Widget? bottomAction;
  final EdgeInsetsGeometry insideMargin;
  final VoidCallback? onClick;
  final VoidCallback? onLongPress;
  final bool enabled;
  final bool showIndication;
  final double minHeight;
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final effectiveTitleColor = enabled
        ? (titleColor ?? c.onBackground)
        : c.disabledOnSecondaryVariant;
    final effectiveSummaryColor = enabled
        ? (summaryColor ?? c.onSurfaceVariantSummary)
        : c.disabledOnSecondaryVariant;

    Widget center;
    if (content != null) {
      center = content!;
    } else {
      center = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Text(
              title!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: MiuixTextStyles.headline1.copyWith(
                fontWeight: FontWeight.w500,
                color: effectiveTitleColor,
              ),
            ),
          if (summary != null) ...[
            if (title != null) const SizedBox(height: 2),
            Text(
              summary!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: MiuixTextStyles.body2.copyWith(
                color: effectiveSummaryColor,
              ),
            ),
          ],
        ],
      );
    }

    Widget body = LayoutBuilder(
      builder: (context, constraints) {
        final endCap = (constraints.maxWidth - 8) * 0.6;
        return Row(
          children: [
            if (startAction != null) ...[
              startAction!,
              const SizedBox(width: 8),
            ],
            Expanded(child: center),
            if (endActions != null) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: endCap),
                child: endActions!,
              ),
            ],
          ],
        );
      },
    );

    if (bottomAction != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [body, const SizedBox(height: 8), bottomAction!],
      );
    }

    Widget row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Padding(
        padding: insideMargin,
        child: Align(alignment: Alignment.centerLeft, child: body),
      ),
    );

    if (onClick != null || onLongPress != null) {
      if (showIndication) {
        row = MiuixPressable(
          enabled: enabled,
          borderRadius: 0,
          onTap: onClick,
          onLongPress: onLongPress,
          child: row,
        );
      } else {
        row = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onClick : null,
          onLongPress: enabled ? onLongPress : null,
          child: row,
        );
      }
    }
    return DefaultTextStyle.merge(
      style: TextStyle(color: effectiveTitleColor),
      child: row,
    );
  }
}
