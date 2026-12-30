import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../platform/captcha.dart';
import '../platform/providers.dart';
import '../sync/providers.dart';
import '../sync/sync_backend.dart';
import '../sync/sync_service.dart';
import 'code_field.dart';

/// Digits in the emailed sign-in code. Must match the project's "Email OTP
/// Length" in Supabase.
const codeLength = 6;

/// Sync with the user's other devices (ADR 0007): signs in with an emailed
/// code, then shows the account and whether it is up to date.
class SyncTile extends ConsumerWidget {
  const SyncTile({super.key, required this.service});

  final SyncService service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(syncStatusProvider).value ?? service.status;
    final email = status.email ?? '';
    if (status.phase == SyncPhase.signedOut) {
      return ListTile(
        leading: const Icon(Icons.devices_outlined),
        title: Text(l10n.syncTitle),
        subtitle: Text(l10n.syncSignedOut),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => SignInDialog(
            service: service,
            captcha: ref.read(captchaProvider),
            reviewEmail: ref.read(reviewEmailProvider),
            // Back from the browser.
            onVerified: ref.read(desktopShellProvider).showWindow,
          ),
        ),
      );
    }
    final (icon, text) = switch (status.phase) {
      SyncPhase.syncing => (Icons.sync, l10n.syncStatusSyncing(email)),
      SyncPhase.failed => (Icons.cloud_off, l10n.syncStatusFailed(email)),
      _ => (Icons.cloud_done_outlined, l10n.syncStatusSynced(email)),
    };
    return Column(
      children: [
        ListTile(
          leading: Icon(icon),
          title: Text(l10n.syncTitle),
          subtitle: Text(text),
          onTap: service.sync,
          trailing: TextButton(
            onPressed: service.signOut,
            child: Text(l10n.syncSignOut),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.delete_outline),
          title: Text(l10n.accountDelete),
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => DeleteAccountDialog(service: service, email: email),
          ),
        ),
      ],
    );
  }
}

/// Asks before deleting the account, and says so if it could not (FR-20).
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({
    super.key,
    required this.service,
    required this.email,
  });

  final SyncService service;
  final String email;

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _delete() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await widget.service.deleteAccount();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      debugPrint('Delete account: $e');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(l10n.accountDeleteTitle),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.accountDeleteBody(widget.email)),
              const SizedBox(height: 12),
              Text(l10n.accountDeleteKeeps),
              if (_failed) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.accountDeleteFailed,
                  style: TextStyle(color: scheme.error),
                ),
              ],
              if (_busy) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: _busy ? null : _delete,
            child: Text(l10n.accountDeleteConfirm),
          ),
        ],
      ),
    );
  }
}

/// Two steps: the email, then the code sent to it. The stores' test account
/// writes its password instead of a code (ADR 0013).
class SignInDialog extends StatefulWidget {
  const SignInDialog({
    super.key,
    required this.service,
    this.captcha,
    this.reviewEmail = '',
    this.onVerified,
  });

  final SyncService service;

  /// The check in the browser before each code (ADR 0012), if needed.
  final CaptchaGate? captcha;

  /// The test account's email; empty without one.
  final String reviewEmail;
  final VoidCallback? onVerified;

  @override
  State<SignInDialog> createState() => _SignInDialogState();
}

