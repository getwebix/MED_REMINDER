import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Asks for the password so the verification e-mail can be sent again
/// (Firebase needs a signed-in user for that).
///
/// Returns the typed password, or null when the person cancels.
class ResendVerificationDialog extends StatefulWidget {
  const ResendVerificationDialog({super.key, required this.email});

  final String email;

  static Future<String?> show(BuildContext context, String email) {
    return showDialog<String>(
      context: context,
      builder: (_) => ResendVerificationDialog(email: email),
    );
  }

  @override
  State<ResendVerificationDialog> createState() =>
      _ResendVerificationDialogState();
}

class _ResendVerificationDialogState extends State<ResendVerificationDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_password.text.isEmpty) return;
    Navigator.of(context).pop(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      // Title and text scroll together when the font is big or the screen small.
      scrollable: true,
      title: Text(l10n.resendTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.resendBody),
          const SizedBox(height: 4),
          Text(
            widget.email,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          Text(l10n.resendPasswordPrompt),
          const SizedBox(height: 8),
          TextField(
            key: const Key('resend-password'),
            controller: _password,
            obscureText: true,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _confirm(),
            decoration: InputDecoration(
              hintText: l10n.loginPasswordHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('resend-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.resendCancel),
        ),
        // Off until a password is typed.
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _password,
          builder: (context, value, _) => TextButton(
            key: const Key('resend-confirm'),
            onPressed: value.text.isEmpty ? null : _confirm,
            child: Text(l10n.resendConfirm),
          ),
        ),
      ],
    );
  }
}
