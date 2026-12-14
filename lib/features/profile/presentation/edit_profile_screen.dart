import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/geo/geo.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/validation/validators.dart';
import '../../../shared/widgets/busy_button.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/location_prompt.dart';
import '../../auth/application/session.dart';
import '../../auth/data/user_repository.dart';
import '../../auth/domain/app_user.dart';
import '../../donations/presentation/widgets/location_picker.dart';

/// "Edit profile" (website: ProfileForm): name, phone, address and the saved location
/// (map pin, or the phone's current location). Email and account type can't change.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  GeoPoint2? _location;
  bool _loaded = false;
  bool _saving = false;
  bool _locating = false;
  bool _mapActive = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  /// Fills the form once, when both profile documents have arrived.
  void _fill(AppUser user, PrivateProfile? private) {
    if (_loaded) return;
    _loaded = true;
    _name.text = user.name;
    _phone.text = private?.phone ?? '';
    _address.text = private?.address ?? '';
    _location = private?.location;
  }

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    final point = await askForLocation(context, ref);
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (point != null) _location = point;
    });
    if (point != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.locationAdded)));
    }
  }

  Future<void> _save() async {
    final uid = ref.read(sessionProvider).user?.uid;
    if (uid == null || !_form.currentState!.validate()) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(userRepositoryProvider)
          .updateProfile(uid: uid, name: _name.text, phone: _phone.text, address: _address.text, location: _location);
      messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
      if (mounted) context.pop();
    } catch (e) {
      debugPrint('[Profile] save failed: $e');
      if (mounted) setState(() => _error = friendlyError(l10n, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final validate = Validators(l10n);
    final user = ref.watch(sessionProvider).user;
    final private = ref.watch(myPrivateProfileProvider);
    if (user == null || !private.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.editProfileTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    _fill(user, private.value);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfileTitle)),
      body: Form(
        key: _form,
        child: ListView(
          // The page must not scroll while a finger moves the map.
          physics: _mapActive ? const NeverScrollableScrollPhysics() : null,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 100,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              decoration: InputDecoration(labelText: l10n.fullNameLabel, prefixIcon: const Icon(Icons.person_outline)),
              validator: validate.name,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phone,
              maxLength: ProfileLimits.phoneMax,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l10n.phoneLabel,
                helperText: l10n.phoneHint,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
              validator: validate.phone,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _address,
              maxLength: ProfileLimits.addressMax,
              textCapitalization: TextCapitalization.sentences,
              autofillHints: const [AutofillHints.fullStreetAddress],
              decoration: InputDecoration(labelText: l10n.addressOptional, prefixIcon: const Icon(Icons.home_outlined)),
              validator: (v) => (v ?? '').trim().length > ProfileLimits.addressMax ? l10n.addressMax : null,
            ),
            const SizedBox(height: 16),
            Text(l10n.myLocationTitle, style: text.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.myLocationText, style: text.bodySmall!.copyWith(color: AppColors.muted)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _locating ? null : _useMyLocation,
                  icon: _locating
                      ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.my_location),
                  label: Text(_locating ? l10n.gettingLocation : l10n.useMyLocation),
                ),
                if (_location != null)
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                    onPressed: () => setState(() => _location = null),
                    icon: const Icon(Icons.location_off_outlined),
                    label: Text(l10n.removeLocation),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            LocationPicker(
              value: _location,
              onChanged: (p) => setState(() => _location = p),
              onActive: (active) => setState(() => _mapActive = active),
            ),
            if (_error != null) ...[const SizedBox(height: 16), FormMessage(_error!)],
            const SizedBox(height: 20),
            BusyButton(busy: _saving, onPressed: _save, label: l10n.saveChanges),
          ],
        ),
      ),
    );
  }
}
