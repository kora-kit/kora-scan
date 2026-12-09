import 'package:brick_scan/features/archive/domain/archive_failure.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension ArchiveText on AppLocalizations {
  String archiveFailure(ArchiveFailure failure) => switch (failure) {
    ArchiveCancelled() => archiveCancelled,
    ArchiveNotRecognised() => archiveNotRecognised,
    ArchiveNewerVersion() => archiveNewerVersion,
    ArchiveDamaged() => archiveDamaged,
    ArchiveNotWritten() => archiveNotWritten,
    ArchiveFolderMissing() => archiveFolderMissing,
    ArchiveUnexpected(:final code) => archiveUnexpected(code),
  };
}
