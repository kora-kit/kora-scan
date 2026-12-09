import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/codes/data/code_providers.dart';
import 'package:brick_scan/features/codes/domain/page_code.dart';
import 'package:brick_scan/features/codes/presentation/page_codes.dart';
import 'package:brick_scan/features/documents/domain/document_failure.dart';
import 'package:brick_scan/features/documents/presentation/document_failure_text.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:brick_ui/brick_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _CodeAction { copy, share, open }

Future<void> showPageCodes(BuildContext context, String pageId) {
  return BrickBottomSheet.show<void>(
    context: context,
    title: AppLocalizations.of(context).codesTitle,
    builder: (_) => _CodesList(pageId: pageId),
  );
}

Future<void> showCodeList(BuildContext context, List<PageCode> codes) {
  return BrickBottomSheet.show<void>(
    context: context,
    title: AppLocalizations.of(context).codesTitle,
    builder: (_) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [for (final code in codes) _CodeItem(code: code)],
    ),
  );
}

class _CodesList extends ConsumerWidget {
  const new({required this.pageId});

  final String pageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(pageCodesProvider(pageId))) {
      AsyncData(value: Ok(value: final codes)) when codes.isEmpty =>
        BrickEmptyState(
          icon: Icons.qr_code_2,
          title: l10n.codesNone,
          message: l10n.codesNoneMessage,
        ),
      AsyncData(value: Ok(value: final codes)) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [for (final code in codes) _CodeItem(code: code)],
      ),
      AsyncData(value: Err(:final failure)) => BrickEmptyState(
        icon: Icons.error_outline,
        title: l10n.documentFailure(failure),
      ),
      AsyncError() => BrickEmptyState(
        icon: Icons.error_outline,
        title: l10n.documentFailure(const DocumentUnexpected('app')),
      ),
      _ => BrickProgress(label: l10n.codesLooking),
    };
  }
}

class _CodeItem extends ConsumerWidget {
  const new({required this.code});

  final PageCode code;

  Future<void> _act(
    BuildContext context,
    WidgetRef ref,
    ReadableCode code,
  ) async {
    final l10n = AppLocalizations.of(context);
    final action = await BrickActionSheet.show<_CodeAction>(
      context: context,
      title: code.text,
      actions: [
        BrickSheetAction(
          value: _CodeAction.copy,
          label: l10n.codesCopy,
          icon: Icons.copy,
        ),
        BrickSheetAction(
          value: _CodeAction.share,
          label: l10n.codesShare,
          icon: Icons.ios_share,
        ),
        if (code.webAddress)
          BrickSheetAction(
            value: _CodeAction.open,
            label: l10n.codesOpen,
            icon: Icons.open_in_new,
          ),
      ],
    );
    final actions = ref.read(codeActionsProvider);
    switch (action) {
      case _CodeAction.copy:
        await actions.copy(code.text);
      case _CodeAction.share:
        await actions.share(code.text);
      case _CodeAction.open:
        await actions.openWebAddress(code.text);
      case null:
        return;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (code) {
      final ReadableCode readable => BrickListItem(
        title: readable.text,
        subtitle: readable.webAddress ? l10n.codesWebAddress : l10n.codesText,
        icon: readable.webAddress ? Icons.link : Icons.qr_code_2,
        onTap: () => _act(context, ref, readable),
      ),
      UnreadableCode() => BrickListItem(
        title: l10n.codesUnreadable,
        icon: Icons.qr_code_2,
      ),
    };
  }
}
