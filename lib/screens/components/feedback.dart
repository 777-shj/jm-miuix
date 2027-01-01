import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';
import 'package:jmcomic3/miuix/miuix.dart';

import 'dialogs.dart';

final _activeToasts = Expando<_ToastEntry>();

/// Show transient feedback above dialog and bottom-sheet barriers.
void defaultToast(
  BuildContext context,
  String title, {
  double bottomInset = 0,
}) {
  if (!context.mounted) return;
  final overlay = Overlay.of(context, rootOverlay: true);
  _activeToasts[overlay]?.dismiss();
  final miuix = MiuixTheme.of(context);
  final toast = _ToastEntry(
    overlay,
    context.l10n.tr(title),
    miuix.isDark,
    Directionality.of(context),
    bottomInset,
  );
  _activeToasts[overlay] = toast;
  toast.show();
}

class _ToastEntry {
  _ToastEntry(
    this.overlay,
    String message,
    this.isDark,
    TextDirection direction,
    double bottomInset,
  ) {
    entry = OverlayEntry(
      builder: (context) => IgnorePointer(
        child: MiuixThemeScope(
          isDarkOverride: isDark,
          child: Directionality(
            textDirection: direction,
            child: _ToastBubble(message: message, bottomInset: bottomInset),
          ),
        ),
      ),
    );
    entry.addListener(_onMountChanged);
  }

  final OverlayState overlay;
  final bool isDark;
  late final OverlayEntry entry;
  Timer? _timer;
  bool _dismissed = false;

  void show() {
    overlay.insert(entry);
    _timer = Timer(const Duration(seconds: 2), dismiss);
  }

  void _onMountChanged() {
    if (entry.mounted || _dismissed) return;
    _timer?.cancel();
    // The owning navigator can disappear before the toast expires. Release
    // the entry after its current unmount, outside the locked widget tree.
    scheduleMicrotask(dismiss);
  }

  void dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    _timer?.cancel();
    if (identical(_activeToasts[overlay], this)) _activeToasts[overlay] = null;
    entry
      ..remove()
      ..dispose();
  }
}

class _ToastBubble extends StatelessWidget {
  const _ToastBubble({required this.message, required this.bottomInset});

  final String message;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom + bottomInset),
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: media.disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 180),
            builder: (context, value, child) =>
                Opacity(opacity: value, child: child),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Semantics(
                child: MiuixSnackbar(
                  key: const ValueKey('feedback-bubble'),
                  message: message,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> copyToClipBoard(BuildContext context, String text) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      defaultToast(
        context,
        context.l10n.tr('已复制到剪贴板', en: 'Copied to clipboard'),
      );
    }
  } on PlatformException {
    if (context.mounted) {
      defaultToast(
        context,
        context.l10n.tr('复制失败', en: 'Could not copy to clipboard'),
      );
    }
  }
}

Future<void> confirmCopy(BuildContext context, String content) async {
  if (await confirmDialog(
        context,
        context.l10n.tr('复制', en: 'Copy'),
        content,
      ) &&
      context.mounted) {
    await copyToClipBoard(context, content);
  }
}
