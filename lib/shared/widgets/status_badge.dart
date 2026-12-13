import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// The three badge colors from the design system.
enum BadgeTone {
  /// Mint: available, verified.
  success(Color(0x66C6F0DA), AppColors.mintInk, Color(0xCCC6F0DA)),

  /// Amber: reserved, needs attention.
  warning(Color(0x26FDAC6A), AppColors.accentInk, Color(0x66FDAC6A)),

  /// Red: expired, critical.
  danger(Color(0x1493000A), AppColors.danger, Color(0x4093000A));

  const BadgeTone(this.background, this.foreground, this.border);

  final Color background;
  final Color foreground;
  final Color border;
}

/// Small pill label, e.g. "Available" or "Reserved".
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, this.tone = BadgeTone.success});

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: ShapeDecoration(
        color: tone.background,
        shape: StadiumBorder(side: BorderSide(color: tone.border)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: tone.foreground, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium!.copyWith(
              color: tone.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
