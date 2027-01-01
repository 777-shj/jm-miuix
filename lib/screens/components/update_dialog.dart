import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:jmcomic3/basic/android_update_installer.dart';
import 'package:jmcomic3/basic/background_update.dart';
import 'package:jmcomic3/configs/app_locale.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/screens/components/dialogs.dart';
import 'package:jmcomic3/screens/components/feedback.dart';
import 'package:jmcomic3/basic/trusted_updates.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';

class ReleaseNotes extends StatelessWidget {
  const ReleaseNotes({super.key, required this.body});
  final String body;

  @override
  Widget build(BuildContext context) => MarkdownBody(
    data: body.trim().isEmpty ? context.l10n.updateContentUnavailable : body,
    selectable: true,
    // Release text is informational. Update navigation is through the
    // verified package controls or the fixed official releases link.
    imageBuilder: (_, __, ___) => const SizedBox.shrink(),
  );
}

class UpdateReleaseDialog extends StatelessWidget {
  const UpdateReleaseDialog({super.key, required this.release});
  final TrustedRelease release;

  @override
  Widget build(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.sizeOf(context).width < 600 ? 16 : 40,
          vertical: 24,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 632),
          child: squircleSurface(
            color: c.background,
            cornerRadius: 28,
            child: MateriallessInherited(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      '${context.l10n.tr('发现新版本', en: 'Update available')} ${release.tag}',
                      style: MiuixTextStyles.title3.copyWith(
                        fontWeight: FontWeight.w500,
                        color: c.onBackground,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: SingleChildScrollView(
                        child: SizedBox(
                          width: 600,
                          child: ReleaseNotes(body: release.body),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: OverflowBar(
                      alignment: MainAxisAlignment.end,
                      spacing: 8,
                      overflowSpacing: 8,
                      children: [
                        MiuixTextButton(
                          label: context.l10n.tr('稍后', en: 'Later'),
                          onClick: () => Navigator.of(context).pop(),
                        ),
                        MiuixButton(
                          primary: true,
                          onClick: () => chooseUpdatePackage(context, release),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(MiuixIcons.download_outlined),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  context.l10n.tr('下载更新', en: 'Download update'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
}

Future<void> chooseUpdatePackage(
  BuildContext context,
  TrustedRelease release,
) async {
  final assets = release.assets
      .where(
        (asset) => Platform.isAndroid
            ? asset.name.endsWith('.apk')
            : Platform.isWindows && asset.name.endsWith('.zip'),
      )
      .toList();
  if (assets.isEmpty) {
    defaultToast(
      context,
      context.l10n.tr(
        '该版本暂无可验证的安装包，请查看官方发布页',
        en: 'No verifiable package is available. See the official release page.',
      ),
    );
    return;
  }
  final asset = assets.length == 1
      ? assets.single
      : await chooseMapDialog<UpdateAsset>(
          context,
          title: context.l10n.tr('选择安装包架构', en: 'Choose package architecture'),
          values: {for (final asset in assets) asset.name: asset},
        );
  if (asset == null || !context.mounted) return;
  await _showUpdateDownload(context, release.tag, asset);
}

bool _backgroundDialogOpen = false;

Future<void> _showUpdateDownload(
  BuildContext context,
  String version,
  UpdateAsset asset,
) async {
  if (_backgroundDialogOpen) return;
  _backgroundDialogOpen = true;
  try {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'UpdateDownloadDialog',
      barrierColor: MiuixTheme.colorsOf(context).windowDimming,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, secondaryAnimation) =>
          UpdateDownloadDialog(version: version, asset: asset),
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  } finally {
    _backgroundDialogOpen = false;
  }
}

/// A notification tap is consumed after app authentication/startup completes.
Future<bool> openBackgroundUpdateIfRequested(BuildContext context) async {
  if (_backgroundDialogOpen) return true;
  try {
    final update = await takeBackgroundUpdateRequest();
    if (update == null || !context.mounted) return false;
    unawaited(_showUpdateDownload(context, update.version, update.asset));
    return true;
  } catch (_) {
    if (context.mounted) {
      defaultToast(
        context,
        context.l10n.tr(
          '无法读取更新进度，请重试',
          en: 'Could not read update progress. Retry.',
        ),
      );
    }
    return false;
  }
}

String _size(int bytes) => '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

class UpdateDownloadDialog extends StatefulWidget {
  const UpdateDownloadDialog({
    super.key,
    required this.version,
    required this.asset,
    this.downloader,
    this.downloaderFactory,
    this.installer,
  });
  final String version;
  final UpdateAsset asset;
  final UpdateDownloadTask? downloader;
  final UpdateDownloadTask Function({required bool retry})? downloaderFactory;
  final AndroidUpdateInstaller? installer;

  @override
  State<UpdateDownloadDialog> createState() => _UpdateDownloadDialogState();
}

class _UpdateDownloadDialogState extends State<UpdateDownloadDialog> {
  UpdateDownloadTask? _downloader;
  UpdateDownloadProgress? _progress;
  File? _file;
  bool _failed = false;
  bool _saving = false;
  bool _installing = false;
  bool _cancelling = false;
  bool _installerOpened = false;
  String? _installError;
  String? _savedPath;
  DateTime _lastProgress = DateTime.fromMillisecondsSinceEpoch(0);
  late final _installer = widget.installer ?? const AndroidUpdateInstaller();
  bool get _canInstall =>
      _installer.supported && widget.asset.name.endsWith('.apk');
  bool get _busy => _saving || _installing || _cancelling;
  bool get _background => _downloader?.supportsBackground ?? false;

  @override
  void initState() {
    super.initState();
    _download();
  }

  Future<void> _download({bool retry = false}) async {
    _downloader?.detach();
    final downloader =
        widget.downloaderFactory?.call(retry: retry) ??
        widget.downloader ??
        (isAndroidBackgroundUpdateSupported
            ? AndroidBackgroundUpdateDownloader(
                version: widget.version,
                locale:
                    (currentAppLocale ??
                                WidgetsBinding
                                    .instance
                                    .platformDispatcher
                                    .locale)
                            .languageCode ==
                        'zh'
                    ? 'zh'
                    : 'en',
                retry: retry,
              )
            : UpdateDownloader());
    _downloader = downloader;
    setState(() {
      _failed = false;
      _progress = null;
    });
    try {
      final file = await downloader.download(widget.asset, (progress) {
        if (!mounted) return;
        final now = DateTime.now();
        if (progress.phase != _progress?.phase ||
            now.difference(_lastProgress).inMilliseconds >= 100) {
          _lastProgress = now;
          setState(() => _progress = progress);
        }
      });
      if (!mounted) {
        if (!downloader.supportsBackground) {
          await file.parent.delete(recursive: true);
        }
        return;
      }
      setState(() => _file = file);
    } on UpdateDownloadCancelled {
      // Native tasks can detach while continuing; foreground tasks clean up.
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _save() async {
    final file = _file;
    if (file == null || _busy) return;
    setState(() => _saving = true);
    try {
      // Android uses the system document picker (SAF), which needs no broad
      // storage permission. Only bytes that passed verification reach export.
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      final uri = await FilePicker.saveFile(
        windowsOptions: const WindowsOptions(addToRecent: true),
        dialogTitle: context.l10n.tr('保存更新安装包', en: 'Save update package'),
        fileName: widget.asset.name,
        mimeType: widget.asset.name.endsWith('.apk')
            ? 'application/vnd.android.package-archive'
            : 'application/zip',
        bytes: bytes,
      );
      if (uri != null) {
        if (mounted) {
          setState(
            () => _savedPath = uri.scheme == 'file'
                ? uri.toFilePath()
                : uri.toString(),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        defaultToast(
          context,
          context.l10n.tr(
            '保存失败，请重试',
            en: 'Could not save the package. Please retry.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _install() async {
    final file = _file;
    if (file == null || _busy || !_canInstall) return;
    setState(() {
      _installing = true;
      _installError = null;
      _installerOpened = false;
    });
    try {
      final allowed = await _installer.requestPermission();
      if (!mounted) return;
      if (!allowed) {
        setState(() {
          _installError = context.l10n.tr(
            '尚未允许安装。请重试，并在系统设置中开启“允许来自此来源的应用”。',
            en: 'Installation is not allowed yet. Try again and enable “Allow from this source” in Android settings.',
          );
        });
        return;
      }
      await _installer.install(file, widget.asset.sha256Hex);
      if (!mounted) return;
      setState(() => _installerOpened = true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _installError = context.l10n.tr(
            '无法打开系统安装程序，请重试或保存安装包后手动安装。',
            en: 'Could not open the Android installer. Retry or save the package to install it manually.',
          );
        });
      }
    } finally {
      if (mounted) setState(() => _installing = false);
    }
  }

  @override
  void dispose() {
    _downloader?.detach();
    final file = _file;
    if (file != null && !_background) {
      unawaited(
        file.parent.delete(recursive: true).catchError((_) => file.parent),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _file != null;
    final verifying = _progress?.phase == UpdateDownloadPhase.verifying;
    final c = MiuixTheme.colorsOf(context);
    final colors = MiuixTheme.of(context).colorScheme;
    final status =
        _installError ??
        (_installing
            ? context.l10n.tr(
                '正在准备安装，请完成系统授权…',
                en: 'Preparing installation. Complete the Android permission step…',
              )
            : _installerOpened
            ? context.l10n.tr(
                '已打开系统安装程序，请按系统提示完成更新。',
                en: 'Android installer opened. Follow its prompts to finish the update.',
              )
            : _failed
            ? context.l10n.tr(
                '下载或完整性校验失败，请重试',
                en: 'Download or integrity verification failed. Please retry.',
              )
            : _savedPath != null
            ? context.l10n.tr('安装包已保存', en: 'Package saved')
            : ready
            ? _canInstall
                  ? context.l10n.tr(
                      'SHA-256 校验通过，可以安装更新',
                      en: 'SHA-256 verified. The update is ready to install.',
                    )
                  : context.l10n.tr(
                      'SHA-256 校验通过，可以保存安装包',
                      en: 'SHA-256 verified. The package is ready to save.',
                    )
            : verifying
            ? context.l10n.tr('正在校验 SHA-256…', en: 'Verifying SHA-256…')
            : context.l10n.tr('下载中…', en: 'Downloading…'));
    return PopScope(
      canPop: !_busy,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: MediaQuery.sizeOf(context).width < 600 ? 16 : 40,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 472),
            child: squircleSurface(
              color: c.background,
              cornerRadius: 28,
              child: MateriallessInherited(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Text(
                        '${context.l10n.tr('下载更新', en: 'Download update')} ${widget.version}',
                        style: MiuixTextStyles.title3.copyWith(
                          fontWeight: FontWeight.w500,
                          color: c.onBackground,
                        ),
                      ),
                    ),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: SingleChildScrollView(
                          child: SizedBox(
                            width: 440,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.asset.name,
                                  style: MiuixTextStyles.footnote1.copyWith(
                                    color: c.onSurfaceVariantSummary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                MiuixLinearProgress(
                                  value: verifying
                                      ? null
                                      : _progress?.fraction ?? 0,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 2,
                                  crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '${((_progress?.fraction ?? 0) * 100).toStringAsFixed(0)}%',
                                      style: MiuixTextStyles.body2.copyWith(
                                        color: c.onBackground,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      '${_size(_progress?.received ?? 0)} / ${_size(widget.asset.size)}',
                                      style: MiuixTextStyles.footnote1
                                          .copyWith(
                                            color: c.onSurfaceVariantSummary,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  context.l10n.tr(
                                    '下载线路：GitHub 官方',
                                    en: 'Download route: Official GitHub',
                                  ),
                                  style: MiuixTextStyles.body2.copyWith(
                                    color: c.onBackground,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _failed || _installError != null
                                          ? MiuixIcons.error_outline
                                          : _savedPath != null
                                          ? MiuixIcons.check_circle_outline
                                          : ready
                                          ? MiuixIcons.verified_outlined
                                          : verifying
                                          ? MiuixIcons.shield_outlined
                                          : MiuixIcons.downloading_outlined,
                                      color: _failed || _installError != null
                                          ? colors.error
                                          : colors.primary,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        status,
                                        style: MiuixTextStyles.body2.copyWith(
                                          color: c.onBackground,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (_savedPath != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    _savedPath!,
                                    style: MiuixTextStyles.footnote1.copyWith(
                                      color: c.onSurfaceVariantSummary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    context.l10n.tr(
                                      _canInstall
                                          ? '也可打开已保存的 APK 手动安装。'
                                          : '退出应用后完整解压 ZIP。',
                                      en: _canInstall
                                          ? 'You can also open the saved APK to install it manually.'
                                          : 'Exit the app and extract the entire ZIP.',
                                    ),
                                    style: MiuixTextStyles.body2.copyWith(
                                      color: c.onBackground,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      child: OverflowBar(
                        alignment: MainAxisAlignment.end,
                        spacing: 8,
                        overflowSpacing: 8,
                        children: [
                          MiuixTextButton(
                            enabled: !_busy,
                            onClick: _busy
                                ? null
                                : () async {
                                    final task = _downloader;
                                    if (!ready &&
                                        !_failed &&
                                        task is
                                            AndroidBackgroundUpdateDownloader) {
                                      setState(() => _cancelling = true);
                                      try {
                                        await task.cancelNative();
                                      } catch (_) {
                                        if (mounted) {
                                          setState(() => _cancelling = false);
                                        }
                                        if (context.mounted) {
                                          defaultToast(
                                            context,
                                            context.l10n.tr(
                                              '取消失败，请重试',
                                              en: 'Could not cancel. Retry.',
                                            ),
                                          );
                                        }
                                        return;
                                      }
                                    }
                                    if (context.mounted) {
                                      Navigator.of(context).pop();
                                    }
                                  },
                            label: ready || _failed
                                ? context.l10n.tr('关闭', en: 'Close')
                                : context.l10n.tr('取消', en: 'Cancel'),
                          ),
                          if (_failed)
                            MiuixButton(
                              primary: true,
                              onClick: () => _download(retry: true),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(MiuixIcons.refresh, size: 20),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      context.l10n.tr('重试', en: 'Retry'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (ready && _savedPath == null)
                            MiuixButton(
                              enabled: !_busy,
                              onClick: _busy ? null : _save,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(MiuixIcons.save_alt, size: 20),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      _saving
                                          ? context.l10n.tr(
                                              '保存中…',
                                              en: 'Saving…',
                                            )
                                          : context.l10n.tr(
                                              '保存安装包',
                                              en: 'Save package',
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (_background && !ready && !_failed)
                            MiuixButton(
                              primary: true,
                              enabled: !_busy,
                              onClick: _busy
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    MiuixIcons.download_outlined,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      context.l10n.tr(
                                        '后台下载',
                                        en: 'Download in background',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (ready && _canInstall)
                            MiuixButton(
                              primary: true,
                              enabled: !_busy,
                              onClick: _busy ? null : _install,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _installing
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: MiuixCircularProgress(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(
                                          MiuixIcons.install_mobile,
                                          size: 20,
                                        ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      _installing
                                          ? context.l10n.tr(
                                              '准备安装…',
                                              en: 'Preparing…',
                                            )
                                          : _installerOpened
                                          ? context.l10n.tr(
                                              '重新打开安装程序',
                                              en: 'Reopen installer',
                                            )
                                          : context.l10n.tr(
                                              '安装更新',
                                              en: 'Install update',
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
