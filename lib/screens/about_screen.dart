import 'package:flutter/widgets.dart';
import 'package:jmcomic3/basic/app_links.dart';
import 'package:jmcomic3/configs/versions.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/screens/components/badge.dart';

import 'components/right_click_pop.dart';
import 'components/update_dialog.dart';
import 'components/jm_logo.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _AboutState();
  }
}

class _AboutState extends State<AboutScreen> {
  @override
  void initState() {
    super.initState();
    versionEvent.subscribe(_refreshVersion);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final info = latestVersionInfo();
      if ((info ?? "").trim().isEmpty) {
        await silentCheckNewVersion();
        if (mounted) setState(() {});
      }
    });
  }

  void _refreshVersion(_) {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    versionEvent.unsubscribe(_refreshVersion);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return rightClickPop(child: buildScreen(context), context: context);
  }

  Widget buildScreen(BuildContext context) {
    final c = MiuixTheme.colorsOf(context);
    return MiuixScaffold(
      topBar: MiuixSmallTopAppBar(title: context.l10n.about),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              _buildLogo(),
              const SizedBox(height: 12),
              _buildNewestVersion(),
              if (latestVersion != null) _buildGotoGithub(),
              if (updateCheckError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    context.l10n.tr(
                      '无法检查更新，请稍后重试。当前显示最近一次已验证的更新信息。',
                      en: 'Could not check for updates. Showing the last verified release; please retry.',
                    ),
                    style: MiuixTextStyles.body2.copyWith(color: c.error),
                  ),
                ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: MiuixDivider(),
              ),
              _buildVersionText(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    final c = MiuixTheme.colorsOf(context);
    return Row(
      children: [
        const JmLogo(size: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'JMComic3',
                style: MiuixTextStyles.title4.copyWith(
                  fontWeight: FontWeight.w500,
                  color: c.onBackground,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.currentVersionLabel(currentVersion()),
                style: MiuixTextStyles.footnote1.copyWith(
                  color: c.onBackgroundVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNewestVersion() {
    final c = MiuixTheme.colorsOf(context);
    final versionText = latestVersionName ?? context.l10n.noNewVersion;
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        VersionBadged(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              end: 16,
              top: 4,
              bottom: 4,
            ),
            child: Text(
              '${context.l10n.latestVersion}: $versionText',
              style: MiuixTextStyles.body1.copyWith(color: c.onBackground),
            ),
          ),
        ),
        Semantics(
          label: context.l10n.checkUpdate,
          button: true,
          child: MiuixTextButton(
            primary: true,
            onClick: () async {
              await manualCheckNewVersion(context);
              if (mounted) setState(() {});
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(MiuixIcons.refresh, size: 20),
                const SizedBox(width: 6),
                Flexible(child: Text(context.l10n.checkUpdate)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGotoGithub() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (latestRelease != null)
            MiuixButton(
              primary: true,
              onClick: () => chooseUpdatePackage(context, latestRelease!),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(MiuixIcons.download_outlined, size: 20),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      context.l10n.tr('下载更新', en: 'Download update'),
                    ),
                  ),
                ],
              ),
            ),
          MiuixTextButton(
            onClick: () => openUrl(releasePageUrl),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(MiuixIcons.open_in_new, size: 18),
                const SizedBox(width: 6),
                Flexible(child: Text(context.l10n.goToDownloadPage)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVersionText() {
    final c = MiuixTheme.colorsOf(context);
    final info = latestVersionInfo();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.updateContent,
          style: MiuixTextStyles.title4.copyWith(
            fontWeight: FontWeight.w500,
            color: c.onBackground,
          ),
        ),
        const SizedBox(height: 8),
        MiuixCard(
          insideMargin: const EdgeInsets.all(16),
          child: ReleaseNotes(
            body: info != null && info.trim().isNotEmpty
                ? info
                : context.l10n.updateContentUnavailable,
          ),
        ),
      ],
    );
  }
}
