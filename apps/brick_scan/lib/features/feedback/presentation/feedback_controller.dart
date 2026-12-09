import 'dart:typed_data';

import 'package:brick_scan/app/result.dart';
import 'package:brick_scan/features/documents/data/document_providers.dart';
import 'package:brick_scan/features/documents/domain/page_image_source.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:brick_scan/features/feedback/data/feedback_providers.dart';
import 'package:brick_scan/features/feedback/domain/feedback_draft.dart';
import 'package:brick_scan/features/feedback/domain/feedback_failure.dart';
import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';
import 'package:brick_scan/features/feedback/presentation/feedback_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:brick_scan/features/feedback/presentation/feedback_state.dart';

part 'feedback_controller.g.dart';

@riverpod
class FeedbackController extends _$FeedbackController {
  int _made = 0;

  @override
  FeedbackState build() => const FeedbackState();

  void _edit(FeedbackDraft draft) {
    if (state.sending) return;
    state = state.copyWith(draft: draft, failure: null);
  }

  void setKind(FeedbackKind kind) => _edit(state.draft.copyWith(kind: kind));

  void setArea(FeedbackArea area) => _edit(state.draft.copyWith(area: area));

  void setRating(int rating) =>
      _edit(state.draft.copyWith(rating: rating.clamp(0, maxFeedbackRating)));

  void setDescription(String text) => _edit(
    state.draft.copyWith(description: boundedText(text, maxFeedbackCharacters)),
  );

  void setExpected(String text) => _edit(
    state.draft.copyWith(expected: boundedText(text, maxExpectedCharacters)),
  );

  void includeDevice({
    required bool on,
    required String locale,
    required double textScale,
  }) {
    if (!on) return _edit(state.draft.copyWith(device: null));
    final system = ref.read(deviceSourceProvider).read();
    _edit(
      state.draft.copyWith(
        device: DeviceDetails(
          appVersion: _fact(system.appVersion),
          appBuild: _fact(system.appBuild),
          platform: _fact(system.platform),
          osVersion: _fact(system.osVersion),
          locale: _fact(locale),
          textScale: textScale,
        ),
      ),
    );
  }

  String _fact(String value) => boundedText(
    value.replaceAll(RegExp(r'\s+'), ' ').trim(),
    maxDeviceFactCharacters,
  );

  Future<void> addPictures() async {
    if (state.busy) return;
    final room = maxFeedbackPictures - state.pictures.length;
    if (room <= 0) {
      state = state.copyWith(failure: const FeedbackPicturesFull());
      return;
    }
    state = state.copyWith(adding: true, failure: null);
    final source = ref.read(pageImageSourceProvider);
    final picked = await source.pickImages();
    final added = <FeedbackPicture>[];
    FeedbackFailure? failure;
    if (picked case ImagesChosen(:final paths)) {
      final workshop = ref.read(pictureWorkshopProvider);
      for (final path in paths.take(room)) {
        final opened = await workshop.open(path);
        if (opened == null) {
          failure = const FeedbackPictureUnreadable();
          continue;
        }
        added.add(
          FeedbackPicture(
            id: 'picture-${++_made}',
            bytes: opened.bytes,
            width: opened.width,
            height: opened.height,
          ),
        );
      }
      if (paths.length > room) failure ??= const FeedbackPicturesFull();
      await source.discardPicked();
    }
    if (!ref.mounted) return;
    state = state.copyWith(
      pictures: [...state.pictures, ...added],
      adding: false,
      failure: failure,
    );
  }

  void removePicture(String id) {
    if (state.sending) return;
    state = state.copyWith(
      pictures: [
        for (final picture in state.pictures)
          if (picture.id != id) picture,
      ],
      failure: null,
    );
  }

  void _remark(
    String id,
    List<PictureMark> Function(List<PictureMark> marks) change,
  ) {
    if (state.sending) return;
    state = state.copyWith(
      pictures: [
        for (final picture in state.pictures)
          if (picture.id == id)
            picture.withMarks(change(picture.marks))
          else
            picture,
      ],
    );
  }

  void addMark(String id, PictureMark mark) => _remark(
    id,
    (marks) => marks.length >= maxPictureMarks ? marks : [...marks, mark],
  );

  void undoMark(String id) => _remark(
    id,
    (marks) => marks.isEmpty ? marks : marks.sublist(0, marks.length - 1),
  );

  void clearMarks(String id) => _remark(id, (marks) => const []);

  bool check() {
    state = state.copyWith(checked: true);
    return state.draft.complete;
  }

  Future<List<Uint8List>?> _burned() async {
    final workshop = ref.read(pictureWorkshopProvider);
    final files = <Uint8List>[];
    for (final picture in state.pictures) {
      final bytes = await workshop.burn(picture);
      if (bytes == null) return null;
      files.add(bytes);
    }
    return files;
  }

  Future<void> send({required String subject, required String text}) async {
    if (state.busy || state.sent || !check()) return;
    state = state.copyWith(sending: true, failure: null);
    final pictures = await _burned();
    if (!ref.mounted) return;
    if (pictures == null) {
      state = state.copyWith(
        sending: false,
        failure: const FeedbackPictureUnreadable(),
      );
      return;
    }
    final result = await ref
        .read(feedbackOutboxProvider)
        .share(subject: subject, text: text, pictures: pictures);
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(value: ShareOutcome.sent) => state.copyWith(
        sending: false,
        sent: true,
      ),
      Ok(value: ShareOutcome.dismissed) => state.copyWith(sending: false),
      Err(:final failure) => state.copyWith(sending: false, failure: failure),
    };
  }

  Future<void> openIssue({required Uri page, required String text}) async {
    if (state.busy || state.sent || !check()) return;
    state = state.copyWith(sending: true, failure: null);
    final outbox = ref.read(feedbackOutboxProvider);
    await outbox.copy(text);
    final opened = await outbox.openPage(page);
    if (!ref.mounted) return;
    state = opened
        ? state.copyWith(sending: false, sent: true)
        : state.copyWith(
            sending: false,
            failure: const FeedbackPageNotOpened(),
          );
  }
}
