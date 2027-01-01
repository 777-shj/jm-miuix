import 'package:flutter/widgets.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/miuix/miuix.dart';

enum TextInputDialogPresentation { standard, compact }

Future<String?> displayTextInputDialog(
  BuildContext context, {
  String? title,
  String src = '',
  String? hint,
  String? desc,
  bool isPasswd = false,
  TextInputDialogPresentation presentation =
      TextInputDialogPresentation.standard,
}) {
  final l10n = context.l10n;
  return showMiuixDialog<String>(
    context: context,
    title: title == null ? null : l10n.tr(title),
    content: _TextInputDialogBody(
      initialValue: src,
      hint: hint == null ? null : l10n.tr(hint),
      description: desc == null ? null : l10n.tr(desc),
      obscure: isPasswd,
      compact: presentation == TextInputDialogPresentation.compact,
    ),
  );
}

class _TextInputDialogBody extends StatefulWidget {
  const _TextInputDialogBody({
    required this.initialValue,
    this.hint,
    this.description,
    required this.obscure,
    required this.compact,
  });

  final String initialValue;
  final String? hint;
  final String? description;
  final bool obscure;
  final bool compact;

  @override
  State<_TextInputDialogBody> createState() => _TextInputDialogBodyState();
}

class _TextInputDialogBodyState extends State<_TextInputDialogBody> {
  // Each route owns its controller, including the dismissal animation. Nested
  // dialogs cannot overwrite another prompt or retain its sensitive input.
  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = MiuixTheme.colorsOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MiuixTextField(
          controller: _controller,
          hintText: widget.hint,
          obscureText: widget.obscure,
          autofocus: true,
          onSubmitted: (_) => Navigator.of(context).pop(_controller.text),
        ),
        if (!widget.compact && widget.description != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              widget.description!,
              style: MiuixTextStyles.body2.copyWith(
                color: c.onSurfaceVariantSummary,
              ),
            ),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: MiuixTextButton(
                label: l10n.tr('取消', en: 'Cancel'),
                onClick: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MiuixButton(
                primary: true,
                label: l10n.confirm,
                onClick: () => Navigator.of(context).pop(_controller.text),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

Future<T?> chooseListDialog<T>(
  BuildContext context, {
  required List<T> values,
  required String title,
  String? tips,
}) async {
  final l10n = context.l10n;
  return showMiuixBottomSheet<T>(
    context: context,
    title: l10n.tr(title),
    builder: (sheetContext) {
      final c = MiuixTheme.colorsOf(sheetContext);
      return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final e in values)
              MiuixBasicComponent(
                title: l10n.tr('$e'),
                onClick: () => Navigator.of(sheetContext).pop(e),
              ),
            if (tips != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(
                  l10n.tr(tips),
                  style: MiuixTextStyles.body2.copyWith(
                    color: c.onSurfaceVariantSummary,
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

Future<T?> chooseMapDialog<T>(
  BuildContext buildContext, {
  required String title,
  required Map<String, T> values,
}) async {
  final l10n = buildContext.l10n;
  return showMiuixBottomSheet<T>(
    context: buildContext,
    title: l10n.tr(title),
    builder: (sheetContext) {
      return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final e in values.entries)
              MiuixBasicComponent(
                title: l10n.tr(e.key),
                onClick: () => Navigator.of(sheetContext).pop(e.value),
              ),
          ],
        ),
      );
    },
  );
}

/// 显示一个确认框, 用户关闭弹窗以及选择否都会返回false, 仅当用户选择确定时返回true
Future<bool> confirmDialog(
  BuildContext context,
  String title,
  String content, {
  String? confirmText,
  String? cancelText,
}) async {
  final l10n = context.l10n;
  final result = await showMiuixDialog<bool>(
    context: context,
    title: l10n.tr(title),
    summary: content.isEmpty ? null : l10n.tr(content),
    actionsBuilder: (dialogContext) => [
      MiuixTextButton(
        label: cancelText ?? l10n.tr('取消', en: 'Cancel'),
        onClick: () => Navigator.of(dialogContext).pop(false),
      ),
      MiuixButton(
        primary: true,
        label: confirmText ?? l10n.confirm,
        onClick: () => Navigator.of(dialogContext).pop(true),
      ),
    ],
  );
  return result ?? false;
}
