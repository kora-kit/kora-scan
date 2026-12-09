import 'package:brick_scan/features/document_view/presentation/document_undo.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class UndoBar extends ConsumerWidget {
  const new({required this.documentId, super.key});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offer = ref.watch(documentUndoProvider(documentId));
    if (offer == null) return const SizedBox.shrink();
    return BrickStatusBanner(
      message: offer.message,
      icon: Icons.history_rounded,
      action: BrickButton(
        label: AppLocalizations.of(context).documentUndo,
        variant: BrickButtonVariant.quiet,
        size: BrickButtonSize.small,
        onPressed: () =>
            ref.read(documentUndoProvider(documentId).notifier).undo(),
      ),
    );
  }
}
