import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../sync/providers.dart';
import '../sync/sync_backend.dart';
import '../sync/sync_service.dart';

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
          builder: (_) => SignInDialog(service: service),
        ),
      );
    }
    final (icon, text) = switch (status.phase) {
      SyncPhase.syncing => (Icons.sync, l10n.syncStatusSyncing(email)),
      SyncPhase.failed => (Icons.cloud_off, l10n.syncStatusFailed(email)),
      _ => (Icons.cloud_done_outlined, l10n.syncStatusSynced(email)),
    };
    return ListTile(
      leading: Icon(icon),
      title: Text(l10n.syncTitle),
      subtitle: Text(text),
      onTap: service.sync,
      trailing: TextButton(
        onPressed: service.signOut,
        child: Text(l10n.syncSignOut),
      ),
    );
  }
}

/// Two steps: the email, then the code sent to it.
class SignInDialog extends StatefulWidget {
  const SignInDialog({super.key, required this.service});

  final SyncService service;

  @override
  State<SignInDialog> createState() => _SignInDialogState();
}

class _SignInDialogState extends State<SignInDialog> {
  final _email = TextEditingController();
  final _code = TextEditingController();

  /// The email the code was sent to; `null` while asking for the email.
  String? _sentTo;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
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
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.service.sendCode(email);
      if (!mounted) return;
      setState(() => _sentTo = email);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = _describe(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Checks the code once: a second submit (Enter and the button) while the
  /// first is under way would reuse a code the server already spent and
  /// report it as expired.
  Future<void> _verify() async {
    final l10n = AppLocalizations.of(context);
    final email = _sentTo;
    final code = _code.text.trim();
    if (_busy || email == null || code.isEmpty) return;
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

  /// The message for a failed sign-in step.
  static String _describe(AppLocalizations l10n, Object e) {
    if (e is! SignInError) return l10n.syncUnexpectedError('$e');
    return switch (e.kind) {
      SignInErrorKind.network => l10n.syncSendFailed,
      SignInErrorKind.rateLimited => l10n.syncRateLimited,
      SignInErrorKind.wrongCode => l10n.syncWrongCode,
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
            Text(askCode ? l10n.syncCodeSent(sentTo) : l10n.syncSignInHint),
            const SizedBox(height: 16),
            if (askCode)
              TextField(
                key: const ValueKey('syncCode'),
                controller: _code,
                autofocus: true,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: l10n.syncCodeLabel,
                  counterText: '',
                  errorText: _error,
                  errorMaxLines: 4,
                ),
                onSubmitted: (_) => _verify(),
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
            if (_busy) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
      actions: [
        if (askCode)
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _sentTo = null;
                    _code.clear();
                    _error = null;
                  }),
            child: Text(l10n.syncChangeEmail),
          )
        else
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
        FilledButton(
          onPressed: _busy ? null : (askCode ? _verify : _sendCode),
          child: Text(askCode ? l10n.syncVerify : l10n.syncSendCode),
        ),
      ],
    );
  }
}
