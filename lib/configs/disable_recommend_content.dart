import 'package:event/event.dart';
import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';

import 'package:jmcomic3/screens/components/feedback.dart';

import '../basic/methods.dart';
import 'bool_property.dart';
import 'is_pro.dart';

const _propertyName = "disableRecommendContent";
late bool _disableRecommendContent;
final disableRecommendContentEvent = Event();

Future<void> initDisableRecommendContent() async {
  _disableRecommendContent = parseBoolPropertyValue(
    await methods.loadProperty(_propertyName),
    fallback: false,
  );
  if (!hasProAccess) {
    _disableRecommendContent = false;
  }
}

bool currentDisableRecommendContent() {
  return _disableRecommendContent;
}

Widget disableRecommendContentSetting() {
  return StatefulBuilder(
    builder: (BuildContext context, void Function(void Function()) setState) {
      return MiuixSwitchPreference(
        title: context.l10n.tr("关闭推荐内容", en: "Disable recommended content") +
            (!hasProAccess
                ? "\n${context.l10n.tr("（发电后使用）", en: "(Support required)")}"
                : ""),
        summary: _disableRecommendContent
            ? context.l10n.tr("已关闭", en: "Disabled")
            : context.l10n.tr("已开启", en: "Enabled"),
        checked: _disableRecommendContent,
        onCheckedChange: (value) async {
          if (!hasProAccess) {
            defaultToast(
              context,
              context.l10n.tr(
                "需发电后使用此功能",
                en: "Support is required for this feature",
              ),
            );
            return;
          }
          await methods.saveProperty(_propertyName, "$value");
          _disableRecommendContent = value;
          disableRecommendContentEvent.broadcast();
          setState(() {});
        },
      );
    },
  );
}
