import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';

import 'package:jmcomic3/basic/app_links.dart';

import '../../configs/disable_recommend_content.dart';
import '../../configs/is_pro.dart';
import '../../configs/recommend_links.dart';

class RecommendLinksPanel extends StatefulWidget {
  final EdgeInsetsGeometry padding;

  const RecommendLinksPanel({
    super.key,
    this.padding = const EdgeInsets.fromLTRB(16, 0, 16, 16),
  });

  @override
  State<StatefulWidget> createState() => _RecommendLinksPanelState();
}

class _RecommendLinksPanelState extends State<RecommendLinksPanel> {
  @override
  void initState() {
    recommendLinksEvent.subscribe(_setState);
    disableRecommendContentEvent.subscribe(_setState);
    super.initState();
  }

  @override
  void dispose() {
    recommendLinksEvent.unsubscribe(_setState);
    disableRecommendContentEvent.unsubscribe(_setState);
    super.dispose();
  }

  void _setState(_) {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final links = currentRecommendLinks();
    if (links.isEmpty) {
      return const SizedBox.shrink();
    }
    if (hasProAccess && currentDisableRecommendContent()) {
      return const SizedBox.shrink();
    }

    final filteredLinks = links.entries.where((entry) {
      return !entry.key.contains("网络加速");
    }).toList();
    if (filteredLinks.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = MiuixTheme.of(context);
    final scheme = theme.colorScheme;
    final cardSurface = theme.isDark
        ? scheme.surfaceContainerLow
        : scheme.surfaceContainerLowest;

    return Padding(
      padding: widget.padding,
      child: squircleSurface(
        color: cardSurface,
        cornerRadius: 14,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .75)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < filteredLinks.length; index++) ...[
              if (index > 0)
                MiuixDivider(
                  thickness: 1,
                  color: scheme.outlineVariant.withValues(alpha: .45),
                ),
              MiuixBasicComponent(
                minHeight: 40,
                insideMargin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                onClick: () => openUrl(filteredLinks[index].value),
                content: Text(
                  filteredLinks[index].key,
                  style: MiuixTextStyles.body2.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                endActions: Icon(
                  MiuixIcons.open_in_new_rounded,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
