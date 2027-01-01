import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/screens/components/dialogs.dart';
import 'package:jmcomic3/screens/components/feedback.dart';
import 'package:jmcomic3/basic/methods.dart';
import 'package:jmcomic3/configs/download_thread_count.dart';
import 'package:jmcomic3/configs/download_and_export_to.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/screens/components/content_loading.dart';
import 'package:jmcomic3/screens/download_import_screen.dart';

import 'components/comic_download_card.dart';
import 'components/download_polling.dart';
import 'components/right_click_pop.dart';
import 'download_album_screen.dart';
import 'download_export_selection_screen.dart';

enum _DownloadsAction { export, concurrency, refresh }

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<StatefulWidget> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends DownloadPollingState<DownloadsScreen> {
  bool _loading = true;
  bool _loadingDownloads = false;
  bool _refreshAfterPending = false;
  List<DownloadAlbum> _downloads = [];
  String? _downloadDirectory;
  String? _directoryError;
  String? _loadError;

  Future<void> _loadDirectory() async {
    try {
      final directory = await methods.getEffectiveDownloadDir();
      if (!mounted) return;
      setState(() {
        _downloadDirectory = directory;
        _directoryError = null;
      });
    } catch (error) {
      if (mounted) setState(() => _directoryError = '$error');
    }
  }

  void _setState(_) {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _load({bool showLoading = false}) async {
    if (_loadingDownloads) {
      _refreshAfterPending = true;
      return;
    }
    stopDownloadPolling();
    _loadingDownloads = true;
    if (showLoading && mounted) {
      setState(() {
        _loading = true;
      });
    }
    try {
      final downloads = await methods.allDownloads();
      if (!mounted || _refreshAfterPending) {
        return;
      }
      setState(() {
        _downloads = downloads;
        _loadError = null;
        _loading = false;
      });
    } catch (error) {
      if (mounted && !_refreshAfterPending) {
        setState(() => _loadError = '$error');
      }
    } finally {
      _loadingDownloads = false;
      final refreshAgain = _refreshAfterPending;
      _refreshAfterPending = false;
      if (mounted) {
        if (refreshAgain && downloadScreenVisible) {
          // A return/action during the read needs a snapshot taken afterward.
          _load(showLoading: showLoading);
        } else {
          if (showLoading && _loading) {
            setState(() {
              _loading = false;
            });
          }
          _syncAutoRefresh();
        }
      }
    }
  }

  void _syncAutoRefresh() {
    scheduleDownloadPolling(_downloads.any((e) => e.shouldAutoRefreshStatus));
  }

  @override
  void refreshDownloadStatus() => _load();

  @override
  void initState() {
    super.initState();
    downloadThreadCountEvent.subscribe(_setState);
    _load(showLoading: true);
    _loadDirectory();
  }

  @override
  void dispose() {
    downloadThreadCountEvent.unsubscribe(_setState);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return rightClickPop(child: buildScreen(context), context: context);
  }

  Widget buildScreen(BuildContext context) {
    final l10n = context.l10n;
    final scheme = MiuixTheme.of(context).colorScheme;
    return MiuixScaffold(
      topBar: MiuixSmallTopAppBar(
        title: l10n.downloads,
        actions: [
          importButton(),
          MiuixIconButton(
            tooltip: l10n.tr('更多下载操作', en: 'More download options'),
            icon: MiuixIcons.more_vert,
            size: 48,
            onClick: _showToolbarMenu,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                  child: MiuixCard(
                    cornerRadius: 12,
                    color: scheme.surfaceContainerLow,
                    insideMargin: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          MiuixIcons.folder_outlined,
                          size: 20,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.tr(
                                  '新下载保存到',
                                  en: 'New downloads are saved to',
                                ),
                                style: MiuixTextStyles.footnote1.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              if (_directoryError != null)
                                Text(
                                  l10n.tr(
                                    '无法读取下载目录：$_directoryError',
                                    en: 'Could not read download directory: $_directoryError',
                                  ),
                                  style: MiuixTextStyles.body2.copyWith(
                                    color: scheme.error,
                                  ),
                                )
                              else
                                Text(
                                  _downloadDirectory ?? l10n.loading,
                                  style: MiuixTextStyles.body2.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        MiuixIconButton(
                          tooltip: _directoryError != null
                              ? l10n.tr('重试', en: 'Retry')
                              : l10n.tr('更改目录', en: 'Change directory'),
                          icon: _directoryError != null
                              ? MiuixIcons.refresh
                              : MiuixIcons.edit_outlined,
                          iconSize: 20,
                          size: 48,
                          onClick: () async {
                            if (_directoryError == null) {
                              await chooseDownloadDirectory(context);
                            }
                            if (mounted) await _loadDirectory();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                if (_loadError != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                    child: MiuixCard(
                      cornerRadius: 12,
                      color: scheme.errorContainer,
                      insideMargin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            MiuixIcons.error_outline,
                            color: scheme.error,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.tr(
                                '无法加载下载列表',
                                en: 'Could not load downloads',
                              ),
                              style: MiuixTextStyles.body2.copyWith(
                                color: scheme.onErrorContainer,
                              ),
                            ),
                          ),
                          MiuixIconButton(
                            tooltip: l10n.tr('重试', en: 'Retry'),
                            icon: MiuixIcons.refresh,
                            iconSize: 20,
                            size: 48,
                            onClick: () =>
                                _load(showLoading: _downloads.isEmpty),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(child: _body()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading && _downloads.isEmpty) {
      return ContentLoading(label: context.l10n.loading);
    }
    if (_downloads.isEmpty && _loadError == null) {
      final scheme = MiuixTheme.of(context).colorScheme;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                MiuixIcons.download_for_offline_outlined,
                size: 36,
                color: scheme.onSurfaceVariant.withValues(alpha: .6),
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.tr(
                  '暂无下载，可从漫画详情添加或导入已有备份。',
                  en: 'No downloads yet. Add chapters from comic details or import a backup.',
                ),
                textAlign: TextAlign.center,
                style: MiuixTextStyles.body2.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return _listView();
  }

  Widget _listView() {
    // 下载记录可能长期累积；列表页只构建可见卡片，避免进入页面时一次性创建全部 Widget。
    return ListView.builder(
      itemCount: _downloads.length,
      itemBuilder: (context, index) {
        final download = _downloads[index];
        return GestureDetector(
          key: Key("DOWNLOAD:${download.id}"),
          onTap: () => _openDownload(download),
          onLongPress: () => _chooseDownloadAction(download),
          onSecondaryTap: () => _chooseDownloadAction(download),
          child: ComicDownloadCard(
            download,
            onActions: download.isDeleting
                ? null
                : () => _chooseDownloadAction(download),
          ),
        );
      },
    );
  }

  Future<void> _openDownload(DownloadAlbum download) async {
    if (download.dlStatus == 3) {
      return;
    }
    await Navigator.of(context).push(
      MiuixPageRoute(
        builder: (BuildContext context) {
          return DownloadAlbumScreen(download);
        },
      ),
    );
    if (!mounted) {
      return;
    }
    _load();
  }

  Future<void> _chooseDownloadAction(DownloadAlbum download) async {
    final deleteLabel = context.l10n.delete;
    final pauseLabel = context.l10n.tr('暂停下载', en: 'Pause download');
    final resumeLabel = context.l10n.tr('继续下载', en: 'Resume download');
    final chooseTitle = context.l10n.choose;
    final action = await chooseListDialog(
      context,
      values: [
        if (download.isQueuedOrDownloading) pauseLabel,
        if (download.isPaused || download.isFailed) resumeLabel,
        deleteLabel,
      ],
      title: chooseTitle,
    );
    if (!mounted || action == null) {
      return;
    }
    try {
      if (action == pauseLabel) {
        await methods.pauseDownload(download.id);
      } else if (action == resumeLabel) {
        await methods.resumeDownload(
          download.id,
          locale: Localizations.localeOf(context).languageCode,
        );
      } else if (action == deleteLabel) {
        await methods.deleteDownload(download.id);
      }
      if (mounted) await _load(showLoading: _downloads.isEmpty);
    } catch (error) {
      if (mounted) defaultToast(context, '$error');
    }
  }

  Widget importButton() {
    return MiuixIconButton(
      tooltip: context.l10n.tr('导入下载', en: 'Import downloads'),
      icon: MiuixIcons.move_to_inbox_outlined,
      size: 48,
      onClick: () async {
        await Navigator.push(
          context,
          MiuixPageRoute(builder: (context) => const DownloadImportScreen()),
        );
        if (!mounted) {
          return;
        }
        _load(showLoading: _downloads.isEmpty);
      },
    );
  }

  Future<void> _showToolbarMenu() async {
    final l10n = context.l10n;
    final action = await showMiuixListPopup<_DownloadsAction>(
      context: context,
      items: [
        MiuixPopupItem(
          label: l10n.tr('导出下载', en: 'Export downloads'),
          value: _DownloadsAction.export,
          icon: const Icon(MiuixIcons.ios_share, size: 20),
        ),
        MiuixPopupItem(
          label: l10n.tr(
            '并发下载：$downloadThreadCount',
            en: 'Concurrent downloads: $downloadThreadCount',
          ),
          value: _DownloadsAction.concurrency,
          icon: const Icon(MiuixIcons.tune, size: 20),
        ),
        MiuixPopupItem(
          label: l10n.tr('刷新下载状态', en: 'Refresh download status'),
          value: _DownloadsAction.refresh,
          icon: const Icon(MiuixIcons.refresh, size: 20),
        ),
      ],
    );
    if (!mounted || action == null) {
      return;
    }
    await _toolbarAction(action);
  }

  Future<void> _toolbarAction(_DownloadsAction action) async {
    try {
      switch (action) {
        case _DownloadsAction.export:
          await Navigator.push(
            context,
            MiuixPageRoute(
              builder: (context) =>
                  const DownloadExportSelectionScreen.completed(),
            ),
          );
          break;
        case _DownloadsAction.concurrency:
          await chooseDownloadThread(context);
          break;
        case _DownloadsAction.refresh:
          await methods.renewAllDownloads(
            locale: Localizations.localeOf(context).languageCode,
          );
          break;
      }
      if (mounted) await _load(showLoading: _downloads.isEmpty);
    } catch (error) {
      if (mounted) defaultToast(context, '$error');
    }
  }
}
