import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/application/session.dart';
import '../../auth/domain/app_user.dart';
import '../../profile/presentation/profile_labels.dart';
import '../application/admin_providers.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

/// Admin users list (website: /admin/users): search by name or exact email, filter by
/// role and status, suspend or re-activate. Never shows phone numbers.
class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  final _search = TextEditingController();
  UserRole? _role;
  UserStatus? _status;

  /// The result of an email search ("@" in the box), looked up in Firestore.
  AsyncValue<AppUser?>? _emailHit;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _isEmail => _search.text.contains('@');

  Future<void> _findEmail() async {
    final email = _search.text.trim();
    if (email.isEmpty) return;
    setState(() => _emailHit = const AsyncLoading());
    final result = await AsyncValue.guard(() => ref.read(adminRepositoryProvider).findByEmail(email));
    if (mounted) setState(() => _emailHit = result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final users = ref.watch(adminUsersProvider);
    final myUid = ref.watch(sessionProvider.select((s) => s.authUser?.uid));

    Widget chip<T>(T? value, T? current, String label, void Function(T?) set) => Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(label: Text(label), selected: value == current, onSelected: (_) => setState(() => set(value))),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminUsersTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.adminUsersSearch,
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.clearFilters,
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() {
                          _search.clear();
                          _emailHit = null;
                        }),
                      ),
              ),
              onChanged: (_) => setState(() => _emailHit = null),
              onSubmitted: (_) => _isEmail ? _findEmail() : null,
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                chip<UserRole>(null, _role, l10n.allRoles, (v) => _role = v),
                for (final r in UserRole.values) chip(r, _role, l10n.roleName(r), (v) => _role = v),
                const VerticalDivider(width: 16),
                chip<UserStatus>(null, _status, l10n.allStatuses, (v) => _status = v),
                for (final s in UserStatus.values) chip(s, _status, l10n.userStatusName(s), (v) => _status = v),
              ],
            ),
          ),
          Expanded(
            child: _isEmail
                ? _EmailResult(hit: _emailHit, onFind: _findEmail, myUid: myUid)
                : switch (users) {
                    AsyncValue(:final value?) => _UserList(
                      users: filterUsers(value, search: _search.text, role: _role, status: _status),
                      myUid: myUid,
                    ),
                    AsyncValue(:final error?) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: FormMessage(friendlyError(l10n, error)),
                    ),
                    _ => const Center(child: CircularProgressIndicator()),
                  },
          ),
        ],
      ),
    );
  }
}

/// The users that match the search and the chips.
class _UserList extends StatelessWidget {
  const _UserList({required this.users, required this.myUid});

  final List<AppUser> users;
  final String? myUid;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (users.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [EmptyState(icon: Icons.person_search_outlined, title: l10n.noUsersFound)],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: users.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) => i == 0
          ? Text(
              l10n.usersShown(users.length),
              style: Theme.of(context).textTheme.bodySmall!.copyWith(color: AppColors.muted),
            )
          : UserAdminTile(user: users[i - 1], isMe: users[i - 1].uid == myUid),
    );
  }
}

/// The answer of the exact-email search (emails are private, so the list cannot search them).
class _EmailResult extends ConsumerWidget {
  const _EmailResult({required this.hit, required this.onFind, required this.myUid});

  final AsyncValue<AppUser?>? hit;
  final VoidCallback onFind;
  final String? myUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: switch (hit) {
        null => [
          Text(l10n.emailSearchHint, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppColors.muted)),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(onPressed: onFind, icon: const Icon(Icons.search), label: Text(l10n.findByEmail)),
          ),
        ],
        AsyncLoading() => [const Center(child: CircularProgressIndicator())],
        AsyncError(:final error) => [FormMessage(friendlyError(l10n, error))],
        AsyncData(value: null) => [EmptyState(icon: Icons.person_search_outlined, title: l10n.noUsersFound)],
        // Follow the live document, so suspend / activate shows at once.
        AsyncData(:final value?) => [
          UserAdminTile(user: ref.watch(userDocProvider(value.uid)).value ?? value, isMe: value.uid == myUid),
        ],
      },
    );
  }
}

/// One account with its role, status and the suspend / activate button.
class UserAdminTile extends ConsumerStatefulWidget {
  const UserAdminTile({super.key, required this.user, required this.isMe});

  final AppUser user;
  final bool isMe;

  @override
  ConsumerState<UserAdminTile> createState() => _UserAdminTileState();
}

class _UserAdminTileState extends ConsumerState<UserAdminTile> {
  bool _busy = false;

  Future<void> _toggle() async {
    final l10n = context.l10n;
    final u = widget.user;
    final suspend = !u.isSuspended;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(suspend ? l10n.suspendTitle(u.name) : l10n.activateTitle(u.name)),
        content: Text(suspend ? l10n.suspendText : l10n.activateText),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(
            style: suspend ? FilledButton.styleFrom(backgroundColor: AppColors.danger) : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(suspend ? l10n.suspendAction : l10n.activateAction),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(adminRepositoryProvider)
          .setStatus(
            adminUid: ref.read(sessionProvider).authUser!.uid,
            user: u,
            status: suspend ? UserStatus.suspended : UserStatus.active,
          );
      ref.invalidate(adminCountersProvider);
      messenger.showSnackBar(
        SnackBar(content: Text(suspend ? l10n.userSuspended(u.name) : l10n.userActivated(u.name))),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(l10n, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final u = widget.user;
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.push(AppRoutes.user(u.uid)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.mint,
                foregroundColor: AppColors.primary,
                child: Text(u.name.isEmpty ? '?' : u.name.characters.first.toUpperCase()),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(u.name, style: text.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        StatusBadge(label: l10n.roleName(u.role)),
                        StatusBadge(
                          label: l10n.userStatusName(u.status),
                          tone: u.isSuspended ? BadgeTone.danger : BadgeTone.success,
                        ),
                        if (u.createdAt != null)
                          Text(
                            l10n.memberSinceText(u.createdAt!),
                            style: text.bodySmall!.copyWith(color: AppColors.subtle),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (widget.isMe)
                Text(l10n.thisIsYou, style: text.bodySmall!.copyWith(color: AppColors.subtle))
              else if (_busy)
                const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
              else
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: u.isSuspended ? AppColors.secondary : AppColors.danger),
                  onPressed: _toggle,
                  child: Text(u.isSuspended ? l10n.activateAction : l10n.suspendAction),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
