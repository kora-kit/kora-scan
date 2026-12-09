import 'package:brick_scan/features/combine/presentation/page_strip.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/presentation/page_thumb.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ExportWatermarkSheet extends StatefulWidget {
  const new({required this.documentId, required this.initial, super.key});

  final String documentId;
  final String initial;

  static Future<String?> show(
    BuildContext context, {
    required String documentId,
    required String initial,
  }) => BrickBottomSheet.show<String>(
    context: context,
    title: AppLocalizations.of(context).exportWatermarkRow,
    builder: (_) =>
        ExportWatermarkSheet(documentId: documentId, initial: initial),
  );

  @override
  State<ExportWatermarkSheet> createState() => _ExportWatermarkSheetState();
}

class _ExportWatermarkSheetState extends State<ExportWatermarkSheet> {
  late final _field = TextEditingController(text: widget.initial);

  String get _text => _field.text.trim();

  int get _left => maxWatermarkCharacters - _text.characters.length;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _done() {
    if (_text.isNotEmpty && _left >= 0) Navigator.of(context).pop(_text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.brick.spacing;
    final left = _left;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrickInput(
          label: l10n.exportWatermark,
          hint: l10n.exportWatermarkHint,
          controller: _field,
          textInputAction: TextInputAction.done,
          errorText: left < 0 ? l10n.exportWatermarkTooLong : null,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _done(),
        ),
        SizedBox(height: spacing.xs),
        Text(
          l10n.exportWatermarkLeft(left < 0 ? 0 : left),
          style: context.brick.typography.footnote,
        ),
        SizedBox(height: spacing.md),
        _Preview(documentId: widget.documentId, text: _text),
        SizedBox(height: spacing.lg),
        BrickButton(
          label: l10n.exportDone,
          expand: true,
          onPressed: _text.isEmpty || left < 0 ? null : _done,
        ),
        SizedBox(height: spacing.sm),
        BrickButton(
          label: l10n.exportPasswordCancel,
          variant: BrickButtonVariant.quiet,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _Preview extends ConsumerWidget {
  const new({required this.documentId, required this.text});

  final String documentId;
  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pages = watchPages(ref, documentId);
    final tokens = context.brick;
    return SizedBox(
      height: tokens.spacing.gridTile * 3,
      child: PageView(
        children: [
          for (final (index, page) in pages.indexed)
            Semantics(
              label: l10n.exportWatermarkPreview(index + 1),
              image: true,
              excludeSemantics: true,
              child: Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PageThumb(pageId: page.id, label: ''),
                    if (text.isNotEmpty) _DrawnMark(text: text),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DrawnMark extends StatelessWidget {
  const new({required this.text});

  static const _turn = -0.12;

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.brick;
    return Positioned.fill(
      child: IgnorePointer(
        child: RotationTransition(
          turns: const AlwaysStoppedAnimation(_turn),
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(tokens.spacing.md),
              child: FittedBox(
                child: Opacity(
                  opacity: tokens.motion.pressOpacity,
                  child: Text(
                    text,
                    style: tokens.typography.heading.copyWith(
                      color: tokens.colors.muted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
