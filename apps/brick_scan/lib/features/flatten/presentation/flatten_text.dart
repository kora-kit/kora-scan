import 'package:brick_scan/features/flatten/domain/flatten_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension FlattenText on AppLocalizations {
  String flattenFailure(FlattenFailure failure) => switch (failure) {
    FlattenPageMissing() => flattenPageMissing,
    FlattenDocumentMissing() => flattenDocumentMissing,
    FlattenPageUnreadable() => flattenPageUnreadable,
    FlattenNotScanned() => flattenNotScanned,
    FlattenNothingToGoBy() => flattenNothingToGoBy,
    FlattenUnexpected(:final code) => flattenUnexpected(code),
  };
}
