import 'package:kora_scan/features/vault/domain/scan_folder.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

typedef MoveTarget = ({String? id, String name});

class MoveTargetRow extends StatelessWidget {
  const new({
    required this.target,
    required this.icon,
    required this.detail,
    required this.current,
    required this.onChoose,
    this.blockedReason,
    this.onEnter,
    super.key,
  });

  final MoveTarget target;
  final IconData icon;
  final String detail;
  final bool current;
  final String? blockedReason;
  final VoidCallback? onEnter;
  final ValueChanged<MoveTarget> onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final blocked = blockedReason;
    final enter = blocked == null ? onEnter : null;
    return KoraListItem(
      title: target.name,
      subtitle: switch ((current, blocked)) {
        (_, final reason?) => reason,
        (true, null) => l10n.libraryDetailPair(
          l10n.libraryCurrentFolder,
          detail,
        ),
        (false, null) => detail,
      },
      icon: icon,
      muted: current || blocked != null,
      showChevron: false,
      trailing: enter == null
          ? null
          : KoraIconButton(
              icon: Icons.chevron_right_rounded,
              label: l10n.libraryShowInside(target.name),
              onPressed: enter,
            ),
      onTap: current || blocked != null ? null : () => onChoose(target),
    );
  }
}

class MoveHereRow extends StatelessWidget {
  const new({
    required this.folder,
    required this.parentName,
    required this.current,
    required this.blocked,
    required this.onUp,
    required this.onChoose,
    super.key,
  });

  final ScanFolder folder;
  final String parentName;
  final bool current;
  final bool blocked;
  final VoidCallback onUp;
  final ValueChanged<MoveTarget> onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return KoraListItem(
      title: folder.name,
      subtitle: parentName,
      icon: Icons.folder_open_outlined,
      showChevron: false,
      trailing: Wrap(
        spacing: context.kora.spacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          KoraIconButton(
            icon: Icons.arrow_upward_rounded,
            label: l10n.libraryOpenFolder(parentName),
            onPressed: onUp,
          ),
          KoraButton(
            label: l10n.libraryMoveHere,
            size: KoraButtonSize.small,
            onPressed: current || blocked
                ? null
                : () => onChoose((id: folder.id, name: folder.name)),
          ),
        ],
      ),
    );
  }
}
