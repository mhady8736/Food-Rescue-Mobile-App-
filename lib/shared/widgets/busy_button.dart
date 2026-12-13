import 'package:material_ui/material_ui.dart';

/// A full-width filled button that shows a spinner and ignores taps while [busy].
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.style,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final ButtonStyle? style;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final child = busy
        ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
        : Text(label);

    return SizedBox(
      width: double.infinity,
      child: icon == null || busy
          ? FilledButton(onPressed: busy ? null : onPressed, style: style, child: child)
          : FilledButton.icon(onPressed: onPressed, style: style, icon: icon, label: child),
    );
  }
}
