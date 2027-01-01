// Miuix scaffold & navigation 鈥?rewritten from Miuix.
// Copyright 2025/2026, compose-miuix-ui contributors
// SPDX-License-Identifier: Apache-2.0

import 'package:flutter/widgets.dart';

import '../feedback/miuix_indication.dart';
import '../shape/squircle_border.dart';
import '../theme/miuix_text_styles.dart';
import '../theme/miuix_theme.dart';
import 'miuix_button.dart';
import 'miuix_liquid_glass.dart';
import 'miuix_surface.dart';

class MiuixScaffold extends StatelessWidget {
  const MiuixScaffold({
    super.key,
    this.topBar,
    this.bottomBar,
    this.floatingActionButton,
    this.floatingActionButtonPosition = MiuixFabPosition.end,
    this.floatingToolbar,
    this.body,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    this.extendBody = false,
    this.extendBodyBehindAppBar = false,
  });

  final Widget? topBar;
  final Widget? bottomBar;
  final Widget? floatingActionButton;
  final MiuixFabPosition floatingActionButtonPosition;
  final Widget? floatingToolbar;
  final Widget? body;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;
  final bool extendBody;
  final bool extendBodyBehindAppBar;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final media = MediaQuery.of(context);
    final bottomInset = resizeToAvoidBottomInset ? media.viewInsets.bottom : 0.0;
    Widget content = body ?? const SizedBox.shrink();
    if (bottomInset > 0) {
      content = Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: content,
      );
    }

    Widget result;
    if (extendBodyBehindAppBar && topBar != null) {
      result = Stack(
        children: [
          Positioned.fill(child: content),
          Positioned(top: 0, left: 0, right: 0, child: topBar!),
          if (bottomBar != null)
            Positioned(bottom: 0, left: 0, right: 0, child: bottomBar!),
        ],
      );
    } else {
      result = Column(
        children: [
          ?topBar,
          Expanded(child: content),
          ?bottomBar,
        ],
      );
    }

    if (extendBody && bottomBar != null && !extendBodyBehindAppBar) {
      result = Stack(
        children: [
          Positioned.fill(child: content),
          Positioned(top: 0, left: 0, right: 0, child: topBar ?? const SizedBox()),
          Positioned(bottom: 0, left: 0, right: 0, child: bottomBar!),
        ],
      );
    }

    return DefaultTextStyle(
      style: MiuixTextStyles.main.copyWith(color: c.onBackground),
      child: IconTheme.merge(
        data: IconThemeData(color: c.onSurface, size: 24),
        child: ColoredBox(
          color: backgroundColor ?? c.surface,
          child: Stack(
            children: [
              Positioned.fill(child: result),
              if (floatingToolbar != null)
                Positioned(bottom: bottomBar != null ? 8 : 12, left: 0, right: 0, child: Center(child: floatingToolbar!)),
              if (floatingActionButton != null)
                Positioned(
                  right: floatingActionButtonPosition == MiuixFabPosition.end ? 16 : null,
                  left: floatingActionButtonPosition == MiuixFabPosition.start ? 16 : null,
                  bottom: bottomBar != null ? 84 : 16,
                  child: floatingActionButton!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum MiuixFabPosition { start, end }

/// Fixed 50dp small top app bar (no collapsing large title).
class MiuixSmallTopAppBar extends StatelessWidget {
  const MiuixSmallTopAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.navigationIcon,
    this.actions = const [],
    this.backgroundColor,
    this.titleColor,
    this.height = 50,
    this.centerTitle = false,
    this.bottomContent,
    this.automaticallyImplyLeading = true,
  });

  final String? title;
  final Widget? titleWidget;
  final Widget? navigationIcon;
  final List<Widget> actions;
  final Color? backgroundColor;
  final Color? titleColor;
  final double height;
  final bool centerTitle;
  final Widget? bottomContent;
  final bool automaticallyImplyLeading;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final canPop = Navigator.maybeOf(context)?.canPop() ?? false;
    Widget? leading = navigationIcon;
    if (leading == null && automaticallyImplyLeading && canPop) {
      leading = MiuixIconButton(
        icon: const IconData(0xe5c4, fontFamily: 'MaterialIcons'),
        color: titleColor ?? c.onSurface,
        tooltip: Localizations.localeOf(context).languageCode == 'zh'
            ? '返回'
            : 'Back',
        onClick: () => Navigator.maybeOf(context)?.maybePop(),
      );
    }
    return ColoredBox(
      color: backgroundColor ?? c.surface,
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: height,
              child: Row(
                children: [
                  if (leading != null)
                    Padding(padding: const EdgeInsets.only(left: 4), child: leading)
                  else
                    const SizedBox(width: 16),
                  Expanded(
                    child: titleWidget ??
                        Padding(
                          padding: EdgeInsets.only(
                            left: leading != null ? 4 : 0,
                            right: 8,
                          ),
                          child: Text(
                            title ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: centerTitle ? TextAlign.center : TextAlign.start,
                            style: MiuixTextStyles.title3.copyWith(
                              fontWeight: FontWeight.w500,
                              color: titleColor ?? c.onSurface,
                            ),
                          ),
                        ),
                  ),
                  ...actions,
                  const SizedBox(width: 4),
                ],
              ),
            ),
            ?bottomContent,
          ],
        ),
      ),
    );
  }
}

