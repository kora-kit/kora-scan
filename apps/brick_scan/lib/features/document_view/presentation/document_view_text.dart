import 'package:brick_scan/features/document_view/domain/document_tool.dart';
import 'package:brick_scan/features/document_view/domain/page_reading.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

extension DocumentViewText on AppLocalizations {
  String tool(DocumentTool tool) => switch (tool) {
    DocumentTool.share => documentToolShare,
    DocumentTool.sign => documentToolSign,
    DocumentTool.addPages => documentToolAddPages,
    DocumentTool.text => documentToolText,
    DocumentTool.editPages => documentToolEditPages,
    DocumentTool.copyText => documentToolCopyText,
    DocumentTool.find => documentToolFind,
    DocumentTool.merge => documentToolMerge,
    DocumentTool.split => documentToolSplit,
    DocumentTool.redact => documentToolRedact,
    DocumentTool.stamps => documentToolStamps,
    DocumentTool.watermark => documentToolWatermark,
    DocumentTool.print => documentToolPrint,
    DocumentTool.rename => documentToolRename,
    DocumentTool.pin => documentToolPin,
    DocumentTool.unpin => documentToolUnpin,
    DocumentTool.move => documentToolMove,
    DocumentTool.delete => documentToolDelete,
    DocumentTool.info => documentToolInfo,
    DocumentTool.recognition => documentToolRecognition,
    DocumentTool.contact => documentToolContact,
    DocumentTool.pageGrid => documentToolPageGrid,
    DocumentTool.largerPages => documentToolLargerPages,
    DocumentTool.smallerPages => documentToolSmallerPages,
  };

  String block(ToolBlock block) => switch (block) {
    ToolBlock.onePage => documentBlockOnePage,
    ToolBlock.pageLimit => documentBlockPageLimit,
    ToolBlock.notOnePage => documentBlockNotOnePage,
    ToolBlock.noTextYet => documentBlockNoText,
    ToolBlock.largest => documentBlockLargest,
    ToolBlock.smallest => documentBlockSmallest,
    ToolBlock.notBuiltYet => documentBlockNotBuilt,
  };

  String readState(ReadState state) => switch (state) {
    ReadState.ready => documentReadReady,
    ReadState.waiting => documentReadWaiting,
    ReadState.stopped => documentReadStopped,
    ReadState.failed => documentReadFailed,
  };

  String languageName(String code) => switch (code) {
    'en' => documentLanguageEn,
    'fr' => documentLanguageFr,
    'de' => documentLanguageDe,
    'es' => documentLanguageEs,
    'it' => documentLanguageIt,
    'pt' => documentLanguagePt,
    'nl' => documentLanguageNl,
    'sv' => documentLanguageSv,
    'da' => documentLanguageDa,
    'nb' => documentLanguageNb,
    'fi' => documentLanguageFi,
    'pl' => documentLanguagePl,
    'tr' => documentLanguageTr,
    'ro' => documentLanguageRo,
    'hu' => documentLanguageHu,
    _ => code,
  };

  String storedSize(int bytes) {
    final format = NumberFormat.decimalPatternDigits(
      locale: localeName,
      decimalDigits: 1,
    );
    const kilo = 1024;
    if (bytes < kilo * kilo) return documentSizeKb(format.format(bytes / kilo));
    return documentSizeMb(format.format(bytes / (kilo * kilo)));
  }

  String when(DateTime at) =>
      DateFormat.yMMMd(localeName).add_jm().format(at.toLocal());
}
