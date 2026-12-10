import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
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
        KoraButton(
          label: l10n.signPreviousPage,
          icon: Icons.chevron_left,
          variant: KoraButtonVariant.quiet,
          onPressed: pageIndex > 0 ? () => onShow(pageIndex - 1) : null,
        ),
        Expanded(
          child: Text(
            l10n.signPageOf(pageIndex + 1, pageCount),
            textAlign: TextAlign.center,
            style: context.kora.typography.label,
          ),
        ),
        KoraButton(
          label: l10n.signNextPage,
          icon: Icons.chevron_right,
          variant: KoraButtonVariant.quiet,
          onPressed: pageIndex < pageCount - 1
              ? () => onShow(pageIndex + 1)
              : null,
        ),
      ],
    );
  }
}
