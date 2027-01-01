// Miuix overlay primitives — rewritten from Miuix.
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0
//
// Dialogs, bottom sheets and list popups are implemented with showGeneralDialog
// so they render on the root navigator and do not depend on Material widgets.

import 'package:flutter/widgets.dart';

import '../feedback/miuix_indication.dart';
import '../shape/squircle_border.dart';
import '../theme/miuix_motion.dart';
import '../theme/miuix_text_styles.dart';
import '../theme/miuix_theme.dart';
import 'miuix_liquid_glass.dart';

const double kMiuixLargeScreenWidth = 840;
const double kMiuixLargeScreenHeight = 480;

bool isMiuixLargeScreen(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.width >= kMiuixLargeScreenWidth &&
      size.height >= kMiuixLargeScreenHeight;
}

Future<T?> showMiuixDialog<T>({
  required BuildContext context,
  String? title,
  String? summary,
  Widget? content,
  List<Widget> actions = const [],
  List<Widget> Function(BuildContext dialogContext)? actionsBuilder,
  bool barrierDismissible = true,
  double maxWidth = 420,
}) {
  final c = MiuixTheme.colorsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'MiuixDialog',
    barrierColor: c.windowDimming,
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (context, animation, secondaryAnimation) {
      final large = isMiuixLargeScreen(context);
      final effectiveActions = actionsBuilder?.call(context) ?? actions;
      final panel = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: MiuixLiquidGlass(
          cornerRadius: large ? 32 : 28,
          blurSigma: 24,
          refraction: 12,
          edgeWidth: 26,
          shadowBlur: 32,
          shadowOffset: const Offset(0, 12),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: MiuixTextStyles.title4.copyWith(
                        fontWeight: FontWeight.w500,
                        color: c.onBackground,
                      ),
                    ),
                  ),
                if (summary != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      summary,
                      textAlign: TextAlign.center,
                      style: MiuixTextStyles.body1.copyWith(
                        color: c.onSurfaceSecondary,
                      ),
                    ),
                  ),
                ?content,
                if (effectiveActions.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (var i = 0; i < effectiveActions.length; i++) ...[
                        if (i > 0) const SizedBox(width: 12),
                        Expanded(child: effectiveActions[i]),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
      final media = MediaQuery.of(context);
      return Padding(
        padding: EdgeInsets.fromLTRB(
          12,
          media.padding.top + 12,
          12,
          media.padding.bottom + media.viewInsets.bottom + 12,
        ),
        child: Align(
          alignment: large ? Alignment.center : Alignment.bottomCenter,
          child: SizedBox(
            width: double.infinity,
            child: SingleChildScrollView(
              child: Center(
                child: MateriallessInherited(child: panel),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final large = isMiuixLargeScreen(context);
      return FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: large ? Offset(0, 0.04) : Offset(0, 0.08),
            end: Offset.zero,
          ).animate(curve),
          child: child,
        ),
      );
    },
  );
}

/// Keeps overlay children under a default text style without Material.
class MateriallessInherited extends StatelessWidget {
  const MateriallessInherited({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return DefaultTextStyle(
      style: MiuixTextStyles.main.copyWith(color: c.onBackground),
      child: IconTheme.merge(
        data: IconThemeData(color: c.onBackground, size: 24),
        child: child,
      ),
    );
  }
}

Future<T?> showMiuixBottomSheet<T>({
  required BuildContext context,
  String? title,
  Widget? startAction,
  Widget? endAction,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool isScrollControlled = true,
  double maxWidth = 640,
  Color? backgroundColor,
  double maxHeightFactor = 0.92,
  bool showHandle = true,
}) {
  final c = MiuixTheme.colorsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'MiuixBottomSheet',
    barrierColor: c.windowDimming,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
          ),
          child: MiuixLiquidGlass(
            cornerRadius: 28,
            blurSigma: 24,
            refraction: 12,
            edgeWidth: 26,
            tintColor: backgroundColor,
            shadowBlur: 30,
            shadowOffset: const Offset(0, 12),
            child: MateriallessInherited(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showHandle)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).maybePop(),
                      child: SizedBox(
                        height: 24,
                        width: double.infinity,
                        child: Center(
                          child: squircleBackground(
                            color: c.onSurfaceVariantSummary.withValues(alpha: 0.2),
                            cornerRadius: 2,
                            child: const SizedBox(width: 45, height: 4),
                          ),
                        ),
                      ),
                    ),
                  if (title != null || startAction != null || endAction != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
                      child: Row(
                        children: [
                          ?startAction,
                          Expanded(
                            child: Text(
                              title ?? '',
                              textAlign: TextAlign.center,
                              style: MiuixTextStyles.title4.copyWith(
                                fontWeight: FontWeight.w500,
                                color: c.onSurface,
                              ),
                            ),
                          ),
                          ?endAction,
                        ],
                      ),
                    ),
                  Flexible(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom + 12,
                      ),
                      child: builder(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(curve),
        child: child,
      );
    },
  );
}

