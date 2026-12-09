import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/combine/domain/split_plan.dart';
import 'package:brick_scan/features/documents/domain/document_detail.dart';
import 'package:brick_scan/features/documents/presentation/document_controller.dart';
import 'package:brick_scan/features/redact/presentation/redact_canvas.dart';
import 'package:brick_scan/features/redact/presentation/redact_controller.dart';
import 'package:brick_scan/features/redact/presentation/redact_failure_text.dart';
import 'package:brick_scan/features/redact/presentation/redact_opening.dart';
import 'package:brick_scan/features/redact/presentation/redact_toolbar.dart';
import 'package:brick_scan/features/sign/presentation/signature_library.dart';
import 'package:brick_scan/features/trash/domain/deleted_scan.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class RedactScreen extends ConsumerWidget {
  const new({required this.documentId, this.startPage, super.key});

  final String documentId;
  final String? startPage;

  Future<void> _finished(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final delete = await BrickConfirmSheet.show(
      context: context,
      title: l10n.redactDoneTitle,
      message: l10n.redactDoneMessage(keepDeletedDays),
      confirmLabel: l10n.redactDeleteSource,
      cancelLabel: l10n.redactKeepSource,
    );
    final deleted =
        delete &&
        await ref
            .read(redactControllerProvider(documentId).notifier)
            .deleteSource();
    router.pop();
    if (deleted && router.canPop()) router.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.listen(redactControllerProvider(documentId), (previous, next) async {
      if (previous?.phase != RedactPhase.done &&
          next.phase == RedactPhase.done) {
        await _finished(context, ref);
      }
    });
    final detail = switch (ref.watch(documentControllerProvider(documentId))) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    return BrickScaffold(
      title: l10n.redactTitle,
      body: detail == null
          ? Center(child: BrickProgress(label: l10n.signLoading))
          : RedactOpening(
              detail: detail,
              startPage: startPage,
              child: _RedactBody(detail: detail),
            ),
    );
  }
}

class _RedactBody extends ConsumerWidget {
  const new({required this.detail});

  final DocumentDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final documentId = detail.document.id;
    final provider = redactControllerProvider(documentId);
    final redact = ref.watch(provider);
    final spacing = context.brick.spacing;
    if (redact.phase == RedactPhase.done) return const SizedBox.shrink();
    if (redact.phase == RedactPhase.running) {
      return Center(
        child: BrickProgress(
          label: l10n.redactWorking,
          value: redact.total == 0 ? null : redact.done / redact.total,
          cancelLabel: l10n.exportCancel,
          onCancel: ref.read(provider.notifier).cancel,
          cancelling: redact.cancelling,
        ),
      );
    }
    final pageIndex = redact.pageIndex.clamp(0, detail.pages.length - 1);
    final pageId = detail.pages[pageIndex].id;
    final page = switch (ref.watch(signPageProvider(pageId))) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    final failure = redact.failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: BrickStatusBanner(
              message: failure == null
                  ? l10n.redactNotice
                  : l10n.redactFailure(failure),
              tone: failure == null ? BrickTone.neutral : BrickTone.danger,
              icon: failure == null ? Icons.info_outline : Icons.error_outline,
            ),
          ),
        ),
        SizedBox(height: spacing.sm),
        Expanded(
          flex: 3,
          child: page == null
              ? Center(child: BrickProgress(label: l10n.signLoading))
              : RedactCanvas(
                  documentId: documentId,
                  pageId: pageId,
                  page: page,
                ),
        ),
        SizedBox(height: spacing.sm),
        RedactToolbar(
          documentId: documentId,
          pageId: pageId,
          pageIndex: pageIndex,
          pageCount: detail.pages.length,
          title: fitTitle(detail.document.title, l10n.redactedTitle),
        ),
      ],
    );
  }
}
