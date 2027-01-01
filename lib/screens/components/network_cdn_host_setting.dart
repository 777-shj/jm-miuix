import 'package:flutter/widgets.dart';
import 'package:jmcomic3/basic/cdn_host_options.dart';
import 'package:jmcomic3/basic/log.dart';
import 'package:jmcomic3/basic/methods.dart';
import 'package:jmcomic3/basic/network_host_probes.dart';
import 'package:jmcomic3/configs/network_cdn_host.dart';
import 'package:jmcomic3/configs/network_host.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/miuix/miuix.dart';

import 'dialogs.dart';
import 'feedback.dart';
import 'network_host_dialog.dart';

Future<void> chooseCdnHost(BuildContext context) async {
  final choose = await chooseCdnDialog<String>(context);
  if (choose == null || !context.mounted) return;
  try {
    await saveCdnHost(choose);
  } catch (error) {
    if (!context.mounted) return;
    defaultToast(
      context,
      context.l10n.tr('保存线路失败，请重试', en: 'Could not save route. Retry.'),
    );
  }
}

Widget cdnHostSetting() {
  return StatefulBuilder(
    builder: (BuildContext context, void Function(void Function()) setState) {
      return MiuixBasicComponent(
        title: context.l10n.tr('图片分流', en: 'Image routing'),
        summary: currentCdnHostName,
        onClick: () async {
          await chooseCdnHost(context);
          if (context.mounted) setState(() {});
        },
      );
    },
  );
}

Future<T?> chooseCdnDialog<T>(BuildContext context) {
  final probes = NetworkHostProbes(methods.pingCdn);
  return showMiuixDialog<T>(
    context: context,
    maxWidth: 468,
    content: _CdnHostDialog(probes: probes),
  ).whenComplete(probes.stop);
}

class _CdnHostDialog extends StatefulWidget {
  const _CdnHostDialog({required this.probes});

  final NetworkHostProbes probes;

  @override
  State<_CdnHostDialog> createState() => _CdnHostDialogState();
}

class _CdnHostDialogState extends State<_CdnHostDialog> {
  late List<String> _hosts = cdnHostCandidates;
  CdnHostOptions? _options;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    widget.probes.add(_hosts);
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    setState(() {
      _loading = true;
      _failed = false;
      // 刷新时保留原有候选，但不沿用旧 API 的来源标记。
      _options = null;
    });
    try {
      final options = await methods.loadCdnHostOptions();
      if (!mounted) return;
      mergeCdnHostCandidates(options.hosts);
      mergeCdnHostCandidates([options.imageHost, currentCdnHostName]);
      _hosts = cdnHostCandidates;
      widget.probes.add(_hosts);
      _options = options;
    } catch (error) {
      debugPrient('loadCdnHostOptions failed: $error');
      _failed = true;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    widget.probes.dispose();
    super.dispose();
  }

  Widget _option(String host, {bool currentApi = false}) => NetworkHostOption(
    key: Key(currentApi ? 'CDN:current-api:$host' : 'CDN:$host'),
    host: host,
    selected: host.toLowerCase() == currentCdnHostName.toLowerCase(),
    probe: widget.probes[host],
    onTap: () => Navigator.of(context).pop(host),
  );

  Widget _section(String title, {String? detail}) {
    final colors = MiuixTheme.colorsOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: MiuixTextStyles.body2.copyWith(
              color: colors.onBackground,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (detail != null && detail.isNotEmpty) ...[
            const SizedBox(width: 8),
            Expanded(
              child: MiuixTooltip(
                message: detail,
                child: Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: MiuixTextStyles.footnote1.copyWith(
                    color: colors.onBackgroundVariant,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageHost = normalizeNetworkHostCandidate(_options?.imageHost);
    return NetworkHostDialog(
      title: context.l10n.tr('图片分流', en: 'Image routing'),
      onManualInput: () async {
        final host = await displayTextInputDialog(
          context,
          title: context.l10n.tr('图片地址', en: 'Image address'),
          src: currentCdnHostName,
          hint: 'www.example.com',
          presentation: TextInputDialogPresentation.compact,
        );
        if (host != null && context.mounted) Navigator.of(context).pop(host);
      },
      children: [
        _section(
          context.l10n.tr('当前 API', en: 'Current API'),
          detail: _options?.apiHost,
        ),
        if (_loading)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 3, 8, 6),
            child: Row(
              children: [
                const MiuixCircularProgress(size: 12, strokeWidth: 2),
                const SizedBox(width: 8),
                Text(
                  context.l10n.tr('获取中…', en: 'Loading…'),
                  style: MiuixTextStyles.body2.copyWith(
                    color: MiuixTheme.colorsOf(context).onBackground,
                  ),
                ),
              ],
            ),
          )
        else if (_failed)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.tr(
                      '获取失败，可使用下方分流',
                      en: 'Could not load. Saved routes are available below.',
                    ),
                    style: MiuixTextStyles.body2.copyWith(
                      color: MiuixTheme.colorsOf(context).onBackground,
                    ),
                  ),
                ),
                MiuixTextButton(
                  label: context.l10n.tr('重试', en: 'Retry'),
                  onClick: _loadOptions,
                ),
              ],
            ),
          )
        else if (imageHost.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 3, 8, 6),
            child: Text(
              context.l10n.tr('暂未获取图片分流', en: 'No image route available'),
              style: MiuixTextStyles.body2.copyWith(
                color: MiuixTheme.colorsOf(context).onBackground,
              ),
            ),
          )
        else
          _option(imageHost, currentApi: true),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: MiuixDivider(indent: 8, endIndent: 8),
        ),
        _section(context.l10n.tr('全部分流', en: 'All routes')),
        ..._hosts.map(_option),
      ],
    );
  }
}
