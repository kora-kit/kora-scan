import 'package:brick_scan/features/library/presentation/drop_zones.dart';
import 'package:brick_scan/features/library/presentation/library_drag.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DropPills extends StatelessWidget {
  const new({required this.folders, super.key});

  final List<ScanFolder> folders;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: spacing.md),
      child: _Strip(
        child: Row(
          children: [
            BrickCapsule(
              label: l10n.libraryAll,
              icon: Icons.layers_outlined,
              enabled: false,
            ),
            if (folders.isNotEmpty) ...[
              SizedBox(width: spacing.sm),
              _DropPill(
                target: DropInFolder(null, l10n.libraryNoFolder),
                icon: Icons.inbox_outlined,
              ),
            ],
            for (final folder in folders) ...[
              SizedBox(width: spacing.sm),
              _DropPill(
                target: DropInFolder(folder.id, folder.name),
                icon: Icons.folder_outlined,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Strip extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  DropZones? _zones;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _zones = DropZoneScope.maybeOf(context);
    _zones?.strip = Scrollable.maybeOf(context);
  }

  @override
  void dispose() {
    _zones?.strip = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _DropPill extends ConsumerWidget {
  const new({required this.target, required this.icon});

  final DropInFolder target;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final accepts = ref.watch(
      libraryDragProvider.select((drag) => drag?.accepts(target) ?? false),
    );
    return LibraryDropZone(
      target: target,
      builder: (context, over) => Semantics(
        label: over ? l10n.libraryDropReleaseFolder(target.name) : target.name,
        excludeSemantics: true,
        child: BrickCapsule(
          label: target.name,
          icon: over ? Icons.drive_file_move_rounded : icon,
          selected: over,
          enabled: accepts,
        ),
      ),
    );
  }
}
