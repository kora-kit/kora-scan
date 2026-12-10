import 'package:brick_scan/features/library/presentation/drop_zones.dart';
import 'package:brick_scan/features/library/presentation/library_drag.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:material_ui/material_ui.dart';

class LibraryDropBar extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Zone(
              target: const DropTarget.newFolder(),
              icon: Icons.create_new_folder_outlined,
              overIcon: Icons.create_new_folder_rounded,
              label: l10n.libraryDropNewFolder,
              overLabel: l10n.libraryDropReleaseNewFolder,
            ),
          ),
          SizedBox(width: context.brick.spacing.sm),
          Expanded(
            child: _Zone(
              target: const DropTarget.bin(),
              icon: Icons.delete_outline_rounded,
              overIcon: Icons.delete_rounded,
              label: l10n.libraryDropDelete,
              overLabel: l10n.libraryDropReleaseDelete,
              danger: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _Zone extends StatelessWidget {
  const new({
    required this.target,
    required this.icon,
    required this.overIcon,
    required this.label,
    required this.overLabel,
    this.danger = false,
  });

  final DropTarget target;
  final IconData icon;
  final IconData overIcon;
  final String label;
  final String overLabel;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    final ink = danger ? tokens.colors.danger : null;
    return LibraryDropZone(
      target: target,
      builder: (context, over) => Semantics(
        label: over ? overLabel : label,
        excludeSemantics: true,
        child: BrickCard(
          tone: over ? BrickCardTone.tinted : BrickCardTone.sunken,
          padding: EdgeInsets.all(tokens.spacing.sm),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(over ? overIcon : icon, color: ink),
              SizedBox(height: tokens.spacing.xs),
              Text(
                over ? overLabel : label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style:
                    (over
                            ? tokens.typography.label
                            : tokens.typography.footnote)
                        .copyWith(color: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
