import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class ExportValueRow extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.icon,
    this.hue = BrickHue.slate,
    this.onTap,
    this.removeLabel,
    this.onRemove,
    super.key,
  });

  final String title;
  final String value;
  final IconData icon;
  final BrickHue hue;
  final VoidCallback? onTap;
  final String? removeLabel;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final removeLabel = this.removeLabel;
    return BrickListItem(
      title: title,
      value: value,
      icon: icon,
      hue: hue,
      onTap: onTap,
      trailing: removeLabel == null
          ? null
          : BrickIconButton(
              icon: Icons.close_rounded,
              label: removeLabel,
              onPressed: onRemove,
            ),
    );
  }
}
