import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/configs/app_font_size.dart';
import 'package:jmcomic3/configs/app_locale.dart';
import 'package:jmcomic3/configs/app_orientation.dart';
import 'package:jmcomic3/screens/components/network_api_host_setting.dart';
import 'package:jmcomic3/screens/components/network_cdn_host_setting.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/screens/download_export_selection_screen.dart';

import 'package:jmcomic3/screens/components/dialogs.dart';
import 'package:jmcomic3/screens/components/feedback.dart';
import 'package:jmcomic3/screens/components/login_agreement.dart';

import '../basic/web_dav_sync.dart';
import '../configs/Authentication.dart';
import 'components/android_display_mode_setting.dart';
import '../configs/categories_sort.dart';
import '../configs/display_jmcode.dart';
import '../configs/download_and_export_to.dart';
import '../configs/disable_recommend_content.dart';
import '../configs/export_name_mode.dart';
import '../configs/export_rename.dart';
import '../configs/ignore_upgrade_pop.dart';
import '../configs/ignore_view_log.dart';
import '../configs/is_pro.dart';
import '../configs/login.dart';
import '../configs/no_animation.dart';
import '../configs/http_protocol.dart';
import '../configs/proxy.dart';
import '../configs/search_title_words.dart';
import '../configs/show_favorite_badge.dart';
import '../configs/theme.dart';
import '../configs/two_page_direction.dart';
import '../configs/using_right_click_pop.dart';
import '../configs/versions.dart';
import '../configs/volume_key_control.dart';
import '../configs/web_dav_password.dart';
import '../configs/web_dav_sync_switch.dart';
import '../configs/web_dav_url.dart';
import '../configs/web_dav_username.dart';
import 'init_screen.dart';
import 'components/right_click_pop.dart';
import 'image_cache_screen.dart';
import 'reader/reader_quiet_mode_setting.dart';
import 'runtime_log_screen.dart';
import 'tag_block_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return _SettingsState();
  }
}

class _SettingsState extends State<SettingsScreen> {
  bool _clearingAccount = false;

