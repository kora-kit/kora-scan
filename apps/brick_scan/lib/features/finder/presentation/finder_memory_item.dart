import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/finder/data/finder_providers.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FinderMemoryItem extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<FinderMemoryItem> createState() => _FinderMemoryItemState();
}

class _FinderMemoryItemState extends ConsumerState<FinderMemoryItem> {
  int? _forgotten;

  Future<void> _forget() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await BrickConfirmSheet.show(
      context: context,
      title: l10n.finderForgetTitle,
      message: l10n.finderForgetMessage,
      confirmLabel: l10n.finderForgetConfirm,
      cancelLabel: l10n.finderForgetCancel,
      destructive: false,
    );
    if (!confirmed) return;
    final cleared = await ref.read(finderRepositoryProvider).forget();
    if (!mounted) return;
    if (cleared case Ok(:final value)) setState(() => _forgotten = value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final forgotten = _forgotten;
    return BrickListItem(
      icon: Icons.image_search_outlined,
      title: l10n.finderForgetTitle,
      subtitle: forgotten == null
          ? l10n.finderForgetHint
          : l10n.finderForgotten(forgotten),
      onTap: _forget,
    );
  }
}
