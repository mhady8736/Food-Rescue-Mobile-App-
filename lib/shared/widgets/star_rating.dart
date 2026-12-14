import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';

/// Five stars showing an average (half stars too), e.g. 4.5. Read out as "4.5 of 5 stars".
class Stars extends StatelessWidget {
  const Stars({super.key, required this.value, this.size = 18});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.starsOutOf5(value.toStringAsFixed(1)),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              value >= i
                  ? Icons.star_rounded
                  : value >= i - 0.5
                  ? Icons.star_half_rounded
                  : Icons.star_outline_rounded,
              size: size,
              color: AppColors.accentInk,
            ),
        ],
      ),
    );
  }
}

/// Tap a star to choose 1 to 5 (the rating form). Each star is its own button for
/// screen readers ("3 stars").
class StarPicker extends StatelessWidget {
  const StarPicker({super.key, required this.value, required this.onChanged, this.size = 40});

  final int value;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            tooltip: l10n.starsCount(i),
            isSelected: value == i,
            iconSize: size,
            onPressed: () => onChanged(i),
            icon: Icon(
              value >= i ? Icons.star_rounded : Icons.star_outline_rounded,
              color: value >= i ? AppColors.accentInk : AppColors.subtle,
            ),
          ),
      ],
    );
  }
}
