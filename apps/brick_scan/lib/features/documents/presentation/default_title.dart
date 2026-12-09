import 'package:brick_scan/l10n/app_localizations.dart';

typedef TitleFor = String Function(DateTime at, int pages);

extension DefaultTitle on AppLocalizations {
  String defaultTitle(DateTime at, int pages) {
    final local = at.toLocal();
    return documentDefaultTitle(local, local, pages);
  }
}
