import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/validation/validators.dart';
import '../../../shared/widgets/busy_button.dart';
import '../../../shared/widgets/form_message.dart';
import '../application/session.dart';
import '../data/auth_repository.dart';
import '../data/user_repository.dart';
import '../domain/app_user.dart';
import 'widgets/auth_widgets.dart';

/// Sign up with email and password.
///
/// Steps: 1) create the Auth account, 2) send the confirmation email, 3) save
/// `users/{uid}` and `users/{uid}/private/profile`. The router then shows
/// "confirm your email". If step 3 fails (no internet), the account already exists,
/// so pressing the button again only retries step 3.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  UserRole? _role;
  bool _showRoleError = false;
  bool _busy = false;
  bool _googleBusy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formOk = _form.currentState!.validate();
    setState(() => _showRoleError = _role == null);
    if (!formOk || _role == null) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = ref.read(authRepositoryProvider);
    final languageCode = Localizations.localeOf(context).languageCode;
    try {
      // A previous try may have created the account already (then only the profile is missing).
      var user = auth.currentUser;
      if (user == null) {
        user = await auth.register(email: _email.text, password: _password.text);
        try {
          await auth.sendEmailVerification(languageCode);
          ref.read(verificationEmailSentAtProvider.notifier).markSent();
        } on Object catch (e) {
          // Not fatal: the verify page has a "resend" button.
          debugPrint('[Auth] verification email not sent: $e');
        }
      }
      await ref.read(userRepositoryProvider).createProfile(
        uid: user.uid,
        name: _name.text,
        role: _role!,
        email: user.email!,
        phone: _phone.text,
      );
      // The router now moves to "confirm your email" by itself.
    } on Object catch (e) {
      debugPrint('[Auth] register failed: $e');
      if (mounted) setState(() => _error = friendlyError(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Google: new accounts then pick their role on the next page.
  Future<void> _google() async {
    setState(() {
      _googleBusy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).logInWithGoogle();
    } on Object catch (e) {
      debugPrint('[Auth] Google failed: $e');
      if (mounted) setState(() => _error = friendlyError(context.l10n, e));
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validate = Validators(l10n);

    return AuthScaffold(
      children: [
        AuthHeader(title: l10n.registerTitle, subtitle: l10n.registerSubtitle),
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RolePicker(
                  value: _role,
                  errorText: _showRoleError ? l10n.roleRequired : null,
                  onChanged: (role) => setState(() {
                    _role = role;
                    _showRoleError = false;
                  }),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  textInputAction: TextInputAction.next,
                  maxLength: 100,
                  validator: validate.name,
                  decoration: InputDecoration(
                    labelText: l10n.fullNameLabel,
                    prefixIcon: const Icon(Icons.person_outline),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 14),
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
                  validator: validate.newPassword,
                  helperText: l10n.passwordHint,
                  isNewPassword: true,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  textInputAction: TextInputAction.done,
                  textDirection: TextDirection.ltr,
                  maxLength: 30,
                  validator: validate.phone,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: l10n.phoneLabel,
                    helperText: l10n.phoneHint,
                    prefixIcon: const Icon(Icons.phone_outlined),
                    counterText: '',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (_error != null) ...[FormMessage(_error!), const SizedBox(height: 14)],
        BusyButton(label: l10n.registerSubmit, busy: _busy, onPressed: _googleBusy ? null : _submit),
        const OrDivider(),
        GoogleButton(busy: _googleBusy, onPressed: _busy ? null : _google),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.haveAccount),
            TextButton(
              onPressed: () => context.pushReplacement(AppRoutes.login),
              child: Text(l10n.logIn),
            ),
          ],
        ),
      ],
    );
  }
}
