import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';

/// The leaf logo, optionally followed by the app name.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40, this.showName = true, this.nameColor = AppColors.primary});

  final double size;
  final bool showName;

  /// White on dark photos (the welcome hero).
  final Color nameColor;

  @override
  Widget build(BuildContext context) {
    final logo = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(size * 0.3)),
      child: Icon(Icons.eco_outlined, color: AppColors.mint, size: size * 0.55),
    );
    if (!showName) return logo;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        const SizedBox(width: 10),
        Text(context.l10n.appName, style: Theme.of(context).textTheme.titleLarge!.copyWith(color: nameColor)),
      ],
    );
  }
}
