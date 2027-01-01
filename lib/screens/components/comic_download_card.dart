import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/configs/theme.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';

import '../../basic/methods.dart';
import 'images.dart';

String? downloadFailureText(BuildContext context, DownloadFailure? failure) =>
    switch (failure?.kind) {
      DownloadFailureKind.chapter => context.l10n.tr(
        '章节信息加载失败',
        en: 'Could not load chapters',
      ),
      DownloadFailureKind.image => context.l10n.tr(
        '图片下载失败',
        en: 'Image download failed',
      ),
      DownloadFailureKind.storage => context.l10n.tr(
        '进度保存失败',
        en: 'Could not save progress',
      ),
      null => null,
    };

class ComicDownloadCard extends StatelessWidget {
  final DownloadAlbum comic;
  final VoidCallback? onActions;

  const ComicDownloadCard(this.comic, {super.key, this.onActions});

  @override
  Widget build(BuildContext context) {
    final scheme = MiuixTheme.of(context).colorScheme;
    final statusColor = _statusColor(context);
    final reason = downloadFailureText(context, comic.lastError);
    final status = reason == null
        ? _statusText(context)
        : comic.isFailed
        ? reason
        : '${_statusText(context)} · $reason';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: .6),
            width: .8,
          ),
        ),
      ),
      child: Row(
        children: [
          squircleClip(
            cornerRadius: 8,
            child: JM3x4Cover(comicId: comic.id, width: 60, height: 80),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HoverOnlyTooltip(
                  // Hover still shows the full title; a long press belongs to the
                  // card, which opens the download actions.
                  message: comic.name,
                  child: Text(
                    comic.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MiuixTextStyles.body2.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (comic.authorLabel.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    comic.authorLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MiuixTextStyles.footnote2,
                  ),
                ],
                const SizedBox(height: 5),
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_statusIcon(), size: 14, color: statusColor),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            status,
                            style: MiuixTextStyles.footnote2.copyWith(
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${comic.dledImageCount} / ${comic.imageCount}',
                      style: MiuixTextStyles.footnote2,
                    ),
                  ],
                ),
                if (comic.downloadProgress != null) ...[
                  const SizedBox(height: 6),
                  _buildProgress(context, statusColor),
                ],
              ],
            ),
          ),
          if (onActions != null)
            MiuixIconButton(
              tooltip: context.l10n.tr('下载操作', en: 'Download actions'),
              onClick: onActions,
              icon: MiuixIcons.more_vert,
              iconSize: 20,
              size: 48,
            ),
        ],
      ),
    );
  }

  Widget _buildProgress(BuildContext context, Color color) {
    final progress = comic.downloadProgress;
    if (progress == null) {
      return const SizedBox.shrink();
    }
    return squircleClip(
      cornerRadius: 3,
      child: MiuixLinearProgress(
        value: comic.isDeleting ? null : progress,
        height: 4,
        color: color,
        backgroundColor: color.withValues(alpha: .16),
      ),
    );
  }

  String _statusText(BuildContext context) {
    if (comic.isQueuedOrDownloading) {
      if (comic.dledImageCount > 0) {
        return context.l10n.tr("下载中", en: "Downloading");
      }
      return context.l10n.tr("排队中", en: "Queued");
    }
    if (comic.isDownloaded) {
      return context.l10n.tr("已下载", en: "Downloaded");
    }
    if (comic.isFailed) {
      return context.l10n.tr("下载失败", en: "Failed");
    }
    if (comic.isPaused) {
      return context.l10n.tr('已暂停', en: 'Paused');
    }
    if (comic.isDeleting) {
      return context.l10n.tr("正在删除", en: "Deleting");
    }
    return context.l10n.tr("未知状态", en: "Unknown status");
  }

  Color _statusColor(BuildContext context) {
    final scheme = MiuixTheme.of(context).colorScheme;
    final semantic = AppSemanticColors.of(context);
    if (comic.isQueuedOrDownloading) return semantic.info;
    if (comic.isDownloaded) return semantic.success;
    if (comic.isFailed) return scheme.error;
    if (comic.isPaused) return scheme.onSurfaceVariant;
    if (comic.isDeleting) return semantic.warning;
    return scheme.onSurfaceVariant;
  }

  IconData _statusIcon() {
    if (comic.isPaused) return MiuixIcons.pause_circle_outline;
    if (comic.isFailed) return MiuixIcons.error_outline;
    if (comic.isDeleting) return MiuixIcons.delete_outline;
    if (comic.isDownloaded) return MiuixIcons.check_circle_outline;
    if (comic.isQueuedOrDownloading) {
      return comic.dledImageCount == 0
          ? MiuixIcons.schedule
          : MiuixIcons.downloading_outlined;
    }
    return MiuixIcons.help_outline;
  }
}

/// Hover-only tooltip: unlike MiuixTooltip's default long-press trigger this
/// never competes with the card's own long-press gesture.
class _HoverOnlyTooltip extends StatefulWidget {
  const _HoverOnlyTooltip({required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  State<_HoverOnlyTooltip> createState() => _HoverOnlyTooltipState();
}

class _HoverOnlyTooltipState extends State<_HoverOnlyTooltip> {
  final _anchorKey = GlobalKey();
  OverlayEntry? _entry;

  @override
  void dispose() {
    _remove();
    super.dispose();
  }

  void _remove() {
    final entry = _entry;
    _entry = null;
    if (entry != null) {
      entry.remove();
      entry.dispose();
    }
  }

  void _show() {
    if (_entry != null || !mounted) return;
    final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    final overlay = Overlay.maybeOf(context);
    final overlayBox = overlay?.context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null || overlayBox == null) return;
    final anchor =
        box.localToGlobal(Offset.zero, ancestor: overlayBox) & box.size;
    final miuix = MiuixTheme.of(context);
    final colors = miuix.colors;
    final maxWidth = 320.0;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxLeft = screenWidth - maxWidth - 8;
    final left = maxLeft <= 8 ? 8.0 : anchor.left.clamp(8.0, maxLeft);
    final below = anchor.top < 80;
    final bubble = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: squircleBackground(
        color: miuix.isDark ? colors.surfaceContainerHighest : colors.onBackground,
        cornerRadius: 8,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            widget.message,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: MiuixTextStyles.footnote1.copyWith(
              color: miuix.isDark ? colors.onBackground : colors.background,
            ),
          ),
        ),
      ),
    );
    _entry = OverlayEntry(
      builder: (overlayContext) => Positioned(
        left: left,
        top: below ? anchor.bottom + 6 : anchor.top - 6,
        child: IgnorePointer(
          child: below
              ? bubble
              : FractionalTranslation(
                  translation: const Offset(0, -1),
                  child: bubble,
                ),
        ),
      ),
    );
    overlay.insert(_entry!);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      tooltip: widget.message,
      child: MouseRegion(
        onEnter: (_) => _show(),
        onExit: (_) => _remove(),
        child: Listener(
          onPointerDown: (_) => _remove(),
          child: KeyedSubtree(key: _anchorKey, child: widget.child),
        ),
      ),
    );
  }
}
