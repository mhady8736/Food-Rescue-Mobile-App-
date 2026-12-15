import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/reservation.dart';

/// How a timeline step is drawn.
enum StepState { done, current, todo, cancelled }

/// One point on the timeline.
class TimelineStep {
  const TimelineStep(this.label, this.state, [this.time]);

  final String label;
  final StepState state;
  final DateTime? time;
}

/// Pending → Confirmed → Picked up, or the steps reached before it was Cancelled.
@visibleForTesting
List<TimelineStep> timelineSteps(Reservation r, AppLocalizations l10n) => switch (r.status) {
  ReservationStatus.pending => [
    TimelineStep(l10n.stepReserved, StepState.done, r.reservedAt),
    TimelineStep(l10n.stepConfirmed, StepState.current),
    TimelineStep(l10n.stepPickedUp, StepState.todo),
  ],
  ReservationStatus.confirmed => [
    TimelineStep(l10n.stepReserved, StepState.done, r.reservedAt),
    TimelineStep(l10n.stepConfirmed, StepState.done, r.confirmedAt),
    TimelineStep(l10n.stepPickedUp, StepState.current),
  ],
  ReservationStatus.completed => [
    TimelineStep(l10n.stepReserved, StepState.done, r.reservedAt),
    TimelineStep(l10n.stepConfirmed, StepState.done, r.confirmedAt),
    TimelineStep(l10n.stepPickedUp, StepState.done, r.completedAt),
  ],
  ReservationStatus.cancelled => [
    TimelineStep(l10n.stepReserved, StepState.done, r.reservedAt),
    if (r.confirmedAt != null) TimelineStep(l10n.stepConfirmed, StepState.done, r.confirmedAt),
    TimelineStep(l10n.stepCancelled, StepState.cancelled, r.cancelledAt),
  ],
};

/// A small horizontal timeline. Follows the reading direction, so it flips in Arabic.
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = timelineSteps(reservation, l10n);
    return Semantics(
      label: l10n.progressTitle,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < steps.length; i++)
            Expanded(
              child: _StepView(
                step: steps[i],
                lineBefore: i > 0,
                lineAfter: i < steps.length - 1,
                lineAfterDone: i < steps.length - 1 && steps[i + 1].state != StepState.todo,
                lineBeforeDone: steps[i].state != StepState.todo,
              ),
            ),
        ],
      ),
    );
  }
}

/// One dot with its label and time.
class _StepView extends StatelessWidget {
  const _StepView({
    required this.step,
    required this.lineBefore,
    required this.lineAfter,
    required this.lineBeforeDone,
    required this.lineAfterDone,
  });

  final TimelineStep step;
  final bool lineBefore, lineAfter, lineBeforeDone, lineAfterDone;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget line(bool show, bool done) => Expanded(
      child: Container(height: 2, color: !show ? Colors.transparent : (done ? AppColors.secondary : AppColors.line)),
    );

    final (Color fill, Color border, IconData? icon) = switch (step.state) {
      StepState.done => (AppColors.secondary, AppColors.secondary, Icons.check),
      StepState.current => (AppColors.accentSoft, AppColors.accent, null),
      StepState.todo => (AppColors.white, AppColors.line, null),
      StepState.cancelled => (AppColors.danger, AppColors.danger, Icons.close),
    };
    final time = step.time;

    return Column(
      children: [
        Row(
          children: [
            line(lineBefore, lineBeforeDone),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: Border.all(color: border, width: 2),
              ),
              child: icon == null ? null : Icon(icon, size: 14, color: AppColors.white),
            ),
            line(lineAfter, lineAfterDone),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          step.label,
          textAlign: TextAlign.center,
          style: text.labelMedium!.copyWith(
            color: switch (step.state) {
              StepState.todo => AppColors.subtle,
              StepState.cancelled => AppColors.danger,
              _ => AppColors.ink,
            },
            fontWeight: step.state == StepState.current ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        if (time != null)
          Text(
            DateFormat('d MMM, h:mm a', Localizations.localeOf(context).languageCode).format(time.toLocal()),
            textAlign: TextAlign.center,
            style: text.labelSmall!.copyWith(color: AppColors.muted),
          ),
      ],
    );
  }
}
