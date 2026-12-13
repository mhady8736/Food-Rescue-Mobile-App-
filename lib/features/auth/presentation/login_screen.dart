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

/// Email + password log in, or Google. After success the router decides where to go
/// (verify email, choose role, suspended, or the main app).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _googleBusy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, {bool google = false}) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      google ? _googleBusy = true : _busy = true;
    });
    try {
      await action();
    } on Object catch (e) {
      debugPrint('[Auth] login failed: $e');
      if (mounted) setState(() => _error = friendlyError(context.l10n, e));
    } finally {
      if (mounted) setState(() => google ? _googleBusy = false : _busy = false);
    }
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    _run(() => ref.read(authRepositoryProvider).logIn(email: _email.text, password: _password.text));
  }

  void _google() => _run(() => ref.read(authRepositoryProvider).logInWithGoogle(), google: true);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validate = Validators(l10n);

    return AuthScaffold(
      children: [
        AuthHeader(title: l10n.loginTitle, subtitle: l10n.loginSubtitle),
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  textDirection: TextDirection.ltr,
                  validator: validate.email,
                  decoration: InputDecoration(
                    labelText: l10n.emailLabel,
                    prefixIcon: const Icon(Icons.mail_outline),
                  ),
                ),
                const SizedBox(height: 14),
                PasswordField(
                  controller: _password,
                  validator: validate.passwordPresent,
                  onSubmitted: _submit,
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () => context.push(AppRoutes.forgotPassword, extra: _email.text.trim()),
            child: Text(l10n.forgotLink),
          ),
        ),
        if (_error != null) ...[FormMessage(_error!), const SizedBox(height: 14)],
        BusyButton(label: l10n.logIn, busy: _busy, onPressed: _googleBusy ? null : _submit),
        const OrDivider(),
        GoogleButton(busy: _googleBusy, onPressed: _busy ? null : _google),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.newHere),
            TextButton(
              onPressed: () => context.pushReplacement(AppRoutes.register),
              child: Text(l10n.joinNow),
            ),
          ],
        ),
      ],
    );
  }
}
