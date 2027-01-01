import 'package:flutter/widgets.dart';
import 'package:jmcomic3/basic/runtime_log.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/miuix/miuix.dart';

import 'components/right_click_pop.dart';

class RuntimeLogScreen extends StatefulWidget {
  const RuntimeLogScreen({super.key});

  @override
  State<RuntimeLogScreen> createState() => _RuntimeLogScreenState();
}

class _RuntimeLogScreenState extends State<RuntimeLogScreen> {
  bool _errorsOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = MiuixTheme.of(context).colorScheme;
    return rightClickPop(
      context: context,
      child: MiuixScaffold(
        topBar: MiuixSmallTopAppBar(
          title: l10n.tr('运行日志', en: 'Runtime log'),
          actions: [
            MiuixIconButton(
              size: 48,
              tooltip: l10n.tr('清空日志', en: 'Clear log'),
              onClick: clearRuntimeLog,
              icon: MiuixIcons.delete_outline,
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MiuixTooltip(
                          message: l10n.tr(
                            '仅显示失败的操作',
                            en: 'Show failed operations only',
                          ),
                          child: MiuixChip(
                            selected: _errorsOnly,
                            leading: Icon(
                              MiuixIcons.error_outline,
                              size: 18,
                              color: _errorsOnly
                                  ? scheme.onPrimaryContainer
                                  : scheme.error,
                            ),
                            label: l10n.tr('仅错误', en: 'Errors Only'),
                            onClick: () =>
                                setState(() => _errorsOnly = !_errorsOnly),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.tr(
                            '本次运行最近 $runtimeLogCapacity 次操作 · 名称、结果与耗时',
                            en: 'Last $runtimeLogCapacity operations this session · name, result and duration',
                          ),
                          style: MiuixTextStyles.footnote1.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ValueListenableBuilder<int>(
                      valueListenable: runtimeLogRevision,
                      builder: (context, _, child) {
                        final entries = runtimeLogEntries
                            .where((entry) => !_errorsOnly || entry.failed)
                            .toList(growable: false);
                        if (entries.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Text(
                                _errorsOnly
                                    ? l10n.tr(
                                        '没有错误日志',
                                        en: 'No errors recorded',
                                      )
                                    : l10n.tr('没有日志', en: 'No log entries'),
                                textAlign: TextAlign.center,
                                style: MiuixTextStyles.body1.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                          );
                        }
                        return ListView.builder(
                          itemCount: entries.length,
                          itemBuilder: (context, index) {
                            final entry = entries[index];
                            final time = entry.time
                                .toIso8601String()
                                .split('T')
                                .last
                                .substring(0, 8);
                            return MiuixBasicComponent(
                              insideMargin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              startAction: Icon(
                                entry.failed
                                    ? MiuixIcons.error_outline
                                    : MiuixIcons.check_circle_outline,
                                color: entry.failed
                                    ? scheme.error
                                    : scheme.primary,
                                size: 22,
                              ),
                              title: entry.operation,
                              summary:
                                  '$time · ${entry.duration.inMilliseconds} ms · ${entry.failed ? l10n.tr('失败', en: 'Failed') : l10n.tr('成功', en: 'Succeeded')}',
                            );
                          },
                        );
                      },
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
