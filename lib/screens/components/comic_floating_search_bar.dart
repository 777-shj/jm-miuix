import 'package:event/event.dart';
import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/basic/methods.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';

import 'package:jmcomic3/screens/components/dialogs.dart';
import 'package:jmcomic3/screens/components/feedback.dart';

import 'floating_search_bar.dart';
import 'search_history_shared.dart';

final _event = Event();
final List<Block> _blockStore = [];
final List<SearchHistory> _histories = [];

set blockStore(List<Block> values) {
  _blockStore.clear();
  _blockStore.addAll(values);
  _event.broadcast();
}

set searchHistories(List<SearchHistory> values) {
  _histories.clear();
  _histories.addAll(normalizeSearchHistoriesForPanel(values));
  _event.broadcast();
}

class ComicFloatingSearchBarScreen extends StatefulWidget {
  final FloatingSearchBarController controller;
  final Widget child;
  final ValueChanged<String>? onQuery;

  const ComicFloatingSearchBarScreen({
    Key? key,
    required this.controller,
    required this.child,
    this.onQuery,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => _ComicFloatingSearchBarScreenState();
}

class _ComicFloatingSearchBarScreenState
    extends State<ComicFloatingSearchBarScreen> {
  final _panelController = ScrollController();

  @override
  void initState() {
    _event.subscribe(_setState);
    super.initState();
  }

  @override
  void dispose() {
    _event.unsubscribe(_setState);
    _panelController.dispose();
    super.dispose();
  }

  void _setState(_) {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return FloatingSearchBarScreen(
      controller: widget.controller,
      child: widget.child,
      onSubmitted: _onSubmitted,
      panel: _buildPanel(),
    );
  }

  void _onSubmitted(String value) {
    final query = normalizeSearchPanelQuery(value);
    widget.controller.hide();
    if (query != null && widget.onQuery != null) {
      widget.onQuery!(query);
    }
  }

  Widget _buildPanel() {
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final compact = MediaQuery.sizeOf(context).width < 840;
    return ListView(
      controller: _panelController,
      // The search scaffold already resizes above the keyboard on phones.
      padding: compact
          ? const EdgeInsets.all(10)
          : EdgeInsets.fromLTRB(16, 12, 16, 16 + viewInsets.bottom),
      children: [..._buildHistory(), ..._buildTags()],
    );
  }

  List<Widget> _buildHistory() {
    if (_histories.isEmpty) {
      return [];
    }
    final l10n = context.l10n;
    final yes = l10n.yes;
    final no = l10n.no;
    final List<Widget> widgets = [];
    widgets.add(
      _buildTitle(
        l10n.tr("历史记录", en: "History"),
        clear: () async {
          final confirmed = await confirmDialog(
            context,
            l10n.tr("清除所有历史记录？", en: "Clear all history?"),
            '',
            confirmText: yes,
            cancelText: no,
          );
          if (confirmed) {
            try {
              await methods.clearAllSearchLog();
              _histories.clear();
              _event.broadcast();
            } catch (error) {
              if (mounted) {
                defaultToast(context, l10n.tr('清除失败', en: 'Clear failed'));
              }
            }
          }
        },
      ),
    );
    widgets.add(
      Wrap(
        children: _histories.map((e) {
          return _buildSuggestionChip(
            icon: MiuixIcons.history_rounded,
            label: e.searchQuery,
            onTap: () {
              _onSubmitted(e.searchQuery);
            },
            onLongPress: () async {
              final confirmed = await confirmDialog(
                context,
                l10n.tr(
                  "清除历史记录“${e.searchQuery}”？",
                  en: "Clear history \"${e.searchQuery}\"?",
                ),
                '',
                confirmText: yes,
                cancelText: no,
              );
              if (confirmed) {
                try {
                  await methods.clearASearchLog(e.searchQuery);
                  _histories.removeWhere(
                    (entry) => entry.searchQuery == e.searchQuery,
                  );
                  _event.broadcast();
                } catch (error) {
                  if (mounted) {
                    defaultToast(context, l10n.tr('删除失败', en: 'Delete failed'));
                  }
                }
              }
            },
          );
        }).toList(),
      ),
    );
    return widgets;
  }

  List<Widget> _buildTags() {
    final l10n = context.l10n;
    final List<Widget> widgets = [];
    widgets.add(_buildTitle(l10n.tr("板块", en: "Blocks")));
    for (final block in _blockStore) {
      widgets.add(_buildSubTitle(block.title));
      widgets.add(
        Wrap(
          children: block.content.map((e) {
            return _buildSuggestionChip(
              icon: MiuixIcons.local_offer_outlined,
              label: e,
              onTap: () {
                _onSubmitted(e);
              },
            );
          }).toList(),
        ),
      );
    }
    return widgets;
  }

  Widget _buildSuggestionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
  }) {
    final scheme = MiuixTheme.of(context).colorScheme;
    if (MediaQuery.sizeOf(context).width < 840) {
      // Compact text-only tags on phones so long labels wrap cleanly without
      // wasting horizontal space on leading icons.
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        child: MiuixPressable(
          borderRadius: 8,
          onTap: onTap,
          onLongPress: onLongPress,
          child: squircleBackground(
            color: scheme.surfaceContainerLow,
            cornerRadius: 8,
            side: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: .8),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Text(
                label,
                style: MiuixTextStyles.footnote2.copyWith(
                  color: scheme.onSurface,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8, bottom: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 38, maxWidth: 280),
        child: MiuixPressable(
          borderRadius: 10,
          onTap: onTap,
          onLongPress: onLongPress,
          child: squircleBackground(
            color: scheme.surfaceContainerLow,
            cornerRadius: 10,
            side: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: .8),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: scheme.primary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MiuixTextStyles.footnote2.copyWith(
                        color: scheme.onSurface,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(String title, {void Function()? clear}) {
    final scheme = MiuixTheme.of(context).colorScheme;
    if (clear != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 6),
        child: Row(
          children: [
            Text(
              title,
              style: MiuixTextStyles.body2.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            MiuixIconButton(
              tooltip: context.l10n.tr('清除历史记录', en: 'Clear history'),
              onClick: clear,
              icon: MiuixIcons.delete_outline_rounded,
              iconSize: 18,
              color: scheme.onSurfaceVariant,
              size: 36,
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(
        title,
        style: MiuixTextStyles.body2.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildSubTitle(String title) {
    final scheme = MiuixTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Text(
        title,
        style: MiuixTextStyles.footnote1.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
