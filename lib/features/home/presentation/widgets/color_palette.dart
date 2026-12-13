import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_card.dart';

/// Grid of small color boxes with their names and hex codes.
class ColorPalette extends StatelessWidget {
  const ColorPalette({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final swatches = [
      (l10n.colorPrimary, AppColors.primary, '#012D1D'),
      (l10n.colorForest, AppColors.forest, '#1A4331'),
      (l10n.colorAccent, AppColors.accent, '#FDAC6A'),
      (l10n.colorMint, AppColors.mint, '#C6F0DA'),
      (l10n.colorCream, AppColors.cream, '#F9FAF5'),
      (l10n.colorSurface, AppColors.surface, '#F3F4EF'),
      (l10n.colorDanger, AppColors.danger, '#93000A'),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.3,
      children: [
        for (final (name, color, hex) in swatches) _Swatch(name: name, color: color, hex: hex),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color, required this.hex});

  final String name;
  final Color color;
  final String hex;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              // Light colors get a thin border so they don't disappear on white.
              border: Border.all(color: AppColors.line),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: text.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                // Hex codes always read left to right, even in Arabic.
                Text(
                  hex,
                  style: text.bodySmall!.copyWith(color: AppColors.subtle),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