  Future<void> _clearAccount() async {
    if (_clearingAccount) return;
    final l10n = context.l10n;
    final route = ModalRoute.of(context);
    setState(() => _clearingAccount = true);
    try {
      if (!await confirmDialog(
        context,
        l10n.clearAccount,
        l10n.clearAccountConfirm,
      )) {
        return;
      }
      await logout();
      if (!mounted || route?.isCurrent != true) return;
      Navigator.of(context).pushAndRemoveUntil(
        MiuixPageRoute(builder: (_) => const InitScreen()),
        (route) => false,
      );
    } catch (_) {
      if (mounted && route?.isCurrent == true) {
        defaultToast(
          context,
          l10n.tr('清除账号失败，请重试', en: 'Unable to clear the account. Retry.'),
        );
      }
    } finally {
      if (mounted) setState(() => _clearingAccount = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return rightClickPop(child: buildScreen(context), context: context);
  }

  Widget _subHeader(BuildContext context, String label) {
    final c = MiuixTheme.colorsOf(context);
    return MiuixSmallTitle(
      label,
      textColor: c.primary,
      insideMargin: const EdgeInsets.fromLTRB(16, 10, 16, 2),
    );
  }

  Widget buildScreen(BuildContext context) {
    final l10n = context.l10n;
    final miuix = MiuixTheme.of(context);
    final scheme = miuix.colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 840;

    Widget section({
      required IconData icon,
      required String title,
      required String summary,
      required List<Widget> children,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(icon, size: 20, color: scheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: MiuixSmallTitle(
                    title,
                    insideMargin: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(42, 0, 16, 8),
            child: Text(
              summary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MiuixTextStyles.body2.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          MiuixCard(
            cornerRadius: wide ? 14 : 16,
            insideMargin: const EdgeInsets.symmetric(vertical: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );

    return MiuixScaffold(
      topBar: MiuixSmallTopAppBar(title: l10n.settings),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(vertical: wide ? 14 : 8),
              child: Column(
                children: [
                  section(
                    icon: MiuixIcons.palette_outlined,
                    title: l10n.tr('外观与显示', en: 'Appearance & Display'),
                    summary: l10n.tr(
                      '主题 · 语言 · 屏幕与字号',
                      en: 'Theme · Language · Display & font',
                    ),
                    children: [
                      themeSetting(context),
                      const MiuixDivider(indent: 16),
                      appLocaleSetting(context),
                      const MiuixDivider(indent: 16),
                      androidDisplayModeSetting(),
                      const MiuixDivider(indent: 16),
                      appOrientationWidget(),
                      const MiuixDivider(indent: 16),
                      categoriesSortSetting(context),
                      const MiuixDivider(indent: 16),
                      const ShowFavoriteBadgeSetting(),
                      const MiuixDivider(indent: 16),
                      ...fontSizeAdjustSettings(),
                    ],
                  ),
                  section(
                    icon: MiuixIcons.manage_accounts_outlined,
                    title: l10n.sectionUserNetwork,
                    summary: l10n.tr(
                      '线路分流 · 代理 · 收藏夹 · 屏蔽标签',
                      en: 'Routes · Proxy · Folders · Blocked tags',
                    ),
                    children: [
                      _subHeader(context, l10n.tr('网络连接', en: 'Network')),
                      apiHostSetting(),
                      const MiuixDivider(indent: 16),
                      cdnHostSetting(),
                      const MiuixDivider(indent: 16),
                      proxySetting(),
                      const MiuixDivider(indent: 16),
                      httpProtocolSetting(),
                      const MiuixDivider(indent: 16),
                      _subHeader(context, l10n.tr('账号偏好', en: 'Account')),
                      createFavoriteFolderItemTile(context),
                      const MiuixDivider(indent: 16),
                      deleteFavoriteFolderItemTile(context),
                      const MiuixDivider(indent: 16),
                      renameFavoriteFolderItemTile(context),
                      const MiuixDivider(indent: 16),
                      MiuixArrowPreference(
                        title: l10n.tr('标签屏蔽', en: 'Blocked tags'),
                        summary: l10n.tr(
                          '账号内容偏好 · 修改次数受限',
                          en: 'Account preferences · limited changes',
                        ),
                        onClick: () async {
                          if (await ensureJwtAccess(
                                context,
                                feature: l10n.tr('标签屏蔽', en: 'Blocked tags'),
                              ) &&
                              context.mounted) {
                            await Navigator.of(context).push(
                              MiuixPageRoute<void>(
                                builder: (_) => const TagBlockScreen(),
                              ),
                            );
                          }
                        },
                      ),
                      const MiuixDivider(indent: 16),
                      MiuixBasicComponent(
                        title: l10n.clearAccount,
                        titleColor: scheme.error,
                        summary: _clearingAccount
                            ? l10n.tr('处理中…', en: 'Processing…')
                            : null,
                        enabled: !_clearingAccount,
                        onClick: _clearingAccount ? null : _clearAccount,
                        insideMargin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ],
                  ),
                  section(
                    icon: MiuixIcons.menu_book_outlined,
                    title: l10n.sectionReading,
                    summary: l10n.tr(
                      '沉浸阅读 · 翻页操控 · 浏览记录',
                      en: 'Immersive · Controls · Reading history',
                    ),
                    children: [
                      const ReaderQuietModeSetting(),
                      const MiuixDivider(indent: 16),
                      volumeKeyControlSetting(),
                      const MiuixDivider(indent: 16),
                      noAnimationSetting(),
                      const MiuixDivider(indent: 16),
                      twoGalleryDirectionSetting(context),
                      const MiuixDivider(indent: 16),
                      ignoreVewLogSetting(),
                      const MiuixDivider(indent: 16),
                      searchTitleWordsSetting(),
                      const MiuixDivider(indent: 16),
                      usingRightClickPopSetting(),
                    ],
                  ),
                  section(
                    icon: MiuixIcons.sync_outlined,
                    title: l10n.sectionSync,
                    summary: l10n.tr(
                      'WebDAV 配置与跨设备同步',
                      en: 'WebDAV server & cross-device sync',
                    ),
                    children: [
                      webDavSyncSwitchSetting(),
                      const MiuixDivider(indent: 16),
                      webDavUrlSetting(),
                      const MiuixDivider(indent: 16),
                      webDavUserNameSetting(),
                      const MiuixDivider(indent: 16),
                      webDavPasswordSetting(),
                      const MiuixDivider(indent: 16),
                      webDavSyncClick(context),
                      const MiuixDivider(indent: 16),
                      webDavSyncUploadClick(context),
                      const MiuixDivider(indent: 16),
                      webDavSyncDownloadClick(context),
                    ],
                  ),
                  section(
                    icon: MiuixIcons.download_outlined,
                    title: l10n.tr('下载与导出', en: 'Downloads & Export'),
                    summary: l10n.tr(
                      '保存路径 · 导出命名 · JM 编号',
                      en: 'Storage path · Export naming · JM code',
                    ),
                    children: [
                      downloadAndExportToSetting(),
                      const MiuixDivider(indent: 16),
                      exportNameModeSetting(),
                      const MiuixDivider(indent: 16),
                      exportRenameSetting(),
                      const MiuixDivider(indent: 16),
                      displayJmcodeSetting(),
                      const MiuixDivider(indent: 16),
                      MiuixArrowPreference(
                        title: l10n.exportIncomplete,
                        onClick: () {
                          Navigator.of(context).push(
                            MiuixPageRoute(
                              builder: (c) =>
                                  const DownloadExportSelectionScreen.includingIncomplete(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  section(
                    icon: MiuixIcons.tune_outlined,
                    title: l10n.sectionSystemApp,
                    summary: l10n.tr(
                      '缓存清理 · 日志 · 应用锁 · 更新与协议',
                      en: 'Cache · Logs · App lock · Updates & terms',
                    ),
                    children: [
                      MiuixArrowPreference(
                        title: l10n.tr('图片缓存', en: 'Image cache'),
                        onClick: () => Navigator.of(context).push(
                          MiuixPageRoute(
                            builder: (_) => const ImageCacheScreen(),
                          ),
                        ),
                      ),
                      const MiuixDivider(indent: 16),
                      MiuixArrowPreference(
                        title: l10n.tr('运行日志', en: 'Runtime log'),
                        onClick: () => Navigator.of(context).push(
                          MiuixPageRoute(
                            builder: (_) => const RuntimeLogScreen(),
                          ),
                        ),
                      ),
                      const MiuixDivider(indent: 16),
                      authenticationSetting(),
                      if (hasProAccess) ...[
                        const MiuixDivider(indent: 16),
                        autoUpdateCheckSetting(),
                        const MiuixDivider(indent: 16),
                        ignoreUpgradePopSetting(),
                      ],
                      const MiuixDivider(indent: 16),
                      disableRecommendContentSetting(),
                      const MiuixDivider(indent: 16),
                      userAgreementSetting(context),
                    ],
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
