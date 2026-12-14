import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/error_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/donation_repository.dart';
import '../../data/photo_storage.dart';
import '../../domain/donation.dart';

/// Asks "Delete this donation?", deletes the document, then its photo.
/// Returns true when it was deleted.
Future<bool> confirmAndDeleteDonation(BuildContext context, WidgetRef ref, Donation donation) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);

  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.delete_outline, color: AppColors.danger),
      content: Text(l10n.deleteConfirm),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.delete),
        ),
      ],
    ),
  );
  if (ok != true) return false;

  try {
    await ref.read(donationRepositoryProvider).delete(donation.id, donation.foodType);
    // The document is gone, so nothing points to the photo any more.
    await ref.read(photoStorageProvider).deleteQuietly(donation.imagePath);
    messenger.showSnackBar(SnackBar(content: Text(l10n.donationDeleted)));
    return true;
  } catch (e) {
    debugPrint('[Donation] delete failed: $e');
    messenger.showSnackBar(SnackBar(content: Text(friendlyError(l10n, e))));
    return false;
  }
}
