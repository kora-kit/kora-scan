import 'dart:async';

import 'package:brick_scan/features/documents/domain/scan_document.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/export/domain/export_password.dart';
import 'package:brick_scan/features/export/domain/export_request.dart';
import 'package:brick_scan/features/export/domain/size_limit.dart';
import 'package:brick_scan/features/export/presentation/export_choices.dart';
import 'package:brick_scan/features/export/presentation/export_controller.dart';
import 'package:brick_scan/features/export/presentation/export_failure_text.dart';
import 'package:brick_scan/features/export/presentation/password_choice.dart';
import 'package:brick_scan/features/export/presentation/text_export_choices.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ExportSheet extends ConsumerStatefulWidget {
  const new({required this.document, super.key});

  final ScanDocument document;

  static Future<void> show(BuildContext context, ScanDocument document) =>
      BrickBottomSheet.show<void>(
        context: context,
        title: AppLocalizations.of(context).exportTitle,
        builder: (_) => ExportSheet(document: document),
      );

  @override
  ConsumerState<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<ExportSheet> {
  ExportKind _kind = ExportKind.pdf;
  ExportPaper? _paper;
  ImageFileFormat _format = ImageFileFormat.jpeg;
  SizeLimit _limit = const NoSizeLimit();
  String _watermark = '';
  TextFileKind _textKind = TextFileKind.plain;
  bool _withImages = false;
  bool _protect = false;
  bool _markings = true;
  String _password = '';
  String _repeat = '';
  bool _repeatTouched = false;

  PasswordProblem? get _passwordProblem =>
      _protect ? passwordProblem(_password, _repeat) : null;

  bool get _watermarkTooLong =>
      _watermark.trim().characters.length > PdfExport.maxWatermarkCharacters;

  bool get _blocked =>
      _kind == ExportKind.pdf &&
      (_limit is UnreadableSizeLimit ||
          _limit is TooSmallSizeLimit ||
          _watermarkTooLong ||
          _passwordProblem != null);

  ExportPaper get _chosenPaper =>
      _paper ??
      ExportPaper.defaultFor(Localizations.localeOf(context).countryCode);

  ExportRequest get _request => switch (_kind) {
    ExportKind.pdf => PdfExport(
      _chosenPaper,
      targetBytes: switch (_limit) {
        SizeLimitBytes(:final bytes) => bytes,
        _ => null,
      },
      password: _protect ? _password : null,
      watermark: _watermark.trim().isEmpty ? null : _watermark.trim(),
      markings: _markings,
    ),
    ExportKind.images => ImagesExport(_format),
    ExportKind.text => TextExport(
      _textKind,
      pageMarker: AppLocalizations.of(context).exportTextPageMarker('{page}'),
      withImages: _withImages,
    ),
  };

  Future<void> _offerSmallest(ExportState export) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(
      exportControllerProvider(widget.document.id).notifier,
    );
    final keep = await BrickConfirmSheet.show(
      context: context,
      title: l10n.exportOverTargetTitle,
      message: l10n.exportOverTargetMessage(
        (export.targetBytes ?? 0) / bytesPerMegabyte,
        (export.smallestBytes ?? 0) / bytesPerMegabyte,
      ),
      confirmLabel: l10n.exportOverTargetShare,
      cancelLabel: l10n.exportOverTargetCancel,
      destructive: false,
    );
    await (keep ? controller.shareSmallest() : controller.dropSmallest());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = exportControllerProvider(widget.document.id);
    ref.listen(provider, (previous, next) {
      if (next.phase == ExportPhase.done) Navigator.of(context).pop();
      if (next.phase == ExportPhase.overTarget &&
          previous?.phase != ExportPhase.overTarget) {
        unawaited(_offerSmallest(next));
      }
    });
    final export = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final failure = export.failure;
    final spacing = context.brick.spacing;
    final working =
        export.phase == ExportPhase.running ||
        export.phase == ExportPhase.sharing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          BrickStatusBanner(
            message: l10n.exportFailure(failure),
            tone: BrickTone.danger,
            icon: Icons.error_outline,
          ),
          SizedBox(height: spacing.md),
        ],
        if (working)
          _Working(export: export, onCancel: controller.cancel)
        else ...[
          ExportChoices(
            kind: _kind,
            paper: _chosenPaper,
            format: _format,
            onKind: (kind) => setState(() => _kind = kind),
            onPaper: (paper) => setState(() => _paper = paper),
            onFormat: (format) => setState(() => _format = format),
            onLimit: (text) => setState(() => _limit = SizeLimit.parse(text)),
            onWatermark: (text) => setState(() => _watermark = text),
            textChoices: TextExportChoices(
              documentId: widget.document.id,
              kind: _textKind,
              withImages: _withImages,
              onKind: (kind) => setState(() => _textKind = kind),
              onWithImages: (on) => setState(() => _withImages = on),
            ),
            watermarkError: _watermarkTooLong
                ? l10n.exportWatermarkTooLong
                : null,
            limitError: switch (_limit) {
              UnreadableSizeLimit() => l10n.exportSizeLimitUnreadable,
              TooSmallSizeLimit() => l10n.exportSizeLimitTooSmall,
              NoSizeLimit() || SizeLimitBytes() => null,
            },
          ),
          if (_kind == ExportKind.images) ...[
            SizedBox(height: spacing.sm),
            Text(l10n.exportImagesMarkingsNote),
          ],
          if (_kind == ExportKind.pdf) ...[
            SizedBox(height: spacing.md),
            BrickSwitchItem(
              title: l10n.exportMarkings,
              subtitle: l10n.exportMarkingsHint,
              icon: Icons.border_color_outlined,
              value: _markings,
              onChanged: (on) => setState(() => _markings = on),
            ),
            SizedBox(height: spacing.md),
            PasswordChoice(
              on: _protect,
              problem: _passwordProblem,
              touched: _repeatTouched,
              onToggle: () => setState(() => _protect = !_protect),
              onPassword: (text) => setState(() => _password = text),
              onRepeat: (text) => setState(() {
                _repeat = text;
                _repeatTouched = true;
              }),
            ),
          ],
          SizedBox(height: spacing.lg),
          BrickButton(
            label: l10n.exportAction,
            icon: Icons.ios_share,
            expand: true,
            onPressed: _blocked
                ? null
                : () => controller.export(
                    title: widget.document.title,
                    request: _request,
                  ),
          ),
        ],
      ],
    );
  }
}

class _Working extends StatelessWidget {
  const new({required this.export, required this.onCancel});

  final ExportState export;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BrickProgress(
      label: l10n.exportPreparing,
      value: export.total == 0 ? null : export.done / export.total,
      detail: export.total == 0
          ? null
          : l10n.exportPagesDone(export.done, export.total),
      cancelLabel: export.phase == ExportPhase.running
          ? l10n.exportCancel
          : null,
      onCancel: onCancel,
      cancelling: export.cancelling,
    );
  }
}