class _SignInDialogState extends State<SignInDialog> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();

  /// The email the code was sent to; `null` while asking for the email.
  String? _sentTo;

  /// The account in [_sentTo] signs in with a password: no code was sent.
  bool _askPassword = false;
  bool _busy = false;

  /// The user is in the browser, at the captcha.
  bool _checking = false;
  String? _error;

  @override
  void dispose() {
    if (_checking) widget.captcha?.cancel();
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> _sendCode() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (!_emailPattern.hasMatch(email)) {
      setState(() => _error = l10n.syncInvalidEmail);
      return;
    }
    if (email.toLowerCase() == widget.reviewEmail.toLowerCase()) {
      setState(() {
        _sentTo = email;
        _askPassword = true;
        _error = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final token = await _passCaptcha();
      if (!mounted) return;
      await widget.service.sendCode(email, captchaToken: token);
      if (!mounted) return;
      setState(() => _sentTo = email);
    } on CaptchaFailure catch (e) {
      if (!mounted || e == CaptchaFailure.cancelled) return;
      setState(() => _error = l10n.syncCaptchaFailed);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = _describe(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _passCaptcha() async {
    final captcha = widget.captcha;
    if (captcha == null) return null;
    setState(() => _checking = true);
    try {
      final token = await captcha.verify(
        Localizations.localeOf(context).languageCode,
      );
      widget.onVerified?.call();
      return token;
    } finally {
      _checking = false;
      if (mounted) setState(() {});
    }
  }

  /// Checks the code once: a second submit (Enter and the button) while the
  /// first is under way would reuse a code the server already spent and
  /// report it as expired.
  Future<void> _verify() async {
    final l10n = AppLocalizations.of(context);
    final email = _sentTo;
    final code = _code.text.trim();
    if (_busy || email == null || code.length != codeLength) return;
    _busy = true;
    setState(() => _error = null);
    try {
      await widget.service.verifyCode(email, code);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = _describe(l10n, e);
      });
    }
  }

  Future<void> _submitPassword() async {
    final l10n = AppLocalizations.of(context);
    final email = _sentTo;
    if (_busy || email == null || _password.text.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final token = await _passCaptcha();
      if (!mounted) return;
      await widget.service.signInWithPassword(
        email,
        _password.text,
        captchaToken: token,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = switch (e) {
          CaptchaFailure.cancelled => null,
          CaptchaFailure() => l10n.syncCaptchaFailed,
          SignInError(kind: SignInErrorKind.wrongCode) =>
            l10n.syncWrongPassword,
          SignInError(kind: SignInErrorKind.network) => l10n.syncNoConnection,
          _ => _describe(l10n, e),
        };
      });
    }
  }

  /// The message for a failed sign-in step.
  static String _describe(AppLocalizations l10n, Object e) {
    if (e is! SignInError) return l10n.syncUnexpectedError('$e');
    return switch (e.kind) {
      SignInErrorKind.network => l10n.syncSendFailed,
      SignInErrorKind.rateLimited => l10n.syncRateLimited,
      SignInErrorKind.wrongCode => l10n.syncWrongCode,
      SignInErrorKind.captcha => l10n.syncCaptchaFailed,
      SignInErrorKind.other => l10n.syncServerError(e.message),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sentTo = _sentTo;
    final askCode = sentTo != null;
    return AlertDialog(
      title: Text(l10n.syncSignInTitle),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(switch (sentTo) {
              null => l10n.syncSignInHint,
              final email when _askPassword => l10n.syncPasswordHint(email),
              final email => l10n.syncCodeSent(email),
            }),
            const SizedBox(height: 16),
            if (_askPassword)
              TextField(
                key: const ValueKey('syncPassword'),
                controller: _password,
                autofocus: true,
                enabled: !_busy,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: l10n.syncPasswordLabel,
                  errorText: _error,
                  errorMaxLines: 4,
                ),
                onSubmitted: (_) => _submitPassword(),
              )
            else if (askCode)
              CodeField(
                fieldKey: const ValueKey('syncCode'),
                controller: _code,
                label: l10n.syncCodeLabel,
                length: codeLength,
                enabled: !_busy,
                errorText: _error,
                onCompleted: _verify,
              )
            else
              TextField(
                key: const ValueKey('syncEmail'),
                controller: _email,
                autofocus: true,
                enabled: !_busy,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: l10n.syncEmailLabel,
                  errorText: _error,
                  errorMaxLines: 4,
                ),
                onSubmitted: (_) => _sendCode(),
              ),
            if (_checking) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Text(
                  _askPassword
                      ? l10n.syncPasswordWaiting
                      : l10n.syncCaptchaWaiting,
                ),
              ),
            ],
            if (_busy) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
      actions: [
        if (askCode && !_checking)
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _sentTo = null;
                    _askPassword = false;
                    _code.clear();
                    _password.clear();
                    _error = null;
                  }),
            child: Text(l10n.syncChangeEmail),
          )
        else
          TextButton(
            // At the captcha, back to the email: to open it again, say.
            onPressed: _checking
                ? widget.captcha!.cancel
                : () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
        FilledButton(
          onPressed: _busy
              ? null
              : _askPassword
              ? _submitPassword
              : (askCode ? _verify : _sendCode),
          child: Text(askCode ? l10n.syncVerify : l10n.syncSendCode),
        ),
      ],
    );
  }
}
