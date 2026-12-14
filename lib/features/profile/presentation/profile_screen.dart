import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/firebase_status_badge.dart';
import '../../../shared/widgets/language_switch.dart';
import '../../../shared/widgets/star_rating.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/application/session.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/app_user.dart';
import 'profile_labels.dart';

/// Profile tab: my details (email and account type read-only), Edit profile, Change
/// password, my public profile, the language switch and Log out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final private = ref.watch(myPrivateProfileProvider).value;
    if (user == null) return const SizedBox.shrink();

    final roleLabel = l10n.roleName(user.role);
    final phone = private?.phone;
    final address = private?.address;
    // From the live auth user, so "Set a password" turns into "Change password" by itself.
    final hasPassword = session.authUser?.providerData.any((p) => p.providerId == 'password') ?? true;
    final average = user.ratingAverage;

    Widget row(IconData icon, String label, String value, {bool ltr = false, bool locked = false}) => ListTile(
      leading: Icon(icon, color: AppColors.muted),
      title: Text(label, style: text.labelMedium!.copyWith(color: AppColors.subtle)),
      subtitle: Text(
        value,
        style: text.bodyLarge,
        // Emails and phone numbers are always written left to right, but they line up
        // with the rest of the page (on the right in Arabic).
        textDirection: ltr ? TextDirection.ltr : null,
        textAlign: Directionality.of(context) == TextDirection.rtl ? TextAlign.right : TextAlign.left,
      ),
      trailing: locked
          ? Tooltip(
              message: l10n.cantBeChanged,
              child: const Icon(Icons.lock_outline, size: 18, color: AppColors.subtle),
            )
          : null,
    );

    Widget link(IconData icon, String label, VoidCallback onTap) => ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: text.titleSmall),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );

    String orNotAdded(String? v) => (v == null || v.isEmpty) ? l10n.profileNoPhone : v;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.primary,
                child: Text(
                  user.name.isEmpty ? '?' : user.name.characters.first.toUpperCase(),
                  style: text.headlineMedium!.copyWith(color: AppColors.white),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: text.headlineSmall),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        StatusBadge(label: roleLabel, tone: BadgeTone.warning),
                        if (session.authUser?.emailVerified ?? false) StatusBadge(label: l10n.emailConfirmed),
                      ],
                    ),
                    if (user.role == UserRole.donor) ...[
                      const SizedBox(height: 6),
                      if (average == null)
                        Text(l10n.noReviews, style: text.bodySmall!.copyWith(color: AppColors.muted))
                      else
                        Row(
                          children: [
                            Stars(value: average, size: 16),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '${l10n.ratingNumber(average)} · ${l10n.ratingBasedOn(user.ratingCount)}',
                                style: text.bodySmall!.copyWith(color: AppColors.muted),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                row(Icons.person_outline, l10n.profileName, user.name),
                row(Icons.mail_outline, l10n.profileEmail, session.authUser?.email ?? '', ltr: true, locked: true),
                row(Icons.badge_outlined, l10n.profileRole, roleLabel, locked: true),
                row(Icons.phone_outlined, l10n.profilePhone, orNotAdded(phone), ltr: phone != null && phone.isNotEmpty),
                row(Icons.home_outlined, l10n.profileAddress, orNotAdded(address)),
                row(
                  Icons.my_location,
                  l10n.myLocationTitle,
                  private?.location == null ? l10n.profileNoPhone : l10n.locationSaved,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(l10n.profileRoleNote, style: text.bodySmall!.copyWith(color: AppColors.subtle)),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                link(Icons.edit_outlined, l10n.editProfileTitle, () => context.push(AppRoutes.editProfile)),
                link(
                  Icons.password_outlined,
                  hasPassword ? l10n.changePasswordTitle : l10n.setPasswordTitle,
                  () => context.push(AppRoutes.changePassword),
                ),
                link(Icons.visibility_outlined, l10n.viewPublicProfile, () => context.push(AppRoutes.user(user.uid))),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Row(
              children: [
                const Icon(Icons.translate, color: AppColors.muted),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.languageLabel, style: text.titleMedium)),
                const LanguageSwitch(),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger, width: 1.5),
            ),
            icon: const Icon(Icons.logout),
            label: Text(l10n.logOut),
            onPressed: () => ref.read(authRepositoryProvider).logOut(),
          ),
          if (kDebugMode) ...[const SizedBox(height: 24), const Center(child: FirebaseStatusBadge())],
        ],
      ),
    );
  }
}
