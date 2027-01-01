import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:jmcomic3/miuix/miuix.dart';
import 'package:jmcomic3/l10n/app_localizations.dart';

/// Shared sign-in presentation. Callers retain authentication and navigation;
/// returning an error message keeps the form open for another attempt.
class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.onLogin,
    required this.onGuest,
    required this.agreement,
    this.initialUsername = '',
    this.initialPassword = '',
    this.onBusyChanged,
  });

  final Future<String?> Function(String username, String password) onLogin;
  final Future<void> Function() onGuest;
  final Widget agreement;
  final String initialUsername;
  final String initialPassword;
  final ValueChanged<bool>? onBusyChanged;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  late final _username = TextEditingController(text: widget.initialUsername);
  late final _password = TextEditingController(text: widget.initialPassword);
  final _passwordFocus = FocusNode();
  bool _obscure = true;
  bool _busy = false;
  bool _guestRequest = false;
  String? _error;
  String? _usernameError;
  String? _passwordError;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  bool _validateFields() {
    final l10n = context.l10n;
    final usernameError = _username.text.trim().isEmpty
        ? l10n.inputAccount
        : null;
    final passwordError = _password.text.isEmpty ? l10n.inputPassword : null;
    if (usernameError == null && passwordError == null) {
      if (_usernameError != null || _passwordError != null) {
        setState(() {
          _usernameError = null;
          _passwordError = null;
        });
      }
      return true;
    }
    setState(() {
      _usernameError = usernameError;
      _passwordError = passwordError;
    });
    return false;
  }

  Future<void> _submit({bool guest = false}) async {
    if (_busy || (!guest && !_validateFields())) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _guestRequest = guest;
      _error = null;
    });
    widget.onBusyChanged?.call(true);
    try {
      String? error;
      if (guest) {
        await widget.onGuest();
      } else {
        // Password whitespace is significant; never normalize it.
        error = await widget.onLogin(_username.text.trim(), _password.text);
      }
      if (!mounted) return;
      if (error == null && !guest) TextInput.finishAutofillContext();
      setState(() => _error = error);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = context.l10n.tr(
          '暂时无法连接，请检查网络后重试。',
          en: 'Unable to connect. Check your connection and retry.',
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        widget.onBusyChanged?.call(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = MiuixTheme.of(context).colorScheme;
    return PopScope(
      canPop: !_busy,
      child: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            MiuixTextField(
              key: const ValueKey('login-account'),
              controller: _username,
              enabled: !_busy,
              label: l10n.account,
              leadingIcon: const Icon(MiuixIcons.person_outline_rounded),
              textInputAction: TextInputAction.next,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              onSubmitted: (_) => _passwordFocus.requestFocus(),
            ),
            if (_usernameError != null) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _usernameError!,
                  style: MiuixTextStyles.footnote2.copyWith(
                    color: colors.error,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            MiuixTextField(
              key: const ValueKey('login-password'),
              controller: _password,
              focusNode: _passwordFocus,
              enabled: !_busy,
              obscureText: _obscure,
              label: l10n.password,
              leadingIcon: const Icon(MiuixIcons.lock_outline_rounded),
              trailingIcon: MiuixIconButton(
                tooltip: _obscure
                    ? l10n.tr('显示密码', en: 'Show password')
                    : l10n.tr('隐藏密码', en: 'Hide password'),
                enabled: !_busy,
                onClick: _busy
                    ? null
                    : () => setState(() => _obscure = !_obscure),
                icon: _obscure
                    ? MiuixIcons.visibility_outlined
                    : MiuixIcons.visibility_off_outlined,
                iconSize: 20,
                size: 36,
              ),
              textInputAction: TextInputAction.done,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              onSubmitted: (_) => _submit(),
            ),
            if (_passwordError != null) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _passwordError!,
                  style: MiuixTextStyles.footnote2.copyWith(
                    color: colors.error,
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: squircleBackground(
                  color: colors.errorContainer,
                  cornerRadius: 12,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          MiuixIcons.error_outline_rounded,
                          size: 20,
                          color: colors.onErrorContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _error!,
                            style: MiuixTextStyles.body2.copyWith(
                              color: colors.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            MiuixButton(
              key: const ValueKey('login-submit'),
              primary: true,
              expanded: true,
              minHeight: 48,
              enabled: !_busy,
              onClick: _busy ? null : () => _submit(),
              insideMargin: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_busy && !_guestRequest)
                    const SizedBox.square(
                      dimension: 18,
                      child: MiuixCircularProgress(size: 18, strokeWidth: 2),
                    )
                  else
                    const Icon(MiuixIcons.login_rounded, size: 20),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      _busy && !_guestRequest
                          ? l10n.tr('正在登录…', en: 'Signing in…')
                          : l10n.login,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            MiuixButton(
              key: const ValueKey('login-guest'),
              expanded: true,
              minHeight: 48,
              enabled: !_busy,
              onClick: _busy ? null : () => _submit(guest: true),
              insideMargin: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_busy && _guestRequest)
                    const SizedBox.square(
                      dimension: 18,
                      child: MiuixCircularProgress(size: 18, strokeWidth: 2),
                    )
                  else
                    const Icon(MiuixIcons.explore_outlined, size: 20),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      _busy && _guestRequest
                          ? l10n.tr('正在进入…', en: 'Opening…')
                          : l10n.tr('以游客身份继续', en: 'Continue as guest'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.tr(
                '游客可浏览内容，收藏和评论需登录。',
                en: 'Guests can browse. Favorites and comments require login.',
              ),
              textAlign: TextAlign.center,
              style: MiuixTextStyles.footnote2.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            // A new route during authentication would steal the caller's
            // completion navigation (for example, closing the terms sheet).
            ExcludeFocus(
              excluding: _busy,
              child: IgnorePointer(ignoring: _busy, child: widget.agreement),
            ),
          ],
        ),
      ),
    );
  }
}
