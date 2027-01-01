import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';

import 'package:jmcomic3/screens/components/dialogs.dart';
import '../basic/methods.dart';
import 'bool_property.dart';
import 'is_pro.dart';

const _propertyName = "webDavSyncSwitch";
late bool _webDavSyncSwitch;

Future<void> initWebDavSyncSwitch() async {
  _webDavSyncSwitch = parseBoolPropertyValue(
    await methods.loadProperty(_propertyName),
    fallback: false,
  );
}

bool currentWebDavSyncSwitch() {
  return _webDavSyncSwitch;
}

Future<void> _chooseWebDavSyncSwitch(BuildContext context) async {
  final l10n = context.l10n;
  String? result = await chooseListDialog<String>(context,
      title: l10n.tr("开启时自动同步历史记录到 WebDAV",
          en: "Auto-sync history to WebDAV on launch"),
      values: [l10n.yes, l10n.no]);
  if (result != null) {
    var target = result == l10n.yes;
    await methods.saveProperty(_propertyName, "$target");
    _webDavSyncSwitch = target;
  }
}

Widget webDavSyncSwitchSetting() {
  return StatefulBuilder(
    builder: (BuildContext context, void Function(void Function()) setState) {
      return MiuixBasicComponent(
        title: context.l10n.tr("开启时自动同步历史记录到 WebDAV",
            en: "Auto-sync history to WebDAV on launch"),
        titleColor: !hasProAccess ? MiuixPalette.grey : null,
        summary: context.l10n.boolLabel(_webDavSyncSwitch),
        summaryColor: !hasProAccess ? MiuixPalette.grey : null,
        onClick: () async {
          if (!hasProAccess) {
            return;
          }
          await _chooseWebDavSyncSwitch(context);
          setState(() {});
        },
      );
    },
  );
}
