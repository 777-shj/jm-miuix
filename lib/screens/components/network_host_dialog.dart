import 'package:flutter/widgets.dart';
import 'package:jmcomic3/basic/network_host_probes.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/screens/components/network_probe_status.dart';

class NetworkHostDialog extends StatelessWidget {
  const NetworkHostDialog({
    required this.title,
    required this.children,
    required this.onManualInput,
    this.refreshAction,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final VoidCallback onManualInput;
  final Widget? refreshAction;

  @override
  Widget build(BuildContext context) {
    final colors = MiuixTheme.colorsOf(context);
    final maxListHeight = MediaQuery.sizeOf(context).height * 0.55;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: MiuixTextStyles.title3.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.onBackground,
                  ),
                ),
              ),
              ?refreshAction,
            ],
          ),
        ),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxListHeight),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
        MiuixDivider(color: colors.dividerLine),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: 4,
            overflowSpacing: 2,
            children: [
              MiuixTextButton(
                label: context.l10n.tr('取消', en: 'Cancel'),
                onClick: () => Navigator.of(context).pop(),
              ),
              MiuixTextButton(
                onClick: onManualInput,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(MiuixIcons.edit_outlined, size: 16),
                    const SizedBox(width: 6),
                    Text(context.l10n.tr('手动输入', en: 'Manual input')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class NetworkHostOption extends StatelessWidget {
  const NetworkHostOption({
    required this.host,
    required this.selected,
    required this.probe,
    required this.onTap,
    super.key,
  });

  final String host;
  final bool selected;
  final NetworkHostProbe probe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = MiuixTheme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      child: MiuixPressable(
        borderRadius: 10,
        onTap: onTap,
        child: squircleBackground(
          color: selected ? colors.primaryContainer : MiuixPalette.transparent,
          cornerRadius: 10,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    child: MiuixTooltip(
                      message: host,
                      child: Text(
                        host,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: MiuixTextStyles.body2.copyWith(
                          color: selected
                              ? colors.onPrimaryContainer
                              : colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 100),
                    child: ValueListenableBuilder(
                      valueListenable: probe,
                      builder: (context, result, _) =>
                          NetworkProbeStatus(probe: result),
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
