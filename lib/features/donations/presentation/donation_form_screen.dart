import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/geo/geo.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/busy_button.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/location_prompt.dart';
import '../../auth/application/session.dart';
import '../application/donation_providers.dart';
import '../data/donation_repository.dart';
import '../data/photo_processing.dart';
import '../data/photo_storage.dart';
import '../domain/donation.dart';
import 'donation_labels.dart';
import 'widgets/date_time_field.dart';
import 'widgets/donation_card.dart';
import 'widgets/location_picker.dart';

/// "Add a donation" (no id) and "Edit donation" (with the donation id).
class DonationFormScreen extends ConsumerWidget {
  const DonationFormScreen({super.key, this.donationId});

  final String? donationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = donationId;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.donationNewTitle)),
        body: const _DonationForm(),
      );
    }

    final donation = ref.watch(donationProvider(id));
    final uid = ref.watch(sessionProvider).authUser?.uid;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.donationEditTitle)),
      body: switch (donation) {
        AsyncData(value: null) => _Blocked(l10n.errorDonationNotFound),
        AsyncData(:final value?) when value.donorId != uid => _Blocked(l10n.onlyOwner),
        AsyncData(:final value?) when !value.canEditAt(DateTime.now()) => _Blocked(
          l10n.notEditable(l10n.status(value.statusAt(DateTime.now())).toLowerCase()),
        ),
        // Built once with the values as they were when the page opened.
        AsyncData(:final value?) => _DonationForm(key: ValueKey(value.id), original: value),
        AsyncError(:final error) => _Blocked(friendlyError(l10n, error)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Blocked extends StatelessWidget {
  const _Blocked(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: FormMessage(message, tone: FormMessageTone.info),
  );
}

class _DonationForm extends ConsumerStatefulWidget {
  const _DonationForm({super.key, this.original});

  /// The donation being edited (null when adding).
  final Donation? original;

  @override
  ConsumerState<_DonationForm> createState() => _DonationFormState();
}

class _DonationFormState extends ConsumerState<_DonationForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _description;
  late final TextEditingController _quantity;
  late final TextEditingController _address;
  late final TextEditingController _notes;

  FoodType? _foodType;
  DonationUnit? _unit;
  DateTime? _pickupStart;
  DateTime? _pickupEnd;
  DateTime? _expiry;
  GeoPoint2? _location;

  /// The new photo, already shrunk and cleaned (JPEG bytes).
  Uint8List? _newPhoto;
  bool _removeOldPhoto = false;
  bool _preparingPhoto = false;
  double? _uploadProgress;

  bool _locating = false;
  bool _mapActive = false;
  bool _saving = false;
  bool _showLocationError = false;

  /// After the first "Publish", every change re-checks the whole form (the time
  /// errors depend on each other, so a fixed time must clear the other field's error).
  bool _submitted = false;
  String? _error;

  bool get _editing => widget.original != null;

  @override
  void initState() {
    super.initState();
    final d = widget.original;
    _description = TextEditingController(text: d?.description);
    _quantity = TextEditingController(text: d == null ? '' : _plainNumber(d.quantity));
    _address = TextEditingController(text: d?.address);
    _notes = TextEditingController(text: d?.notes);
    _foodType = d?.foodType;
    _unit = d?.unit;
    _location = d?.location;
    if (d != null) {
      _pickupStart = d.pickupStart;
      _pickupEnd = d.pickupEnd;
      _expiry = d.expiryTime;
    } else {
      // Sensible defaults: pickup from the next half hour for 2 hours, food good for 4.
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day, now.hour, now.minute < 30 ? 30 : 60);
      _pickupStart = start;
      _pickupEnd = start.add(const Duration(hours: 2));
      _expiry = start.add(const Duration(hours: 4));
    }
  }

  static String _plainNumber(num n) => n == n.roundToDouble() ? n.toInt().toString() : n.toString();

  @override
  void dispose() {
    _description.dispose();
    _quantity.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  // ---------- validation (same rules and messages as the website) ----------

  /// Accepts "2.5", "2,5" and Arabic digits "٢٫٥".
  num? _parseQuantity(String raw) {
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (final ch in raw.trim().split('')) {
      final i = arabic.indexOf(ch);
      buffer.write(i >= 0 ? '$i' : (ch == '٫' || ch == ',' ? '.' : ch));
    }
    return num.tryParse(buffer.toString());
  }

  ({TimeError? expiry, TimeError? pickupEnd}) get _timeErrors {
    if (_expiry == null || _pickupStart == null || _pickupEnd == null) {
      return (expiry: null, pickupEnd: null);
    }
    return checkDonationTimes(
      expiry: _expiry!,
      pickupStart: _pickupStart!,
      pickupEnd: _pickupEnd!,
      now: DateTime.now(),
    );
  }

  // ---------- location ----------

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    final point = await askForLocation(context, ref);
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (point != null) {
        _location = point;
        _showLocationError = false;
      }
    });
    if (point != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.locationAdded)));
    }
  }

  // ---------- photo ----------

  Future<void> _pickPhoto(ImageSource source) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        // The system shrinks it first (fast); we then shrink and clean it ourselves.
        maxWidth: maxPhotoSide.toDouble(),
        maxHeight: maxPhotoSide.toDouble(),
        imageQuality: 90,
        requestFullMetadata: false,
      );
      if (file == null) return; // cancelled
      setState(() => _preparingPhoto = true);
      final cleaned = await processPhotoInBackground(await file.readAsBytes());
      if (!mounted) return;
      setState(() {
        _newPhoto = cleaned;
        _removeOldPhoto = false;
      });
    } on PlatformException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(e.code == 'camera_access_denied' ? l10n.cameraDenied : l10n.photoPickFailed)),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(friendlyError(l10n, e))));
    } finally {
      if (mounted) setState(() => _preparingPhoto = false);
    }
  }

  void _removePhoto() => setState(() {
    _newPhoto = null;
    _removeOldPhoto = widget.original?.hasPhoto ?? false;
  });

  // ---------- save ----------

  Future<void> _submit() async {
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    final times = _timeErrors;
    final formOk =
        _formKey.currentState!.validate() &&
        times.expiry == null &&
        times.pickupEnd == null &&
        _foodType != null &&
        _unit != null;
    setState(() {
      _submitted = true;
      _showLocationError = _location == null;
      _error = null;
    });
    if (!formOk || _location == null) {
      setState(() => _error = l10n.fixFields);
      return;
    }

    final session = ref.read(sessionProvider);
    final uid = session.authUser!.uid;
    final draft = DonationDraft(
      foodType: _foodType!,
      description: _description.text,
      quantity: _parseQuantity(_quantity.text)!,
      unit: _unit!,
      expiryTime: _expiry!,
      pickupStart: _pickupStart!,
      pickupEnd: _pickupEnd!,
      address: _address.text,
      location: _location!,
      notes: _notes.text,
    );
    final repo = ref.read(donationRepositoryProvider);
    final photos = ref.read(photoStorageProvider);

    // Remember the old photo now: widget.original comes from a live stream, so
    // right after the update it already points to the NEW photo.
    final oldPhotoPath = widget.original?.imagePath;
    setState(() => _saving = true);
    String? uploadedPath;
    try {
      final id = widget.original?.id ?? repo.newId();

      // 1. Upload the new photo first (under the donor's own folder).
      String? uploadedUrl;
      if (_newPhoto != null) {
        uploadedPath = PhotoStorage.pathFor(uid, id, DateTime.now());
        setState(() => _uploadProgress = 0);
        uploadedUrl = await photos.upload(
          uploadedPath,
          _newPhoto!,
          onProgress: (p) {
            if (mounted) setState(() => _uploadProgress = p);
          },
        );
      }

      // 2. Save the document.
      if (_editing) {
        final change = uploadedUrl != null
            ? NewPhoto(uploadedPath!, uploadedUrl)
            : _removeOldPhoto
            ? const RemovedPhoto()
            : const KeepPhoto();
        await repo.update(id, draft, change, previousFoodType: widget.original!.foodType);
        // 3. Only now delete the old photo: the document no longer points to it.
        if (change is! KeepPhoto && oldPhotoPath != uploadedPath) await photos.deleteQuietly(oldPhotoPath);
      } else {
        await repo.create(
          id: id,
          donorId: uid,
          donorName: session.user!.name,
          draft: draft,
          imagePath: uploadedPath,
          imageUrl: uploadedUrl,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_editing ? l10n.changesSaved : l10n.donationPublished)));
      if (_editing) {
        context.pop();
      } else {
        context.pushReplacement(AppRoutes.donation(id));
      }
    } catch (e) {
      debugPrint('[DonationForm] save failed: $e');
      // The document wasn't saved: don't leave the uploaded photo behind.
      await photos.deleteQuietly(uploadedPath);
      if (mounted) setState(() => _error = friendlyError(l10n, e));
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _uploadProgress = null;
        });
      }
    }
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final times = _timeErrors;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(title, style: text.titleMedium!.copyWith(color: AppColors.primary)),
    );

    // Not a ListView: a ListView removes fields that are scrolled off screen, and the
    // form can only check the fields that exist. Here every field always exists.
    return Form(
      key: _formKey,
      autovalidateMode: _submitted ? AutovalidateMode.always : AutovalidateMode.disabled,
      child: SingleChildScrollView(
        physics: _mapActive ? const NeverScrollableScrollPhysics() : null,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_editing) Text(l10n.donationNewSubtitle, style: text.bodyMedium!.copyWith(color: AppColors.muted)),

            section(l10n.aboutTitle),
            DropdownButtonFormField<FoodType>(
              initialValue: _foodType,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.fieldFoodType),
              items: [
                for (final t in FoodType.values)
                  DropdownMenuItem(
                    value: t,
                    child: Row(
                      children: [
                        Icon(iconFor(t), size: 20, color: AppColors.secondary),
                        const SizedBox(width: 10),
                        Flexible(child: Text(l10n.foodType(t), overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _foodType = v),
              validator: (v) => v == null ? l10n.foodTypeInvalid : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 6,
              maxLength: DonationLimits.descriptionMax,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.fieldDescription,
                hintText: l10n.descriptionPlaceholder,
                alignLabelWithHint: true,
              ),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return l10n.descriptionRequired;
                if (t.length < DonationLimits.descriptionMin) return l10n.descriptionMin;
                if (t.length > DonationLimits.descriptionMax) return l10n.descriptionMax;
                return null;
              },
            ),

            section(l10n.sectionAmount),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantity,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: l10n.fieldQuantity),
                    onChanged: (_) => setState(() {}), // unit names follow the number
                    validator: (v) {
                      final q = _parseQuantity(v ?? '');
                      if (q == null) return l10n.quantityNumber;
                      if (q <= 0) return l10n.quantityPositive;
                      if (q > DonationLimits.quantityMax) return l10n.quantityMax;
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<DonationUnit>(
                    initialValue: _unit,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.fieldUnit),
                    items: [
                      for (final u in DonationUnit.values)
                        DropdownMenuItem(value: u, child: Text(l10n.unit(u, _parseQuantity(_quantity.text) ?? 2))),
                    ],
                    onChanged: (v) => setState(() => _unit = v),
                    validator: (v) => v == null ? l10n.unitInvalid : null,
                  ),
                ),
              ],
            ),

            section(l10n.sectionWhen),
            DateTimeField(
              key: const ValueKey('pickupStart'),
              label: l10n.pickupFrom,
              value: _pickupStart,
              onChanged: (v) => setState(() => _pickupStart = v),
              validator: (v) => v == null ? l10n.dateTimeRequired : null,
            ),
            const SizedBox(height: 14),
            DateTimeField(
              key: const ValueKey('pickupEnd'),
              label: l10n.pickupUntil,
              value: _pickupEnd,
              onChanged: (v) => setState(() => _pickupEnd = v),
              validator: (v) {
                if (v == null) return l10n.dateTimeRequired;
                final e = _timeErrors.pickupEnd;
                return e == null ? null : l10n.timeError(e);
              },
            ),
            const SizedBox(height: 14),
            DateTimeField(
              key: const ValueKey('expiry'),
              label: l10n.expiresAt,
              value: _expiry,
              onChanged: (v) => setState(() => _expiry = v),
              validator: (v) {
                if (v == null) return l10n.dateTimeRequired;
                final e = _timeErrors.expiry;
                return e == null ? null : l10n.timeError(e);
              },
            ),
            const SizedBox(height: 6),
            Text(
              l10n.timeHint,
              style: text.bodySmall!.copyWith(
                color: times.pickupEnd != null || times.expiry != null ? AppColors.danger : AppColors.muted,
              ),
            ),

            section(l10n.sectionWhere),
            TextFormField(
              controller: _address,
              maxLength: DonationLimits.addressMax,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.pickupAddress, prefixIcon: const Icon(Icons.place_outlined)),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.length < DonationLimits.addressMin) return l10n.addressRequired;
                if (t.length > DonationLimits.addressMax) return l10n.addressMax;
                return null;
              },
            ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: _locating ? null : _useMyLocation,
              icon: _locating
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location),
              label: Text(_locating ? l10n.gettingLocation : l10n.useMyLocation),
            ),
            const SizedBox(height: 12),
            LocationPicker(
              value: _location,
              onChanged: (p) => setState(() {
                _location = p;
                _showLocationError = false;
              }),
              onActive: (active) => setState(() => _mapActive = active),
            ),
            if (_showLocationError)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l10n.locationRequired, style: text.bodySmall!.copyWith(color: AppColors.danger)),
              ),

            section(l10n.sectionPhoto),
            _PhotoSection(
              original: widget.original,
              newPhoto: _newPhoto,
              removeOld: _removeOldPhoto,
              preparing: _preparingPhoto,
              enabled: !_saving,
              onPick: _pickPhoto,
              onRemove: _removePhoto,
              onKeep: () => setState(() => _removeOldPhoto = false),
            ),

            section(l10n.fieldNotes),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 4,
              maxLength: DonationLimits.notesMax,
              decoration: InputDecoration(hintText: l10n.notesPlaceholder),
              validator: (v) => (v ?? '').trim().length > DonationLimits.notesMax ? l10n.notesMax : null,
            ),

            const SizedBox(height: 20),
            if (_error != null) ...[FormMessage(_error!), const SizedBox(height: 12)],
            if (_uploadProgress != null) ...[
              LinearProgressIndicator(value: _uploadProgress, minHeight: 6, borderRadius: BorderRadius.circular(3)),
              const SizedBox(height: 6),
              Text(l10n.uploadingPhoto((_uploadProgress! * 100).round()), style: text.bodySmall),
              const SizedBox(height: 12),
            ],
            BusyButton(
              label: _editing ? l10n.saveChanges : l10n.publishDonation,
              busy: _saving,
              onPressed: _preparingPhoto ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

/// The photo part of the form: preview, camera / gallery, replace / remove.
class _PhotoSection extends StatelessWidget {
  const _PhotoSection({
    required this.original,
    required this.newPhoto,
    required this.removeOld,
    required this.preparing,
    required this.enabled,
    required this.onPick,
    required this.onRemove,
    required this.onKeep,
  });

  final Donation? original;
  final Uint8List? newPhoto;
  final bool removeOld;
  final bool preparing;
  final bool enabled;
  final ValueChanged<ImageSource> onPick;
  final VoidCallback onRemove;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final hasOld = (original?.hasPhoto ?? false) && !removeOld;
    final hasAny = newPhoto != null || hasOld;

    Widget preview;
    if (preparing) {
      preview = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 8),
          Text(l10n.preparingPhoto, style: text.bodySmall),
        ],
      );
      preview = Center(child: preview);
    } else if (newPhoto != null) {
      preview = Image.memory(newPhoto!, fit: BoxFit.cover);
    } else if (hasOld) {
      preview = DonationImage(donation: original!);
    } else {
      preview = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_a_photo_outlined, size: 36, color: AppColors.subtle),
            const SizedBox(height: 6),
            Text(removeOld ? l10n.photoWillBeRemoved : l10n.noPhoto, style: text.bodySmall),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Container(height: 180, color: AppColors.surface, child: preview),
        ),
        const SizedBox(height: 6),
        Text(l10n.photoHint, style: text.bodySmall!.copyWith(color: AppColors.muted)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: enabled && !preparing ? () => onPick(ImageSource.camera) : null,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(l10n.takePhoto),
            ),
            OutlinedButton.icon(
              onPressed: enabled && !preparing ? () => onPick(ImageSource.gallery) : null,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(hasAny ? l10n.replacePhoto : l10n.chooseFromGallery),
            ),
            if (hasAny)
              TextButton.icon(
                onPressed: enabled ? onRemove : null,
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.removePhoto),
              ),
            if (removeOld && newPhoto == null)
              TextButton(onPressed: enabled ? onKeep : null, child: Text(l10n.keepPhoto)),
          ],
        ),
      ],
    );
  }
}