/// Expandable top app bar. The large title is shown under a compact action row.
class MiuixTopAppBar extends StatelessWidget {
  const MiuixTopAppBar({
    super.key,
    this.title,
    this.largeTitle,
    this.subtitle,
    this.navigationIcon,
    this.actions = const [],
    this.backgroundColor,
    this.titleColor,
    this.expandable = true,
    this.bottomContent,
    this.automaticallyImplyLeading = true,
  });

  final String? title;
  final String? largeTitle;
  final String? subtitle;
  final Widget? navigationIcon;
  final List<Widget> actions;
  final Color? backgroundColor;
  final Color? titleColor;
  final bool expandable;
  final Widget? bottomContent;
  final bool automaticallyImplyLeading;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final canPop = Navigator.maybeOf(context)?.canPop() ?? false;
    Widget? leading = navigationIcon;
    if (leading == null && automaticallyImplyLeading && canPop) {
      leading = MiuixIconButton(
        icon: const IconData(0xe5c4, fontFamily: 'MaterialIcons'),
        color: titleColor ?? c.onSurface,
        tooltip: Localizations.localeOf(context).languageCode == 'zh'
            ? '返回'
            : 'Back',
        onClick: () => Navigator.maybeOf(context)?.maybePop(),
      );
    }
    return ColoredBox(
      color: backgroundColor ?? c.surface,
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 52,
              child: Row(
                children: [
                  if (leading != null)
                    Padding(padding: const EdgeInsets.only(left: 4), child: leading)
                  else
                    const SizedBox(width: 26),
                  Expanded(
                    child: !expandable
                        ? Text(
                            title ?? largeTitle ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: MiuixTextStyles.title3.copyWith(
                              fontWeight: FontWeight.w500,
                              color: titleColor ?? c.onSurface,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  ...actions,
                  const SizedBox(width: 4),
                ],
              ),
            ),
            if (expandable)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    26,
                    0,
                    26,
                    subtitle != null && subtitle!.isNotEmpty ? 8 : 4,
                  ),
                  child: Text(
                    largeTitle ?? title ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MiuixTextStyles.title2.copyWith(
                      color: titleColor ?? c.onSurface,
                    ),
                  ),
                ),
              ),
            if (subtitle != null && subtitle!.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 0, 26, 8),
                  child: Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MiuixTextStyles.body2.copyWith(
                      color: c.onSurfaceVariantSummary,
                    ),
                  ),
                ),
              ),
            ?bottomContent,
          ],
        ),
      ),
    );
  }
}

class MiuixNavigationBarItemData {
  const MiuixNavigationBarItemData({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.badge,
  });

  final Widget icon;
  final Widget? activeIcon;
  final String label;
  final Widget? badge;
}

