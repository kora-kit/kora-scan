import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/text/presentation/text_status_controller.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class TextExportChoices extends ConsumerWidget {
  const new({
    required this.documentId,
    required this.kind,
    required this.withImages,
    required this.onKind,
    required this.onWithImages,
    super.key,
  });

  final String documentId;
  final TextFileKind kind;
  final bool withImages;
  final ValueChanged<TextFileKind> onKind;
  final ValueChanged<bool> onWithImages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final unread = switch (ref.watch(textStatusProvider(documentId))) {
      AsyncData(value: Ok(:final value)) =>
        value.summary.total - value.summary.done,
      _ => 0,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickSegmentedChoice<TextFileKind>(
          segments: [
            BrickSegment(
              value: TextFileKind.plain,
              label: l10n.exportTextPlain,
            ),
            BrickSegment(value: TextFileKind.word, label: l10n.exportTextWord),
          ],
          selected: kind,
          onChanged: onKind,
        ),
        if (kind == TextFileKind.word) ...[
          SizedBox(height: spacing.sm),
          BrickSwitchItem(
            title: l10n.exportTextWithImages,
            icon: Icons.image_outlined,
            value: withImages,
            onChanged: onWithImages,
          ),
        ],
        if (unread > 0) ...[
          SizedBox(height: spacing.md),
          BrickStatusBanner(
            message: l10n.exportTextUnread(unread),
            tone: BrickTone.warning,
            icon: Icons.warning_amber_outlined,
          ),
        ],
      ],
    );
  }
}
