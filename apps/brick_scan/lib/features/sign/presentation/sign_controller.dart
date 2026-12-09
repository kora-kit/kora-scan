import 'dart:async';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/presentation/folder_documents_controller.dart';
import 'package:brick_scan/features/sign/data/sign_providers.dart';
import 'package:brick_scan/features/sign/domain/saved_signature.dart';
import 'package:brick_scan/features/sign/domain/sign_failure.dart';
import 'package:brick_scan/features/sign/domain/sign_placement.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sign_controller.freezed.dart';
part 'sign_controller.g.dart';

enum SignPhase { editing, running, done }

@freezed
abstract class SignState with _$SignState {
  const factory({
    @Default(SignPhase.editing) SignPhase phase,
    @Default(0) int pageIndex,
    @Default(<SignPlacement>[]) List<SignPlacement> placements,
    int? selected,
    @Default(0) int done,
    @Default(0) int total,
    @Default(false) bool cancelling,
    int? ticket,
    SignFailure? failure,
    DrawnSignature? drawn,
    @Default(<List<SignPlacement>>[]) List<List<SignPlacement>> history,
  }) = _SignState;
}

extension on SignState {
  SignState remembered() => copyWith(history: [...history, placements]);
}

@riverpod
class SignController extends _$SignController {
  @override
  SignState build(String documentId) => const SignState();

  void showPage(int index) =>
      state = state.copyWith(pageIndex: index, selected: null);

  void add(SavedSignature signature, String pageId, double pageAspect) {
    final placement = SignPlacement.centred(
      pageId: pageId,
      signatureId: signature.id,
      inkAspect: signature.aspect,
      pageAspect: pageAspect,
    );
    state = state.remembered().copyWith(
      placements: [...state.placements, placement],
      selected: state.placements.length,
      failure: null,
    );
  }

  void addDrawn(DrawnSignature drawn, String pageId, double pageAspect) {
    final placement = SignPlacement.centred(
      pageId: pageId,
      signatureId: null,
      inkAspect: drawn.aspect,
      pageAspect: pageAspect,
    );
    final kept = [
      for (final p in state.placements)
        if (!p.needsDrawing) p,
    ];
    state = state.remembered().copyWith(
      drawn: drawn,
      placements: [...kept, placement],
      selected: kept.length,
      failure: null,
    );
  }

  void addText(TextStamp stamp, String pageId, double pageAspect) {
    final placement = SignPlacement.centred(
      pageId: pageId,
      signatureId: null,
      text: stamp.text,
      inkAspect: stamp.aspect,
      pageAspect: pageAspect,
    );
    state = state.remembered().copyWith(
      placements: [...state.placements, placement],
      selected: state.placements.length,
      failure: null,
    );
  }

  void select(int? index) => state = state.copyWith(selected: index);

  void move(int index, double dx, double dy, double pageAspect) =>
      _replace(index, (p) => p.movedBy(dx, dy, pageAspect));

  void resize(int index, double dw, double pageAspect) =>
      _replace(index, (p) => p.resizedBy(dw, pageAspect));

  void turn(int index, double degrees) =>
      _replace(index, (p) => p.turnedBy(degrees));

  void remove(int index) => state = state.remembered().copyWith(
    placements: [...state.placements]..removeAt(index),
    selected: null,
  );

  void copyTo(int index, List<String> pageIds, double pageAspect) {
    final source = state.placements[index];
    state = state.remembered().copyWith(
      placements: [
        ...state.placements,
        for (final pageId in pageIds)
          if (pageId != source.pageId)
            source.onPage(pageId).fittedTo(pageAspect),
      ],
    );
  }

  void undo() {
    if (state.history.isEmpty) return;
    state = state.copyWith(
      placements: state.history.last,
      history: state.history.sublist(0, state.history.length - 1),
      selected: null,
    );
  }

  Future<void> save(String title) async {
    if (state.phase != SignPhase.editing || state.placements.isEmpty) return;
    final repository = ref.read(signRepositoryProvider);
    final ticket = await repository.newTicket();
    state = state.copyWith(
      phase: SignPhase.running,
      ticket: ticket,
      failure: null,
    );
    final watching = repository.watch(ticket).listen((step) {
      if (state.phase == SignPhase.running) {
        state = state.copyWith(done: step.done, total: step.total);
      }
    });
    final result = await repository.place(
      ticket: ticket,
      documentId: documentId,
      placements: state.placements,
      drawing: state.placements.any((p) => p.needsDrawing)
          ? state.drawn?.strokes
          : null,
      title: title,
      style: state.drawn?.style ?? const InkStyle(),
    );
    unawaited(watching.cancel());
    state = switch (result) {
      Ok() => state.copyWith(phase: SignPhase.done),
      Err(failure: SignCancelled()) => _editing(null),
      Err(:final failure) => _editing(failure),
    };
    if (result is Ok) ref.invalidate(folderDocumentsControllerProvider);
  }

  Future<void> cancel() async {
    final ticket = state.ticket;
    if (ticket == null || state.phase != SignPhase.running) return;
    state = state.copyWith(cancelling: true);
    await ref.read(signRepositoryProvider).cancel(ticket);
  }

  SignState _editing(SignFailure? failure) => state.copyWith(
    phase: SignPhase.editing,
    cancelling: false,
    done: 0,
    total: 0,
    failure: failure,
  );

  void _replace(int index, SignPlacement Function(SignPlacement) change) {
    final placements = [...state.placements];
    placements[index] = change(placements[index]);
    state = state.copyWith(placements: placements, selected: index);
  }
}