class MiuixPopupItem<T> {
  const MiuixPopupItem({
    required this.label,
    required this.value,
    this.summary,
    this.icon,
    this.selected = false,
    this.enabled = true,
  });

  final String label;
  final T value;
  final String? summary;
  final Widget? icon;
  final bool selected;
  final bool enabled;
}

Future<T?> showMiuixListPopup<T>({
  required BuildContext context,
  required List<MiuixPopupItem<T>> items,
  double minWidth = 200,
  double maxWidth = 288,
  bool barrierDismissible = true,
}) {
  final c = MiuixTheme.colorsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'MiuixListPopup',
    barrierColor: c.windowDimming,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, animation, secondaryAnimation) {
      return Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth),
          child: MiuixLiquidGlass(
            cornerRadius: 16,
            blurSigma: 20,
            refraction: 8,
            edgeWidth: 18,
            shadowBlur: 20,
            shadowOffset: const Offset(0, 8),
            child: MateriallessInherited(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < items.length; i++)
                      _PopupRow<T>(
                        item: items[i],
                        isFirst: i == 0,
                        isLast: i == items.length - 1,
                        onTap: items[i].enabled
                            ? () => Navigator.of(context).pop(items[i].value)
                            : null,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curve,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.9, end: 1.0).animate(curve),
          child: child,
        ),
      );
    },
  );
}

class _PopupRow<T> extends StatelessWidget {
  const _PopupRow({
    required this.item,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
  });

  final MiuixPopupItem<T> item;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final fg = item.enabled
        ? (item.selected ? c.primary : c.onSurfaceContainer)
        : c.disabledOnSecondaryVariant;
    return MiuixPressable(
      enabled: item.enabled,
      borderRadius: 0,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, maxWidth: 288),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 20,
            vertical: isFirst || isLast ? 14 : 10,
          ),
          child: Row(
            children: [
              if (item.icon != null) ...[
                IconTheme.merge(
                  data: IconThemeData(color: fg, size: 22),
                  child: item.icon!,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: MiuixTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w500,
                        color: fg,
                      ),
                    ),
                    if (item.summary != null)
                      Text(
                        item.summary!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: MiuixTextStyles.body2.copyWith(
                          color: item.selected ? c.primary : c.onSurfaceVariantSummary,
                        ),
                      ),
                  ],
                ),
              ),
              if (item.selected) ...[
                const SizedBox(width: 8),
                Icon(
                  const IconData(0xe5ca, fontFamily: 'MaterialIcons'),
                  size: 16,
                  color: c.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Keep motion import referenced for the overlay duration constants.
const Duration kMiuixDialogExitDuration = Duration(milliseconds: 200);
const double kMiuixListPopupMinHeight = 50;
double miuixDialogEnterResponse() => MiuixMotion.dialogSheetEnter.$2;
