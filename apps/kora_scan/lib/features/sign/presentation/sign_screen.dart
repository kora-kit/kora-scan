import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_scan/app/result.dart';
import 'package:kora_scan/features/combine/domain/split_plan.dart';
import 'package:kora_scan/features/documents/domain/document_detail.dart';
import 'package:kora_scan/features/documents/presentation/document_controller.dart';
import 'package:kora_scan/features/sign/presentation/sign_canvas.dart';
import 'package:kora_scan/features/sign/presentation/sign_controller.dart';
import 'package:kora_scan/features/sign/presentation/sign_failure_text.dart';
import 'package:kora_scan/features/sign/presentation/sign_opening.dart';
import 'package:kora_scan/features/sign/presentation/sign_toolbar.dart';
import 'package:kora_scan/features/sign/presentation/signature_library.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

class SignScreen extends ConsumerWidget {
  const new({
    required this.documentId,
    this.startPage,
    this.stamp = false,
    super.key,
  });

  final String documentId;
  final String? startPage;
  final bool stamp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.listen(signControllerProvider(documentId), (_, next) {
      if (next.phase == SignPhase.done) context.pop();
    });
    final detail = switch (ref.watch(documentControllerProvider(documentId))) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    return KoraScaffold(
      title: l10n.signTitle,
      body: detail == null
          ? Center(child: KoraProgress(label: l10n.signLoading))
          : SignOpening(
              detail: detail,
              startPage: startPage,
              stamp: stamp,
              child: _SignBody(detail: detail),
            ),
    );
  }
}

class _SignBody extends ConsumerWidget {
  const new({required this.detail});

  final DocumentDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final documentId = detail.document.id;
    final provider = signControllerProvider(documentId);
    final sign = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final spacing = context.kora.spacing;
    if (sign.phase == SignPhase.running) {
      return Center(
        child: KoraProgress(
          label: l10n.signWorking,
          value: sign.total == 0 ? null : sign.done / sign.total,
          cancelLabel: l10n.exportCancel,
          onCancel: controller.cancel,
          cancelling: sign.cancelling,
        ),
      );
    }
    final pageIndex = sign.pageIndex.clamp(0, detail.pages.length - 1);
    final pageId = detail.pages[pageIndex].id;
    final page = switch (ref.watch(signPageProvider(pageId))) {
      AsyncData(value: Ok(:final value)) => value,
      _ => null,
    };
    final failure = sign.failure;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: KoraStatusBanner(
              message: failure == null
                  ? l10n.signDrawnNotice
                  : l10n.signFailure(failure),
              tone: failure == null ? KoraTone.neutral : KoraTone.danger,
              icon: failure == null ? Icons.info_outline : Icons.error_outline,
            ),
          ),
        ),
        SizedBox(height: spacing.sm),
        Expanded(
          flex: 3,
          child: page == null
              ? Center(child: KoraProgress(label: l10n.signLoading))
              : SignCanvas(documentId: documentId, pageId: pageId, page: page),
        ),
        SizedBox(height: spacing.sm),
        SignToolbar(
          documentId: documentId,
          pageId: pageId,
          page: page,
          pageIndex: pageIndex,
          pageCount: detail.pages.length,
          title: fitTitle(detail.document.title, l10n.signedTitle),
        ),
      ],
    );
  }
}
