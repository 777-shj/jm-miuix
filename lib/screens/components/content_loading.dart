import 'package:flutter/widgets.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/miuix/miuix.dart';

class ContentLoading extends StatelessWidget {
  final String? label;

  const ContentLoading({Key? key, this.label}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final scheme = MiuixTheme.colorsOf(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MiuixCircularProgress(
              size: 34,
              strokeWidth: 2.8,
              color: scheme.primary,
              backgroundColor: scheme.dividerLine.withValues(alpha: .35),
            ),
            const SizedBox(height: 14),
            Text(
              label ?? context.l10n.loading,
              textAlign: TextAlign.center,
              style: MiuixTextStyles.body2.copyWith(
                color: scheme.onSurfaceVariantSummary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