class MiuixNavigationBar extends StatelessWidget {
  const MiuixNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.backgroundColor,
    this.showDivider = true,
  });

  final List<MiuixNavigationBarItemData> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Color? backgroundColor;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: backgroundColor ?? c.surface,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDivider) MiuixDivider(),
            SizedBox(
              height: 56,
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _NavItem(
                        item: items[i],
                        selected: i == selectedIndex,
                        onTap: () => onSelected(i),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.item, required this.selected, required this.onTap});
  final MiuixNavigationBarItemData item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final color = c.onSurfaceContainer.withValues(alpha: selected ? 1.0 : 0.4);
    Widget icon = selected ? (item.activeIcon ?? item.icon) : item.icon;
    icon = IconTheme.merge(data: IconThemeData(color: color, size: 26), child: icon);
    if (item.badge != null) {
      icon = Stack(
        clipBehavior: Clip.none,
        children: [
          icon,
          Positioned(right: -8, top: -4, child: item.badge!),
        ],
      );
    }
    return MiuixPressable(
      borderRadius: 0,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 8),
          icon,
          const SizedBox(height: 2),
          Text(
            item.label,
            style: MiuixTextStyles.footnote2.copyWith(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Floating capsule navigation bar (icons only).
class MiuixFloatingNavigationBar extends StatelessWidget {
  const MiuixFloatingNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.horizontalOutSidePadding = 36,
    this.backgroundColor,
  });

  final List<MiuixNavigationBarItemData> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final double horizontalOutSidePadding;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalOutSidePadding,
        0,
        horizontalOutSidePadding,
        12 + bottomInset,
      ),
      child: MiuixLiquidGlass(
        cornerRadius: 50,
        blurSigma: 22,
        refraction: 10,
        edgeWidth: 20,
        tintColor: backgroundColor,
        shadowBlur: 16,
        shadowOffset: const Offset(0, 4),
        shadowOpacity: 0.18,
        child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (var i = 0; i < items.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: _FloatingNavItem(
                        item: items[i],
                        selected: i == selectedIndex,
                        onTap: () => onSelected(i),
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

class _FloatingNavItem extends StatelessWidget {
  const _FloatingNavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });
  final MiuixNavigationBarItemData item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final color = c.onSurfaceContainer.withValues(alpha: selected ? 1.0 : 0.4);
    Widget icon = selected ? (item.activeIcon ?? item.icon) : item.icon;
    icon = IconTheme.merge(data: IconThemeData(color: color, size: 28), child: icon);
    if (item.badge != null) {
      icon = Stack(
        clipBehavior: Clip.none,
        children: [
          icon,
          Positioned(right: -6, top: -4, child: item.badge!),
        ],
      );
    }
    return MiuixPressable(
      borderRadius: 26,
      onTap: onTap,
      semanticLabel: item.label,
      child: Padding(padding: const EdgeInsets.all(10), child: icon),
    );
  }
}

class MiuixNavigationRailItemData {
  const MiuixNavigationRailItemData({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.badge,
  });

  final Widget icon;
  final Widget? activeIcon;
  final String label;
  final Widget? badge;
}

class MiuixNavigationRail extends StatelessWidget {
  const MiuixNavigationRail({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.header,
    this.backgroundColor,
    this.showDivider = true,
  });

  final List<MiuixNavigationRailItemData> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? header;
  final Color? backgroundColor;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return ColoredBox(
      color: backgroundColor ?? c.surface,
      child: SafeArea(
        right: false,
        child: Container(
          width: 80,
          decoration: showDivider
              ? BoxDecoration(
                  border: Border(right: BorderSide(color: c.dividerLine, width: 0.75)),
                )
              : null,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                if (header != null) ...[header!, const SizedBox(height: 24)],
                for (var i = 0; i < items.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: _RailItem(
                      item: items[i],
                      selected: i == selectedIndex,
                      onTap: () => onSelected(i),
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

class _RailItem extends StatelessWidget {
  const _RailItem({required this.item, required this.selected, required this.onTap});
  final MiuixNavigationRailItemData item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    final color = c.onSurfaceContainer.withValues(alpha: selected ? 1.0 : 0.4);
    Widget icon = selected ? (item.activeIcon ?? item.icon) : item.icon;
    icon = IconTheme.merge(data: IconThemeData(color: color, size: 28), child: icon);
    if (item.badge != null) {
      icon = Stack(
        clipBehavior: Clip.none,
        children: [
          icon,
          Positioned(right: -8, top: -4, child: item.badge!),
        ],
      );
    }
    return MiuixPressable(
      borderRadius: 16,
      onTap: onTap,
      semanticLabel: item.label,
      child: SizedBox(
        width: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(height: 4),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: MiuixTextStyles.footnote2.copyWith(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MiuixTabRow extends StatelessWidget {
  const MiuixTabRow({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.minWidth = 76,
    this.maxWidth = 98,
    this.height = 42,
    this.cornerRadius = 12,
    this.itemSpacing = 9,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final double minWidth;
  final double maxWidth;
  final double height;
  final double cornerRadius;
  final double itemSpacing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return SizedBox(
      height: height + 12,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: labels.length,
        separatorBuilder: (_, _) => SizedBox(width: itemSpacing),
        itemBuilder: (context, index) {
          final selected = index == selectedIndex;
          return ConstrainedBox(
            constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth, minHeight: height, maxHeight: height),
            child: MiuixPressable(
              borderRadius: cornerRadius,
              onTap: () => onSelected(index),
              child: squircleBackground(
                color: selected ? c.surfaceContainer : c.surface,
                cornerRadius: cornerRadius,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      labels[index],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MiuixTextStyles.body2.copyWith(
                        color: selected ? c.onBackground : c.onSurfaceVariantSummary,
                        fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
