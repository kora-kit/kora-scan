import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kora_scan/app/router.dart';
import 'package:kora_scan/features/capture/presentation/capture_preview.dart';
import 'package:kora_scan/features/library/domain/library_failure.dart';
import 'package:kora_scan/features/library/presentation/library_actions.dart';
import 'package:kora_scan/features/library/presentation/library_notice.dart';
import 'package:kora_scan/features/text/presentation/text_queue.dart';
import 'package:kora_scan/features/vault/presentation/vault_failure_text.dart';
import 'package:kora_scan/l10n/app_localizations.dart';
import 'package:kora_ui/kora_ui.dart';
import 'package:material_ui/material_ui.dart';

extension LibraryNoticeText on AppLocalizations {
  String libraryFailure(LibraryFailure failure) => switch (failure) {
    LibraryDocumentMissing() => libraryFailureDocumentMissing,
    LibraryFolderMissing() => libraryFailureFolderMissing,
    LibraryUnexpected(:final code) => libraryFailureUnexpected(code),
  };

  String libraryNotice(LibraryNotice notice) => switch (notice) {
    NoticePinned(:final previous, :final pinned) =>
      pinned
          ? libraryPinnedNotice(previous.length)
          : libraryUnpinnedNotice(previous.length),
    NoticeMoved(:final moved, :final folderName) => libraryMoved(
      moved.length,
      folderName,
    ),
    NoticeDeleted(:final ids) => libraryDeleted(ids.length),
    NoticeUndone() => libraryUndone,
    NoticeFolderCreated(:final name) => libraryFolderCreated(name),
    NoticeFolderRenamed(:final name) => libraryFolderRenamed(name),
    NoticeFolderDeleted(:final name) => libraryFolderDeleted(name),
    NoticeFolderMoved(:final name, :final parentName) => libraryFolderMoved(
      name,
      parentName,
    ),
    NoticeFolderFailed(:final failure) => vaultFailure(failure),
    NoticeFailed(:final failure) => libraryFailure(failure),
  };
}

class LibraryBanners extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref.watch(libraryNoticeBoardProvider);
    final pending = ref.watch(pendingCaptureCountProvider).value ?? 0;
    final reading = ref.watch(textQueueProvider);
    final spacing = context.kora.spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (notice != null)
          _Passing(
            key: ValueKey(notice),
            fades: notice is! NoticeFailed && notice is! NoticeFolderFailed,
            onGone: ref.read(libraryNoticeBoardProvider.notifier).clear,
            child: _NoticeBanner(notice: notice),
          ),
        if (pending > 0) ...[
          SizedBox(height: spacing.xs),
          _Passing(
            key: ValueKey(('unfinished', pending)),
            child: _UnfinishedBanner(count: pending),
          ),
        ],
        if (reading != null) ...[
          SizedBox(height: spacing.xs),
          _Passing(
            key: ValueKey(('reading', reading.total)),
            child: Semantics(
              liveRegion: true,
              child: KoraStatusBanner(
                message: AppLocalizations.of(context)
                    .libraryReading(reading.done, reading.total),
                icon: Icons.text_snippet_outlined,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _NoticeBanner extends ConsumerWidget {
  const new({required this.notice});

  final LibraryNotice notice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final undoable = switch (notice) {
      NoticeMoved() ||
      NoticeDeleted() ||
      NoticePinned() ||
      NoticeFolderMoved() => true,
      _ => false,
    };
    final failed = notice is NoticeFailed || notice is NoticeFolderFailed;
    final board = ref.read(libraryNoticeBoardProvider.notifier);
    return Semantics(
      liveRegion: true,
      child: KoraStatusBanner(
        message: l10n.libraryNotice(notice),
        tone: failed ? KoraTone.danger : KoraTone.success,
        icon: failed ? Icons.error_outline : Icons.check_circle_outline,
        action: undoable
            ? KoraButton(
                label: l10n.libraryUndo,
                size: KoraButtonSize.small,
                variant: KoraButtonVariant.quiet,
                onPressed: () =>
                    ref.read(libraryActionsProvider.notifier).undo(notice),
              )
            : KoraIconButton(
                icon: Icons.close_rounded,
                label: l10n.libraryCancel,
                onPressed: board.clear,
              ),
      ),
    );
  }
}

class _UnfinishedBanner extends StatelessWidget {
  const new({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return KoraStatusBanner(
      message: l10n.libraryUnfinished(count),
      tone: KoraTone.warning,
      icon: Icons.document_scanner_outlined,
      action: KoraButton(
        label: l10n.libraryUnfinishedReview,
        size: KoraButtonSize.small,
        variant: KoraButtonVariant.quiet,
        onPressed: () => context.push(AppRoutes.captureLocation(null)),
      ),
    );
  }
}

class _Passing extends StatefulWidget {
  const new({required this.child, this.onGone, this.fades = false, super.key});

  final Widget child;
  final VoidCallback? onGone;
  final bool fades;

  @override
  State<_Passing> createState() => _PassingState();
}

class _PassingState extends State<_Passing> {
  Timer? _timer;
  bool _gone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (!widget.fades || MediaQuery.accessibleNavigationOf(context)) return;
    _timer = Timer(context.kora.motion.celebrate * 6, _leave);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _leave() {
    if (!mounted) return;
    setState(() => _gone = true);
    widget.onGone?.call();
  }

  @override
  Widget build(BuildContext context) => _gone
      ? const SizedBox.shrink()
      : Dismissible(
          key: ValueKey(widget.key),
          onDismissed: (_) => _leave(),
          child: widget.child,
        );
}
