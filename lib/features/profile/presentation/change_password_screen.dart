import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/validation/validators.dart';
import '../../../shared/widgets/busy_button.dart';
import '../../../shared/widgets/form_message.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/widgets/auth_widgets.dart';

/// "Change password" (website: PasswordForm): the current password must be right and the
/// new one different. Google accounts have no password yet: they get "Set a password",
/// so they can also log in with their email.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  late final bool _hasPassword = ref.read(authRepositoryProvider).hasPassword;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final auth = ref.read(authRepositoryProvider);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_hasPassword) {
        await auth.changePassword(current: _current.text, next: _next.text);
      } else {
        await auth.setPassword(_next.text);
      }
      messenger.showSnackBar(SnackBar(content: Text(_hasPassword ? l10n.passwordChanged : l10n.passwordSet)));
      if (mounted) context.pop();
    } on FirebaseAuthException catch (e) {
      debugPrint('[Password] ${e.code}');
      if (mounted) setState(() => _error = _message(l10n, e));
    } catch (e) {
      debugPrint('[Password] failed: $e');
      if (mounted) setState(() => _error = friendlyError(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The password-specific answers; everything else gets the usual friendly message.
  String _message(AppLocalizations l10n, FirebaseAuthException e) => switch (e.code) {
    'wrong-password' || 'invalid-credential' || 'INVALID_LOGIN_CREDENTIALS' => l10n.currentPasswordWrong,
    'requires-recent-login' || 'user-mismatch' => l10n.errorRecentLogin,
    'provider-already-linked' => l10n.passwordAlreadySet,
    _ => friendlyError(l10n, e),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final validate = Validators(l10n);

    return Scaffold(
      appBar: AppBar(title: Text(_hasPassword ? l10n.changePasswordTitle : l10n.setPasswordTitle)),
      body: Form(
        key: _form,
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                _hasPassword ? l10n.changePasswordText : l10n.setPasswordText,
                style: text.bodyMedium!.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              if (_hasPassword) ...[
                PasswordField(
                  controller: _current,
                  label: l10n.currentPasswordLabel,
                  validator: validate.passwordPresent,
                ),
                const SizedBox(height: 12),
              ],
              PasswordField(
                controller: _next,
                label: l10n.newPasswordLabel,
                helperText: l10n.passwordHint,
                isNewPassword: true,
                validator: (v) {
                  final problem = validate.newPassword(v);
                  if (problem != null) return problem;
                  if (_hasPassword && v == _current.text) return l10n.samePassword;
                  return null;
                },
              ),
              const SizedBox(height: 12),
              PasswordField(
                controller: _repeat,
                label: l10n.repeatPasswordLabel,
                isNewPassword: true,
                onSubmitted: _submit,
                validator: (v) => v == _next.text ? null : l10n.passwordsDontMatch,
              ),
              if (_error != null) ...[const SizedBox(height: 16), FormMessage(_error!)],
              const SizedBox(height: 20),
              BusyButton(
                busy: _busy,
                onPressed: _submit,
                label: _hasPassword ? l10n.changePasswordTitle : l10n.setPasswordTitle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
