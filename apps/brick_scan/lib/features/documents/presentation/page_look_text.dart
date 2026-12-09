import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:brick_scan/l10n/app_localizations.dart';

extension PageLookText on AppLocalizations {
  String pageLook(PageLook look) => switch (look) {
    PageLook.original => lookOriginal,
    PageLook.shadowFree => lookShadowFree,
    PageLook.cleanColour => lookCleanColour,
    PageLook.greyscale => lookGreyscale,
    PageLook.blackWhite => lookBlackWhite,
  };
}
