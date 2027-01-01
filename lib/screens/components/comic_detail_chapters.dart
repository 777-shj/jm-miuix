import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/basic/entities.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';

import 'chapter_flow.dart';

class ComicDetailChapters extends StatelessWidget {
  final AlbumResponse album;
  final Future<ViewLog?> viewFuture;
  final void Function(int chapterId, int page) onRead;

  const ComicDetailChapters({
    required this.album,
    required this.viewFuture,
    required this.onRead,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (album.series.isEmpty) {
      return _chapterPanel(context, _singleChapter(context));
    }
    return FutureBuilder<ViewLog?>(
      future: viewFuture,
      builder: (context, snapshot) {
        final log = snapshot.data;
        return ComicChapterButtons(
          chapters: album.series,
          lastChapterId: log?.id == album.id ? log?.lastViewChapterId : null,
          onRead: onRead,
        );
      },
    );
  }

  Widget _singleChapter(BuildContext context) {
    final scheme = MiuixTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        children: [
          Text(
            context.l10n.tr('单章节作品', en: 'Single chapter'),
            style: MiuixTextStyles.body2.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            context.l10n.tr(
              '点击下方开始阅读，或直接打开本章。',
              en: 'Start reading below, or open this chapter.',
            ),
            style: MiuixTextStyles.footnote2.copyWith(
              color: scheme.onSurfaceVariant,
              fontSize: 12,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          MiuixTextButton(
            key: ValueKey('comic-detail-chapter-${album.id}'),
            foregroundColor: _accent(context),
            insideMargin: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            textStyle: MiuixTextStyles.body2.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
            onClick: () => onRead(album.id, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(MiuixIcons.menu_book_outlined, size: 18),
                const SizedBox(width: 8),
                Text(
                  context.l10n.tr('打开本章', en: 'Open chapter'),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _accent(BuildContext context) => _chapterAccent(context);
}

/// Shared by online details and the downloaded album's offline reading entry.
class ComicChapterButtons extends StatelessWidget {
  final List<Series> chapters;
  final int? lastChapterId;
  final void Function(int chapterId, int page) onRead;
  final String keyPrefix;

  const ComicChapterButtons({
    required this.chapters,
    required this.onRead,
    this.lastChapterId,
    this.keyPrefix = 'comic-detail-chapter',
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final history = context.l10n.tr('上次阅读', en: 'Last read');
    return _chapterPanel(
      context,
      ChapterFlow(
        labels: [
          for (final chapter in chapters)
            (
              title: _chapterTitle(chapter),
              subtitle: chapter.id == lastChapterId ? history : null,
              trailingWidth: 0,
            ),
        ],
        itemBuilder: (context, index) => _chapterButton(
          context,
          chapters[index],
          chapters[index].id == lastChapterId,
        ),
      ),
    );
  }

  String _chapterTitle(Series chapter) {
    final sort = chapter.sort.trim();
    final name = chapter.name.trim();
    if (sort.isEmpty) return name;
    if (name.isEmpty || name == sort) return sort;
    return '$sort - $name';
  }

  Widget _chapterButton(BuildContext context, Series chapter, bool lastRead) {
    final theme = MiuixTheme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.isDark;
    final accent = scheme.primary;
    final color = lastRead
        ? scheme.primaryContainer.withValues(alpha: dark ? .45 : .65)
        : dark
        ? scheme.surfaceContainer
        : scheme.surfaceContainerLowest;
    final titleStyle = chapterTitleStyle(context).copyWith(
      color: lastRead ? accent : scheme.onSurface,
    );
    return Semantics(
      selected: lastRead,
      child: MiuixPressable(
        key: ValueKey('$keyPrefix-${chapter.id}'),
        borderRadius: 10,
        onTap: () => onRead(chapter.id, 0),
        child: squircleBackground(
          color: color,
          cornerRadius: 10,
          side: BorderSide(
            color: lastRead
                ? accent.withValues(alpha: .4)
                : scheme.outlineVariant.withValues(alpha: .7),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56, minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: chapterHorizontalPadding,
                vertical: 12,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    _chapterTitle(chapter),
                    textAlign: TextAlign.center,
                    style: titleStyle,
                  ),
                  if (lastRead) ...[
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.tr('上次阅读', en: 'Last read'),
                      style: chapterSubtitleStyle.copyWith(
                        color: titleStyle.color,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color _chapterAccent(BuildContext context) =>
    MiuixTheme.of(context).colorScheme.primary;

Widget _chapterPanel(BuildContext context, Widget child) => squircleBackground(
  color: MiuixTheme.of(context).colorScheme.surfaceContainerLow,
  cornerRadius: 12,
  child: Padding(padding: const EdgeInsets.all(12), child: child),
);
