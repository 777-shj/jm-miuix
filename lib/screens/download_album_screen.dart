import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/basic/methods.dart';
import 'package:jmcomic3/basic/reader_pages.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/screens/components/comic_download_card.dart';
import 'package:jmcomic3/screens/components/item_builder.dart';

import 'comic_info_screen.dart';
import 'comic_reader_screen.dart';
import 'comic_search_screen.dart';
import 'components/right_click_pop.dart';
import 'components/comic_detail_chapters.dart';
import 'components/download_polling.dart';

class DownloadAlbumScreen extends StatefulWidget {
  final DownloadAlbum album;

  const DownloadAlbumScreen(this.album, {Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _DownloadAlbumScreenState();
}

class _DownloadAlbumScreenState
    extends DownloadPollingState<DownloadAlbumScreen> {
  late DownloadAlbum _album;
  late Future<DownloadCreate?> _future;
  late Future<ViewLog?> _viewFuture;
  bool _loadingAlbum = false;
  bool _refreshAfterPending = false;
  bool _taskRemoved = false;

  @override
  void initState() {
    super.initState();
    _album = widget.album;
    _future = methods.downloadById(_album.id);
    _viewFuture = methods.findViewLog(_album.id);
    _syncAutoRefresh();
  }

  Future<void> _refreshAlbum() async {
    if (_loadingAlbum) {
      _refreshAfterPending = true;
      return;
    }
    stopDownloadPolling();
    _loadingAlbum = true;
    try {
      final album = await methods.downloadAlbumById(_album.id);
      if (!downloadScreenVisible || _refreshAfterPending) {
        return;
      }
      if (album == null) {
        _taskRemoved = true;
        Navigator.of(context).maybePop();
        return;
      }
      setState(() {
        _album = album;
      });
    } catch (_e) {
      // 下载状态刷新失败不打断详情页阅读入口
    } finally {
      _loadingAlbum = false;
      final refreshAgain = _refreshAfterPending;
      _refreshAfterPending = false;
      if (mounted && !_taskRemoved) {
        if (refreshAgain && downloadScreenVisible) {
          // Ignore an older missing-task result until this fresh read completes.
          _refreshAlbum();
        } else {
          _syncAutoRefresh();
        }
      }
    }
  }

  void _syncAutoRefresh() {
    scheduleDownloadPolling(!_taskRemoved && _album.shouldAutoRefreshStatus);
  }

  @override
  void refreshDownloadStatus() => _refreshAlbum();

  void _reloadViewLog() {
    if (!mounted) {
      return;
    }
    setState(() {
      _viewFuture = methods.findViewLog(_album.id);
    });
  }

  Future<void> _refreshAfterChildRoute() async {
    if (!mounted) return;
    setState(() {
      _future = methods.downloadById(_album.id);
      _viewFuture = methods.findViewLog(_album.id);
    });
    await _refreshAlbum();
  }

  @override
  Widget build(BuildContext context) {
    return rightClickPop(child: buildScreen(context), context: context);
  }

  Widget buildScreen(BuildContext context) {
    return MiuixScaffold(
      topBar: MiuixSmallTopAppBar(
        title: _album.name,
        actions: [
          MiuixIconButton(
            onClick: () async {
              await Navigator.push(
                context,
                MiuixPageRoute(
                  builder: (BuildContext context) {
                    return ComicInfoScreen(_album.id, null);
                  },
                ),
              );
              await _refreshAfterChildRoute();
            },
            icon: MiuixIcons.settings_ethernet_outlined,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: ListView(
              children: [
                ComicDownloadCard(_album),
                if (_album.tagList.isNotEmpty) _buildTags(_album.tagList),
                if (_album.description.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                    child: squircleBackground(
                      color: MiuixTheme.colorsOf(context).surfaceContainer,
                      cornerRadius: 12,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          _album.description.trim(),
                          style: MiuixTextStyles.footnote1.copyWith(
                            height: 1.55,
                            color: MiuixTheme.colorsOf(
                              context,
                            ).onBackgroundVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ItemBuilder(
                  future: _future,
                  onRefresh: () async {
                    setState(() {
                      _future = methods.downloadById(_album.id);
                    });
                  },
                  successBuilder:
                      (
                        BuildContext context,
                        AsyncSnapshot<DownloadCreate?> snapshot,
                      ) {
                        final data = snapshot.data;
                        if (data == null) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                            child: MiuixButton(
                              onClick: () {
                                setState(() {
                                  _future = methods.downloadById(_album.id);
                                });
                                _refreshAlbum();
                              },
                              label: context.l10n.tr(
                                "下载任务不存在",
                                en: "Download task not found",
                              ),
                            ),
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildContinueButton(data),
                            _buildSeries(data),
                          ],
                        );
                      },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTags(List<String> tags) {
    final c = MiuixTheme.colorsOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final tag in tags)
            MiuixPressable(
              borderRadius: 8,
              onTap: () {
                Navigator.of(context).push(
                  MiuixPageRoute(
                    builder: (BuildContext context) {
                      return ComicSearchScreen(initKeywords: tag);
                    },
                  ),
                );
              },
              child: squircleSurface(
                color: c.surfaceContainer,
                cornerRadius: 8,
                side: BorderSide(color: c.dividerLine.withValues(alpha: .8)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Text(
                    tag,
                    style: MiuixTextStyles.footnote1.copyWith(
                      color: c.onSurface,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContinueButton(DownloadCreate create) {
    if (!create.hasChapters) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: FutureBuilder<ViewLog?>(
        future: _viewFuture,
        builder: (BuildContext context, AsyncSnapshot<ViewLog?> snapshot) {
          if (snapshot.hasError) {
            return MiuixButton(
              onClick: _reloadViewLog,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(MiuixIcons.refresh, size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      context.l10n.tr("出错了，点击重试", en: "Error, tap to retry"),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return MiuixButton(
              primary: true,
              enabled: false,
              expanded: true,
              minHeight: 46,
              onClick: null,
              label: context.l10n.loading,
            );
          }
          final log = snapshot.data;
          final canResume =
              log != null && create.containsChapterId(log.lastViewChapterId);
          return MiuixButton(
            primary: true,
            expanded: true,
            minHeight: 46,
            onClick: () => _push(
              create,
              canResume ? log.lastViewChapterId : create.initialChapterId,
              canResume ? log.lastViewPage : 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(MiuixIcons.menu_book_outlined, size: 18),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    canResume
                        ? context.l10n.tr("继续阅读", en: "Continue reading")
                        : context.l10n.tr(
                            "从头开始",
                            en: "Start from beginning",
                          ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSeries(DownloadCreate create) {
    if (create.chapters.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          context.l10n.tr(
            "暂无可阅读章节，下载任务可能尚未同步完成",
            en: "No readable chapters are available yet.",
          ),
          textAlign: TextAlign.center,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1008),
          child: FutureBuilder<ViewLog?>(
            future: _viewFuture,
            builder: (context, snapshot) => ComicChapterButtons(
              chapters: create.readerSeries,
              lastChapterId: snapshot.data?.id == create.album.id
                  ? snapshot.data?.lastViewChapterId
                  : null,
              keyPrefix: 'download-detail-chapter',
              onRead: (id, page) => _push(create, id, page),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _push(DownloadCreate create, int seriesId, int initRank) async {
    if (!create.hasChapters || !create.containsChapterId(seriesId)) {
      // Never use an album id as a chapter id when an imported task has no
      // chapters or a stale view-log points outside this task.
      return;
    }
    await Navigator.push(
      context,
      MiuixPageRoute(
        builder: (context) => ComicReaderScreen(
          comic: ComicBasic(
            id: create.album.id,
            author: create.album.author.join(" / "),
            description: create.album.description,
            name: create.album.name,
            image: "",
          ),
          series: create.readerSeries,
          chapterId: seriesId,
          initRank: initRank,
          loadChapter: (int seriesId) {
            return _loadChapter(create, seriesId);
          },
        ),
      ),
    );
    await _refreshAfterChildRoute();
  }

  Future<ChapterResponse> _loadChapter(
    DownloadCreate create,
    int seriesId,
  ) async {
    if (!create.containsChapterId(seriesId)) {
      throw StateError('download chapter is unavailable');
    }
    final images = ReaderPageRepository.orderOfflineImages(
      await methods.dlImageByChapterId(seriesId),
    );
    final chapter = create.chapterById(seriesId);
    if (chapter == null) {
      throw StateError('download chapter metadata is missing');
    }
    return ChapterResponse(
      id: seriesId,
      series: create.readerSeries,
      tags: create.album.tags.join(" / "),
      name: chapter.name,
      images: images.map((e) => e.name).toList(growable: false),
      seriesId: create.album.id,
      isFavorite: false,
      liked: false,
      offlineImages: images,
    );
  }
}
