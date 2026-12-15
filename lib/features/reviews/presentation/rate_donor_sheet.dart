import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/busy_button.dart';
import '../../../shared/widgets/form_message.dart';
import '../../../shared/widgets/star_rating.dart';
import '../../auth/application/session.dart';
import '../../reservations/domain/reservation.dart';
import '../data/review_repository.dart';
import '../domain/review.dart';

/// Opens "Rate {donor}": 1-5 stars and an optional comment (up to 300 characters).
Future<void> showRateDonorSheet(BuildContext context, Reservation reservation) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _RateDonorSheet(reservation: reservation),
);

/// Stars and an optional comment. A review is final, so nothing is sent before "Send".
class _RateDonorSheet extends ConsumerStatefulWidget {
  const _RateDonorSheet({required this.reservation});

  final Reservation reservation;

  @override
  ConsumerState<_RateDonorSheet> createState() => _RateDonorSheetState();
}

class _RateDonorSheetState extends ConsumerState<_RateDonorSheet> {
  final _comment = TextEditingController();
  int _stars = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    if (_stars == 0) {
      setState(() => _error = l10n.chooseStars);
      return;
    }
    final me = ref.read(sessionProvider).user;
    if (me == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(reviewRepositoryProvider)
          .rate(reservation: widget.reservation, uid: me.uid, name: me.name, rating: _stars, comment: _comment.text);
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.ratingSaved)));
    } catch (e) {
      if (mounted) setState(() => _error = friendlyError(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final r = widget.reservation;

    return Padding(
      // Keep the comment field above the keyboard.
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.rateTitle(r.donorName), style: text.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(
              l10n.rateText,
              style: text.bodyMedium!.copyWith(color: AppColors.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            StarPicker(value: _stars, onChanged: (v) => setState(() => _stars = v)),
            if (_stars > 0) Text(l10n.starsCount(_stars), style: text.labelLarge, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextField(
              controller: _comment,
              maxLength: ReviewLimits.commentMax,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.commentOptional, alignLabelWithHint: true),
            ),
            if (_error != null) ...[const SizedBox(height: 8), FormMessage(_error!)],
            const SizedBox(height: 12),
            BusyButton(busy: _busy, onPressed: _send, label: l10n.sendRating),
          ],
        ),
      ),
    );
  }
}
