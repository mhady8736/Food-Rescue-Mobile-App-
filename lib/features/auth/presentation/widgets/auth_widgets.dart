import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/language_switch.dart';
import '../../domain/app_user.dart';

/// Common frame for the sign-in screens: back arrow (when there is somewhere to go
/// back to), the language switch, and a scrollable, width-limited body.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.children, this.showBack = true});

  final List<Widget> children;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: showBack,
        actions: const [Padding(padding: EdgeInsetsDirectional.only(end: 16), child: LanguageSwitch())],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
            ),
          ),
        ),
      ),
    );
  }
}

/// Title and subtitle at the top of an auth screen.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, this.subtitle, this.eyebrow});

  final String title;
  final String? subtitle;
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null) ...[
            Text(eyebrow!, style: text.labelLarge!.copyWith(color: AppColors.accentInk)),
            const SizedBox(height: 6),
          ],
          Text(title, style: text.headlineMedium!.copyWith(color: AppColors.primary)),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, style: text.bodyLarge!.copyWith(color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}

/// Password field with a show/hide eye button.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.validator,
    this.helperText,
    this.isNewPassword = false,
    this.onSubmitted,
    this.label,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final String? helperText;
  final bool isNewPassword;
  final VoidCallback? onSubmitted;

  /// Defaults to "Password" (e.g. "Current password" on the change-password page).
  final String? label;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: [widget.isNewPassword ? AutofillHints.newPassword : AutofillHints.password],
      textInputAction: widget.onSubmitted == null ? TextInputAction.next : TextInputAction.done,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.label ?? l10n.passwordLabel,
        helperText: widget.helperText,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _hidden ? l10n.showPassword : l10n.hidePassword,
          icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
    );
  }
}

/// Two big cards: Donor / Receiver. Admin is never offered.
class RolePicker extends StatelessWidget {
  const RolePicker({super.key, required this.value, required this.onChanged, this.errorText});

  final UserRole? value;
  final ValueChanged<UserRole> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;

    Widget card(UserRole role, IconData icon, String title, String subtitle) {
      final selected = value == role;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: Material(
            color: selected ? AppColors.mint : AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: BorderSide(color: selected ? AppColors.primary : AppColors.inputBorder, width: selected ? 1.5 : 1),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: () => onChanged(role),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, color: AppColors.primary),
                        const Spacer(),
                        Icon(
                          selected ? Icons.radio_button_checked : Icons.radio_button_off,
                          color: selected ? AppColors.primary : AppColors.subtle,
                          size: 20,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(title, style: text.titleMedium!.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: text.bodySmall!.copyWith(color: AppColors.muted)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.joinAs, style: text.titleSmall),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              card(UserRole.donor, Icons.volunteer_activism_outlined, l10n.donorTitle, l10n.donorText),
              const SizedBox(width: 12),
              card(UserRole.receiver, Icons.shopping_basket_outlined, l10n.receiverTitle, l10n.receiverText),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          errorText ?? l10n.roleLockedNote,
          style: text.bodySmall!.copyWith(color: errorText != null ? AppColors.danger : AppColors.subtle),
        ),
      ],
    );
  }
}

/// "or" with a line on each side.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          const Expanded(child: Divider()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              context.l10n.orDivider,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppColors.subtle),
            ),
          ),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}

/// Outlined "Continue with Google" button.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key, required this.onPressed, this.busy = false});

  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: busy ? null : onPressed,
        icon: busy
            ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Text('G', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        label: Text(context.l10n.continueWithGoogle),
      ),
    );
  }
}
