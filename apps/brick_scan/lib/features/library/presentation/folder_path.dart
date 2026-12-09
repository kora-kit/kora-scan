import 'package:brick_scan/features/library/domain/library_scope.dart';
import 'package:brick_scan/features/library/presentation/library_controllers.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FolderPath extends ConsumerWidget {
  const new({required this.folder, super.key});

  final ScanFolder folder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ancestors = ref.watch(folderTreeProvider).path(folder)..removeLast();
    if (ancestors.isEmpty) return const SizedBox.shrink();
    final tokens = context.brick;
    return Semantics(
      label: l10n.libraryFolderPath,
      container: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final step in ancestors) ...[
              Semantics(
                label: l10n.libraryOpenFolder(step.name),
                button: true,
                excludeSemantics: true,
                child: BrickButton(
                  label: step.name,
                  variant: BrickButtonVariant.quiet,
                  size: BrickButtonSize.small,
                  onPressed: () =>
                      ref.read(libraryScopeChoiceProvider.notifier).scope =
                          LibraryScope.folder(step.id),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: tokens.spacing.md,
                color: tokens.colors.muted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
