import 'package:brick_scan/features/document_view/domain/document_tool.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

typedef TitleFor = String Function(DateTime at, int pages);

extension DefaultTitle on AppLocalizations {
  String defaultTitle(DateTime at, int pages) {
    final local = at.toLocal();
    return documentDefaultTitle(local, local, documentsPageCount(pages));
  }

  String cardTitle(DateTime at, int pages) => documentCardTitle(at.toLocal());

  List<String> pageWords() => [
    for (var count = 1; count <= maxDocumentPages; count++)
      documentsPageCount(count),
  ];
}
