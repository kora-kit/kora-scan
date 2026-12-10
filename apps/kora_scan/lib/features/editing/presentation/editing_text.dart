import 'package:kora_scan/features/editing/domain/page_edit.dart';
import 'package:kora_scan/features/editing/presentation/edit_history.dart';
import 'package:kora_scan/l10n/app_localizations.dart';

extension EditingText on AppLocalizations {
  String editKind(PageEditKind kind) => switch (kind) {
    PageEditKind.look => editingKindLook,
    PageEditKind.size => editingKindSize,
    PageEditKind.rotate => editingKindRotate,
    PageEditKind.corners => editingKindCorners,
    PageEditKind.order => editingKindOrder,
    PageEditKind.flatten => editingKindFlatten,
    PageEditKind.adjust => editingKindAdjust,
    PageEditKind.trim => editingKindTrim,
  };

  String editStep(EditStep step, PageEditKind kind) => switch (step) {
    EditStep.done => editKind(kind),
    EditStep.undone => editingUndone(editKind(kind)),
    EditStep.redone => editingRedone(editKind(kind)),
  };
}
