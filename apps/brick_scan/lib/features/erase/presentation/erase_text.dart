import 'package:brick_scan/features/erase/domain/erase_failure.dart';
import 'package:brick_scan/features/erase/presentation/erase_state.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension EraseText on AppLocalizations {
  String eraseFailure(EraseFailure failure) => switch (failure) {
    ErasePageMissing() => erasePageMissing,
    ErasePageUnreadable() => erasePageUnreadable,
    EraseNotScanned() => eraseNotScanned,
    EraseTooLarge() => eraseTooLarge,
    EraseInvalid() => eraseInvalid,
    EraseUnexpected(:final code) => eraseUnexpected(code),
  };

  String eraseTool(EraseTool tool) => switch (tool) {
    EraseTool.paint => erasePaint,
    EraseTool.unpaint => eraseUnpaint,
  };

  String eraseBrush(int index) => switch (index) {
    0 => eraseBrushSmall,
    1 => eraseBrushMedium,
    _ => eraseBrushLarge,
  };
}
