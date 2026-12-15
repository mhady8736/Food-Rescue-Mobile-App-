import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Chooses the color and the icon of a [FormMessage].
enum FormMessageTone { error, success, info }

/// A rounded message box above or below a form (an error, or "we sent you a link").
class FormMessage extends StatelessWidget {
  const FormMessage(this.text, {super.key, this.tone = FormMessageTone.error});

  final String text;
  final FormMessageTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, icon) = switch (tone) {
      FormMessageTone.error => (const Color(0x1493000A), AppColors.danger, Icons.error_outline),
      FormMessageTone.success => (const Color(0x66C6F0DA), AppColors.mintInk, Icons.check_circle_outline),
      FormMessageTone.info => (AppColors.surface, AppColors.forest, Icons.info_outline),
    };

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: foreground, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
