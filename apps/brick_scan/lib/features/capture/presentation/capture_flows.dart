import 'dart:async';

import 'package:brick_scan/app/router.dart';
import 'package:brick_scan/features/capture/domain/capture_settings.dart';
import 'package:brick_scan/features/capture/presentation/capture_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_settings_controller.dart';
import 'package:brick_scan/features/capture/presentation/capture_settings_sheet.dart';
import 'package:brick_scan/features/codes/presentation/codes_sheet.dart';
import 'package:brick_scan/features/documents/domain/page_size.dart';
import 'package:brick_scan/features/documents/presentation/default_title.dart';
import 'package:brick_scan/features/export/domain/export_paper.dart';
import 'package:brick_scan/features/import/presentation/import_pdfs.dart';
import 'package:brick_scan/features/import/presentation/import_source_sheet.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum _Leave { keep, discard }

enum _Front { keep, discard }

final class CaptureFlows {
  const new({required this.context, required this.ref, required this.target});

  final BuildContext context;
  final WidgetRef ref;
  final CaptureTarget target;

  CaptureController get _controller =>
      ref.read(captureControllerProvider(target).notifier);

  CaptureState get _state => ref.read(captureControllerProvider(target));

  CaptureSettingsController get _settings =>
      ref.read(captureSettingsControllerProvider.notifier);

  AppLocalizations get _l10n => AppLocalizations.of(context);

  PageSize get paper => switch (ExportPaper.defaultFor(
    Localizations.localeOf(context).countryCode,
  )) {
    ExportPaper.letter => PageSize.letter,
    _ => PageSize.a4,
  };

  bool get rightFirst =>
      _settings.current.rightPageFirst ??
      Directionality.of(context) == TextDirection.rtl;

  TitleFor get title => _settings.current.guide == CaptureGuide.idCard
      ? _l10n.cardTitle
      : _l10n.defaultTitle;

  Future<void> shutter() => _controller.capture(title, paper: paper);

  Future<void> done() =>
      _controller.done(_l10n.defaultTitle, rightFirst: rightFirst);

  Future<void> skipBack() =>
      _controller.finishCard(_l10n.cardTitle, paper: paper);

  Future<void> setRightFirst({required bool on}) =>
      _settings.setRightPageFirst(on: on);

  Future<void> setAuto({required bool on}) {
    _controller.touched();
    return _settings.setAutoCapture(on: on);
  }

  void keepGoing() => _controller.keepGoing();

  Future<void> setSeparate({required bool on}) => _controller.chooseSession(
    on ? SessionMode.perCapture : SessionMode.oneDocument,
  );

  Future<T> _covered<T>(Future<T> Function() open) async {
    _controller.cover();
    try {
      return await open();
    } finally {
      _controller.uncover();
    }
  }

  Future<void> openSettings() => _covered(() => showCaptureSettings(context));

  Future<void> openPages() => _covered(() async {
    await context.push<void>(
      AppRoutes.capturePagesLocation(
        target.folderId,
        documentId: target.documentId,
        item: _state.items.length - 1,
      ),
    );
    if (_state.items.isNotEmpty) await _controller.commitRemoval();
  });

  Future<void> openCodes() =>
      _covered(() => showCodeList(context, _state.codes));

  Future<void> importIntoScan() => _covered(() async {
    final source = await showImportSourceSheet(context, intoScan: true);
    switch (source) {
      case ImportSource.photos:
        await _controller.importPictures();
      case ImportSource.files:
        if (context.mounted) await importPdfs(context, ref, _state.folderId);
      case null:
        break;
    }
  });

  Future<void> close() async {
    if (_state.pending.isEmpty && _state.cardFront == null) {
      await _controller.commitRemoval();
      await _leaveSaved();
      return;
    }
    await _covered(_leave);
  }

  Future<void> _leaveSaved() async {
    if (_state.documentCount > 0) {
      await done();
    } else if (context.mounted) {
      context.pop();
    }
  }

  Future<void> discardScan() => _covered(() async {
    final l10n = _l10n;
    final pages = _state.pendingPageCount + (_state.cardFront == null ? 0 : 1);
    final discard = await BrickConfirmSheet.show(
      context: context,
      title: l10n.captureDiscardScanTitle,
      message: l10n.captureDiscardScanMessage(pages),
      confirmLabel: l10n.captureDiscardScanConfirm(pages),
      cancelLabel: l10n.captureStay,
    );
    if (discard) await _controller.discardAll();
  });

  Future<void> _leave() async {
    final l10n = _l10n;
    final choice = await BrickActionSheet.show<_Leave>(
      context: context,
      title: l10n.captureLeaveTitle,
      cancelLabel: l10n.captureStay,
      actions: [
        BrickSheetAction(
          value: _Leave.keep,
          label: l10n.captureKeepAsScan,
          icon: Icons.save_outlined,
        ),
        BrickSheetAction(
          value: _Leave.discard,
          label: l10n.captureDiscardPages,
          icon: Icons.delete_outline_rounded,
          destructive: true,
        ),
      ],
    );
    switch (choice) {
      case _Leave.keep:
        await _controller.keepFrontAsPage();
        await done();
      case _Leave.discard:
        await _controller.discardAll();
        await _leaveSaved();
      case null:
        break;
    }
  }

  Future<void> chooseGuide(CaptureGuide guide) async {
    if (guide == _settings.current.guide) return;
    await _covered(() => _changeGuide(guide));
  }

  Future<void> _changeGuide(CaptureGuide guide) async {
    final current = _settings.current.guide;
    if (current == CaptureGuide.idCard && _state.cardFront != null) {
      if (!await _settleFront()) return;
    }
    if (!context.mounted) return;
    if (guide == CaptureGuide.idCard && _state.pending.isNotEmpty) {
      final save = await BrickConfirmSheet.show(
        context: context,
        title: _l10n.captureSaveFirstTitle,
        message: _l10n.captureSaveFirst(_state.pendingPageCount),
        confirmLabel: _l10n.captureSaveFirstConfirm,
        cancelLabel: _l10n.captureStay,
        destructive: false,
      );
      if (!save || !context.mounted) return;
      await _controller.saveSessionPages(_l10n.defaultTitle);
    }
    await _controller.chooseGuide(guide);
  }

  Future<bool> _settleFront() async {
    final l10n = _l10n;
    final choice = await BrickActionSheet.show<_Front>(
      context: context,
      title: l10n.captureCardFrontTitle,
      cancelLabel: l10n.captureStay,
      actions: [
        BrickSheetAction(
          value: _Front.keep,
          label: l10n.captureCardKeepFront,
          icon: Icons.note_add_outlined,
        ),
        BrickSheetAction(
          value: _Front.discard,
          label: l10n.captureCardDiscardFront,
          icon: Icons.delete_outline_rounded,
          destructive: true,
        ),
      ],
    );
    switch (choice) {
      case _Front.keep:
        await _controller.keepFrontAsPage();
      case _Front.discard:
        await _controller.retakeFront();
      case null:
        return false;
    }
    return true;
  }

  void swipeGuide({required bool leading, required List<CaptureGuide> guides}) {
    final index = guides.indexOf(_settings.current.guide);
    final next = index + (leading ? 1 : -1);
    if (next >= 0 && next < guides.length) {
      unawaited(chooseGuide(guides[next]));
    }
  }
}
