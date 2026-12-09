import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/library/domain/folder_name.dart';
import 'package:brick_scan/features/library/presentation/library_notice.dart';
import 'package:brick_scan/features/vault/domain/scan_folder.dart';
import 'package:brick_scan/features/vault/domain/vault_failure.dart';
import 'package:brick_scan/features/vault/presentation/vault_controller.dart';
import 'package:brick_scan/features/vault/presentation/vault_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FolderNameSheet extends ConsumerStatefulWidget {
  const new({this.folder, this.parent, super.key});

  final ScanFolder? folder;
  final ScanFolder? parent;

  static Future<ScanFolder?> showCreate(
    BuildContext context, {
    ScanFolder? parent,
  }) => BrickBottomSheet.show<ScanFolder>(
    context: context,
    title: switch (parent) {
      null => AppLocalizations.of(context).libraryNewFolder,
      final parent => AppLocalizations.of(
        context,
      ).libraryNewFolderInside(parent.name),
    },
    builder: (_) => FolderNameSheet(parent: parent),
  );

  static Future<ScanFolder?> showRename(
    BuildContext context,
    ScanFolder folder,
  ) => BrickBottomSheet.show<ScanFolder>(
    context: context,
    title: AppLocalizations.of(context).libraryRenameFolder,
    builder: (_) => FolderNameSheet(folder: folder),
  );

  @override
  ConsumerState<FolderNameSheet> createState() => _FolderNameSheetState();
}

class _FolderNameSheetState extends ConsumerState<FolderNameSheet> {
  late final _name = TextEditingController(text: widget.folder?.name)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.folder?.name.length ?? 0,
    );
  VaultFailure? _failure;
  bool _saving = false;
  bool _touched = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  List<ScanFolder> get _folders => switch (ref.read(vaultControllerProvider)) {
    AsyncData(value: Ok(:final value)) => value,
    _ => const [],
  };

  FolderNameProblem? get _problem => folderNameProblem(
    _name.text,
    _folders,
    exceptId: widget.folder?.id,
    parentId: widget.folder?.parentId ?? widget.parent?.id,
  );

  Future<void> _submit() async {
    if (_problem != null) {
      setState(() => _touched = true);
      return;
    }
    setState(() => _saving = true);
    final controller = ref.read(vaultControllerProvider.notifier);
    final folder = widget.folder;
    final result = folder == null
        ? await controller.createFolder(_name.text, parentId: widget.parent?.id)
        : await controller.renameFolder(folder.id, _name.text);
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        ref.read(libraryNoticeBoardProvider.notifier).notice = folder == null
            ? NoticeFolderCreated(value.name)
            : NoticeFolderRenamed(value.name);
        Navigator.of(context).pop(value);
      case Err(:final failure):
        setState(() {
          _failure = failure;
          _saving = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final problem = _touched ? _problem : null;
    final failure = _failure;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickInput(
          label: l10n.libraryFolderName,
          controller: _name,
          autofocus: true,
          errorText: switch (problem) {
            FolderNameProblem.empty => l10n.libraryNameEmpty,
            FolderNameProblem.tooLong => l10n.libraryNameTooLong(
              maxFolderNameLength,
            ),
            FolderNameProblem.taken => l10n.libraryNameTaken,
            null => failure == null ? null : l10n.vaultFailure(failure),
          },
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {
            _touched = true;
            _failure = null;
          }),
          onSubmitted: (_) => _submit(),
        ),
        SizedBox(height: spacing.md),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            BrickButton(
              label: l10n.libraryCancel,
              variant: BrickButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
            BrickButton(
              label: widget.folder == null
                  ? l10n.libraryCreateFolder
                  : l10n.librarySaveName,
              loading: _saving,
              onPressed: _problem == null ? _submit : null,
            ),
          ],
        ),
      ],
    );
  }
}
