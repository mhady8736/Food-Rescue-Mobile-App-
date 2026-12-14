import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../donation_labels.dart';

/// A form field that opens the date picker, then the time picker.
class DateTimeField extends FormField<DateTime> {
  DateTimeField({
    super.key,
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime> onChanged,
    super.validator,
  }) : super(
         initialValue: value,
         builder: (field) {
           final context = field.context;
           final l10n = context.l10n;
           final current = field.value;

           Future<void> pick() async {
             final now = DateTime.now();
             final start = current ?? now;
             final date = await showDatePicker(
               context: context,
               initialDate: start.isBefore(now) ? now : start,
               firstDate: DateTime(now.year, now.month, now.day),
               lastDate: now.add(const Duration(days: 60)),
             );
             if (date == null || !context.mounted) return;
             final time = await showTimePicker(
               context: context,
               initialTime: TimeOfDay.fromDateTime(start),
             );
             if (time == null) return;
             final picked = DateTime(date.year, date.month, date.day, time.hour, time.minute);
             field.didChange(picked);
             onChanged(picked);
           }

           return InkWell(
             onTap: pick,
             borderRadius: BorderRadius.circular(16),
             child: InputDecorator(
               decoration: InputDecoration(
                 labelText: label,
                 errorText: field.errorText,
                 suffixIcon: const Icon(Icons.event),
               ),
               isEmpty: false,
               child: Text(current == null ? l10n.chooseDateTime : l10n.dateTime(current)),
             ),
           );
         },
       );
}
