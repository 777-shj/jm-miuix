import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/configs/theme.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/screens/components/feedback.dart';
import 'package:jmcomic3/basic/entities.dart';
import 'package:jmcomic3/basic/publication_date.dart';
import 'package:jmcomic3/screens/comic_search_screen.dart';

import '../../configs/display_jmcode.dart';
import '../../configs/search_title_words.dart';
import 'images.dart';

class ComicInfoCard extends StatelessWidget {
  final bool link;
  final ComicBasic comic;

  const ComicInfoCard(this.comic, {this.link = false, Key? key})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = MiuixTheme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final cardSurface = theme.isDark
        ? scheme.surfaceContainerLow
        : scheme.surfaceContainerLowest;
    final titleStyle = MiuixTextStyles.body2.copyWith(
      fontWeight: FontWeight.w500,
      height: 1.4,
    );
    final authorStyle = MiuixTextStyles.footnote2.copyWith(
      color: scheme.primary,
      height: 1.4,
    );
    return squircleBackground(
      color: cardSurface,
      cornerRadius: 14,
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .75)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            squircleClip(
              cornerRadius: 8,
              child: JM3x4Cover(
                comicId: comic.id,
                width: 100 * 3 / 4,
                height: 100,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...link
                      ? [
                          Text.rich(
                            TextSpan(
                              children: [
                                currentSearchTitleWords()
                                    ? TextSpan(
                                        style: titleStyle,
                                        children: titleProcess(
                                          comic.name,
                                          context,
                                        ),
                                        recognizer: LongPressGestureRecognizer()
                                          ..onLongPress = () {
                                            confirmCopy(context, comic.name);
                                          },
                                      )
                                    : TextSpan(
                                        text: comic.name,
                                        style: titleStyle,
                                        children: const [],
                                        recognizer: LongPressGestureRecognizer()
                                          ..onLongPress = () {
                                            confirmCopy(context, comic.name);
                                          },
                                      ),
                                ...currentDisplayJmcode()
                                    ? [
                                        TextSpan(
                                          text: "  (JM${comic.id})",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: semantic.warning,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          recognizer: LongPressGestureRecognizer()
                                            ..onLongPress = () {
                                              confirmCopy(
                                                context,
                                                "JM${comic.id}",
                                              );
                                            },
                                        ),
                                      ]
                                    : [],
                              ],
                            ),
                          ),
                        ]
                      : [
                          Text(
                            comic.name,
                            style: titleStyle,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                  if (comic.author.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    link
                        ? GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(
                                MiuixPageRoute(
                                  builder: (BuildContext context) {
                                    return ComicSearchScreen(
                                      initKeywords: comic.author,
                                    );
                                  },
                                ),
                              );
                            },
                            onLongPress: () {
                              confirmCopy(context, comic.author);
                            },
                            child: Text(comic.author, style: authorStyle),
                          )
                        : Text(comic.author, style: authorStyle),
                  ],
                  const SizedBox(height: 6),
                  _buildCategoryRow(context),
                  ..._buildDateMetaRow(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryRow(BuildContext context) {
    if (comic is ComicSimple) {
      final simple = comic as ComicSimple;
      return Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          ..._category(context, simple.category),
          ..._category(context, simple.categorySub),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  List<Widget> _buildDateMetaRow(BuildContext context) {
    final published = formatPublicationDate(comic.addtime);
    final updated = _formatUnixSeconds(comic.updateAt);
    if (published == null && updated == null) {
      return const [];
    }
    final style = MiuixTextStyles.footnote2;
    return [
      const SizedBox(height: 6),
      Wrap(
        spacing: 12,
        runSpacing: 4,
        children: [
          if (published != null)
            Text(
              context.l10n.tr("发布: $published", en: "Published: $published"),
              style: style,
            ),
          if (updated != null)
            Text(
              context.l10n.tr("更新: $updated", en: "Updated: $updated"),
              style: style,
            ),
        ],
      ),
    ];
  }

  String? _formatUnixSeconds(int? ts) {
    if (ts == null || ts <= 0) {
      return null;
    }
    try {
      final dt = DateTime.fromMillisecondsSinceEpoch(ts * 1000).toLocal();
      String two(int value) => value.toString().padLeft(2, '0');
      return "${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}";
    } catch (_) {
      return null;
    }
  }

  List<Widget> _category(BuildContext context, ComicSimpleCategory category) {
    if (category.title == null) {
      return [];
    }
    final scheme = MiuixTheme.of(context).colorScheme;
    return [
      squircleBackground(
        color: scheme.surfaceContainerLow,
        cornerRadius: 6,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .65)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Text(
            category.title!,
            style: MiuixTextStyles.footnote2.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    ];
  }

  List<TextSpan> titleProcess(String name, BuildContext context) {
    final primary = MiuixTheme.of(context).colorScheme.primary;
    final regExp = RegExp(r"\[[^\]]+\]");
    int start = 0;
    final List<TextSpan> result = [];
    for (final match in regExp.allMatches(name)) {
      if (match.start > start) {
        result.add(TextSpan(text: name.substring(start, match.start + 1)));
      }
      result.add(
        TextSpan(
          text: name.substring(match.start + 1, match.end - 1),
          style: TextStyle(color: primary),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              Navigator.of(context).push(
                MiuixPageRoute(
                  builder: (BuildContext context) {
                    return ComicSearchScreen(
                      initKeywords: name.substring(
                        match.start + 1,
                        match.end - 1,
                      ),
                    );
                  },
                ),
              );
            },
        ),
      );
      if (match.start > start) {
        result.add(TextSpan(text: name.substring(match.end - 1, match.end)));
      }
      start = match.end;
    }
    if (start < name.length) {
      result.add(TextSpan(text: name.substring(start)));
    }
    return result;
  }
}
