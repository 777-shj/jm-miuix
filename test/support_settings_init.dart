// Shared initialization for tests that mount the now-flat SettingsScreen.
// Flat groups build every preference immediately, so configs that were
// previously untouched (inside collapsed ExpansionTiles) must be initialized.
import 'package:jmcomic3/configs/Authentication.dart';
import 'package:jmcomic3/configs/app_font_size.dart';
import 'package:jmcomic3/configs/app_orientation.dart';
import 'package:jmcomic3/configs/categories_sort.dart';
import 'package:jmcomic3/configs/display_jmcode.dart';
import 'package:jmcomic3/configs/disable_recommend_content.dart';
import 'package:jmcomic3/configs/download_and_export_to.dart';
import 'package:jmcomic3/configs/export_name_mode.dart';
import 'package:jmcomic3/configs/export_path.dart';
import 'package:jmcomic3/configs/export_rename.dart';
import 'package:jmcomic3/configs/http_protocol.dart';
import 'package:jmcomic3/configs/ignore_upgrade_pop.dart';
import 'package:jmcomic3/configs/ignore_view_log.dart';
import 'package:jmcomic3/configs/network_api_host.dart';
import 'package:jmcomic3/configs/network_cdn_host.dart';
import 'package:jmcomic3/configs/no_animation.dart';
import 'package:jmcomic3/configs/proxy.dart';
import 'package:jmcomic3/configs/quiet_reading_mode.dart';
import 'package:jmcomic3/configs/search_title_words.dart';
import 'package:jmcomic3/configs/show_favorite_badge.dart';
import 'package:jmcomic3/configs/two_page_direction.dart';
import 'package:jmcomic3/configs/using_right_click_pop.dart';
import 'package:jmcomic3/configs/volume_key_control.dart';
import 'package:jmcomic3/configs/web_dav_password.dart';
import 'package:jmcomic3/configs/web_dav_sync_switch.dart';
import 'package:jmcomic3/configs/web_dav_url.dart';
import 'package:jmcomic3/configs/web_dav_username.dart';

Future<void> initSettingsScreenForTest() async {
  await Future.wait([
    initApiHost(),
    initCdnHost(),
    initProxy(),
    initHttpProtocol(),
    initNoAnimation(),
    initTwoPageDirection(),
    initVolumeKeyControl(),
    initIgnoreVewLog(),
    initSearchTitleWords(),
    initUsingRightClickPop(),
    initWebDavSyncSwitch(),
    initWebDavUrl(),
    initWebDavUserName(),
    initWebDavPassword(),
    initShowFavoriteBadge(),
    initCategoriesSort(),
    initFontSizeAdjust(),
    initAppOrientation(),
    initQuietReadingMode(),
    initAuthentication(),
    initDisableRecommendContent(),
    initExportRename(),
    initExportNameMode(),
    initExportPath(),
    initDisplayJmcode(),
    initDownloadAndExportTo(),
    initIgnoreUpgradePop(),
  ]);
}
