import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/busy_button.dart';
import '../../../shared/widgets/form_message.dart';
import '../application/session.dart';
import '../data/auth_repository.dart';
import 'widgets/auth_widgets.dart';

/// "Confirm your email": the link is sent by Firebase. The person opens it, comes
/// back and taps "I've confirmed". Resending waits [cooldown] between emails.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  static const cooldown = Duration(seconds: 60);

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  Timer? _ticker;
  bool _checking = false;
  bool _sending = false;
  FormMessage? _message;

  /// What the resend button shows now.
  int _shownSeconds = 0;

  @override
  void initState() {
    super.initState();
    // Redraw when the countdown on the resend button moves. The step to 0 counts too: it is
    // the one that makes the button work again.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft != _shownSeconds) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  int get _secondsLeft {
    final sentAt = ref.read(verificationEmailSentAtProvider);
    if (sentAt == null) return 0;
    final left = VerifyEmailScreen.cooldown - DateTime.now().difference(sentAt);
    return left.isNegative ? 0 : left.inSeconds + 1;
  }

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _message = null;
    });
    try {
      final verified = await ref.read(authRepositoryProvider).refreshEmailVerified();
      if (verified) {
        // The router sees the new flag and opens the main app.
        ref.read(authRefreshProvider.notifier).bump();
      } else if (mounted) {
        setState(() => _message = FormMessage(context.l10n.verifyNotYet, tone: FormMessageTone.info));
      }
    } on Object catch (e) {
      if (mounted) setState(() => _message = FormMessage(friendlyError(context.l10n, e)));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _sending = true;
      _message = null;
    });
    try {
      await ref.read(authRepositoryProvider).sendEmailVerification(Localizations.localeOf(context).languageCode);
      ref.read(verificationEmailSentAtProvider.notifier).markSent();
      if (mounted) {
        setState(() => _message = FormMessage(context.l10n.verifySent, tone: FormMessageTone.success));
      }
    } on Object catch (e) {
      if (mounted) setState(() => _message = FormMessage(friendlyError(context.l10n, e)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final email = ref.watch(sessionProvider).authUser?.email ?? '';
    ref.watch(verificationEmailSentAtProvider);
    final secondsLeft = _shownSeconds = _secondsLeft;

    return AuthScaffold(
      showBack: false,
      children: [
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(color: AppColors.mint, shape: BoxShape.circle),
            child: const Icon(Icons.mark_email_unread_outlined, size: 40, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 24),
        AuthHeader(eyebrow: l10n.verifyEyebrow, title: l10n.verifyTitle, subtitle: l10n.verifyText(email)),
        FormMessage(l10n.verifyWhy, tone: FormMessageTone.info),
        const SizedBox(height: 20),
        if (_message != null) ...[_message!, const SizedBox(height: 14)],
        BusyButton(label: l10n.verifyCheck, busy: _checking, onPressed: _check),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: secondsLeft > 0 || _sending ? null : _resend,
          child: Text(secondsLeft > 0 ? l10n.verifyResendIn(secondsLeft) : l10n.verifyResend),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () {
            ref.invalidate(verificationEmailSentAtProvider);
            ref.read(authRepositoryProvider).logOut();
          },
          child: Text(l10n.useAnotherAccount),
        ),
      ],
    );
  }
}
