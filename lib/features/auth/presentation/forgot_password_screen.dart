import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/validation/validators.dart';
import '../../../shared/widgets/busy_button.dart';
import '../../../shared/widgets/form_message.dart';
import '../data/auth_repository.dart';
import 'widgets/auth_widgets.dart';

/// Sends Firebase's "reset your password" email. The answer is the same whether
/// or not the email has an account, so nobody can use this page to find accounts.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(
    text: GoRouterState.of(context).extra as String? ?? '',
  );
  bool _busy = false;
  String? _error;
  String? _sentTo;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _sentTo = null;
    });
    final email = _email.text.trim();
    try {
      await ref.read(authRepositoryProvider).sendPasswordReset(
        email: email,
        languageCode: Localizations.localeOf(context).languageCode,
      );
      if (mounted) setState(() => _sentTo = email);
    } on Object catch (e) {
      debugPrint('[Auth] reset failed: $e');
      if (!mounted) return;
      // "No such account" must look exactly like success.
      setState(() {
        if (e is FirebaseAuthException && e.code == 'user-not-found') {
          _sentTo = email;
        } else {
          _error = friendlyError(context.l10n, e);
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AuthScaffold(
      children: [
        AuthHeader(title: l10n.forgotTitle, subtitle: l10n.forgotSubtitle),
        Form(
          key: _form,
          child: TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            validator: Validators(l10n).email,
            decoration: InputDecoration(
              labelText: l10n.emailLabel,
              prefixIcon: const Icon(Icons.mail_outline),
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (_sentTo != null) ...[
          FormMessage(l10n.forgotSentText(_sentTo!), tone: FormMessageTone.success),
          const SizedBox(height: 14),
        ],
        if (_error != null) ...[FormMessage(_error!), const SizedBox(height: 14)],
        BusyButton(label: l10n.forgotSubmit, busy: _busy, onPressed: _submit),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.login),
          child: Text(l10n.forgotBack),
        ),
      ],
    );
  }
}
