import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class PageSwitcher extends StatelessWidget {
  const new({
    required this.pageIndex,
    required this.pageCount,
    required this.onShow,
    super.key,
  });

  final int pageIndex;
  final int pageCount;
  final ValueChanged<int> onShow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        BrickButton(
          label: l10n.signPreviousPage,
          icon: Icons.chevron_left,
          variant: BrickButtonVariant.quiet,
          onPressed: pageIndex > 0 ? () => onShow(pageIndex - 1) : null,
        ),
        Expanded(
          child: Text(
            l10n.signPageOf(pageIndex + 1, pageCount),
            textAlign: TextAlign.center,
            style: context.brick.typography.label,
          ),
        ),
        BrickButton(
          label: l10n.signNextPage,
          icon: Icons.chevron_right,
          variant: BrickButtonVariant.quiet,
          onPressed: pageIndex < pageCount - 1
              ? () => onShow(pageIndex + 1)
              : null,
        ),
      ],
    );
  }
}
