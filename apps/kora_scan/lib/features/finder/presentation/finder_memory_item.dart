import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/finder/data/finder_providers.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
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
    final confirmed = await KoraConfirmSheet.show(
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
    return KoraListItem(
      icon: Icons.image_search_outlined,
      title: l10n.finderForgetTitle,
      subtitle: forgotten == null
          ? l10n.finderForgetHint
          : l10n.finderForgotten(forgotten),
      onTap: _forget,
    );
  }
}
