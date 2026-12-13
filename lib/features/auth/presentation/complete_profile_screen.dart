import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/validation/validators.dart';
import '../../../shared/widgets/busy_button.dart';
import '../../../shared/widgets/form_message.dart';
import '../application/session.dart';
import '../data/auth_repository.dart';
import '../data/user_repository.dart';
import '../domain/app_user.dart';
import 'widgets/auth_widgets.dart';

/// For accounts that have no `users/{uid}` yet: new Google accounts, or a sign-up
/// that was cut off. Asks for the role (once, forever) before entering the app.
class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: ref.read(authRepositoryProvider).currentUser?.displayName ?? '',
  );
  final _phone = TextEditingController();
  UserRole? _role;
  bool _showRoleError = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final formOk = _form.currentState!.validate();
    setState(() => _showRoleError = _role == null);
    if (!formOk || _role == null) return;

    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(userRepositoryProvider).createProfile(
        uid: user.uid,
        name: _name.text,
        role: _role!,
        email: user.email!,
        phone: _phone.text,
      );
      // Email/password accounts still need their confirmation email.
      if (!user.emailVerified && ref.read(verificationEmailSentAtProvider) == null && mounted) {
        await ref.read(authRepositoryProvider)
            .sendEmailVerification(Localizations.localeOf(context).languageCode);
        ref.read(verificationEmailSentAtProvider.notifier).markSent();
      }
    } on Object catch (e) {
      debugPrint('[Auth] profile failed: $e');
      if (mounted) setState(() => _error = friendlyError(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validate = Validators(l10n);
    final email = ref.watch(sessionProvider).authUser?.email ?? '';

    return AuthScaffold(
      showBack: false,
      children: [
        AuthHeader(title: l10n.completeProfileTitle, subtitle: l10n.completeProfileText),
        Form(
          key: _form,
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
                initialValue: email,
                enabled: false,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: l10n.emailLabel,
                  prefixIcon: const Icon(Icons.mail_outline),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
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
                controller: _phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                maxLength: 30,
                validator: validate.phone,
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
        const SizedBox(height: 20),
        if (_error != null) ...[FormMessage(_error!), const SizedBox(height: 14)],
        BusyButton(label: l10n.continueAction, busy: _busy, onPressed: _submit),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy ? null : () => ref.read(authRepositoryProvider).logOut(),
          child: Text(l10n.useAnotherAccount),
        ),
      ],
    );
  }
}
