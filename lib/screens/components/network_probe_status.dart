import 'package:flutter/widgets.dart';
import 'package:jmcomic3/configs/theme.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/miuix/miuix.dart';

class NetworkProbeStatus extends StatelessWidget {
  const NetworkProbeStatus({required this.probe, super.key});

  final Future<int>? probe;

  @override
  Widget build(BuildContext context) => FutureBuilder<int>(
    future: probe,
    builder: (context, snapshot) {
      final colors = MiuixTheme.colorsOf(context);
      final String title;
      Color color = colors.onBackgroundVariant;
      if (probe == null) {
        title = '—';
      } else if (snapshot.connectionState != ConnectionState.done) {
        title = context.l10n.tr('测速中…', en: 'Testing…');
      } else if (snapshot.hasError || snapshot.requireData <= 0) {
        title = context.l10n.tr('失败', en: 'Failed');
        color = colors.error;
      } else {
        final ping = snapshot.requireData;
        final semantic = AppSemanticColors.of(context);
        title = '$ping ms';
        color = ping <= 200
            ? semantic.success
            : ping <= 500
            ? semantic.warning
            : colors.error;
      }
      return Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.end,
        style: MiuixTextStyles.footnote1.copyWith(
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
          fontWeight: FontWeight.w500,
        ),
      );
    },
  );
}
