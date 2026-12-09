import 'package:brick_scan/features/library/domain/title_fold.dart';
import 'package:brick_scan/features/tools/domain/scan_tool.dart';
import 'package:brick_scan/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

extension ToolText on AppLocalizations {
  String toolGroupName(ToolGroup group) => switch (group) {
    ToolGroup.scan => toolsGroupScan,
    ToolGroup.bringIn => toolsGroupBringIn,
    ToolGroup.convert => toolsGroupConvert,
    ToolGroup.edit => toolsGroupEdit,
    ToolGroup.utilities => toolsGroupUtilities,
  };

  String toolName(ScanTool tool) => switch (tool) {
    ScanTool.scanPages => toolScanPages,
    ScanTool.idCard => toolIdCard,
    ScanTool.book => toolBook,
    ScanTool.businessCard => toolBusinessCard,
    ScanTool.importPictures => toolImportPictures,
    ScanTool.importPdfs => toolImportPdfs,
    ScanTool.textFile => toolTextFile,
    ScanTool.longPicture => toolLongPicture,
    ScanTool.pagesToPhotos => toolPagesToPhotos,
    ScanTool.sign => toolSign,
    ScanTool.erase => toolErase,
    ScanTool.blackOut => toolBlackOut,
    ScanTool.stamps => toolStamps,
    ScanTool.watermark => toolWatermark,
    ScanTool.password => toolPassword,
    ScanTool.makeSmaller => toolMakeSmaller,
    ScanTool.merge => toolMerge,
    ScanTool.takeOutPages => toolTakeOutPages,
    ScanTool.reorderPages => toolReorderPages,
    ScanTool.print => toolPrint,
    ScanTool.lockApp => toolLockApp,
  };

  String toolWords(ScanTool tool) => switch (tool) {
    ScanTool.scanPages => toolScanPagesWords,
    ScanTool.idCard => toolIdCardWords,
    ScanTool.book => toolBookWords,
    ScanTool.businessCard => toolBusinessCardWords,
    ScanTool.importPictures => toolImportPicturesWords,
    ScanTool.importPdfs => toolImportPdfsWords,
    ScanTool.textFile => toolTextFileWords,
    ScanTool.longPicture => toolLongPictureWords,
    ScanTool.pagesToPhotos => toolPagesToPhotosWords,
    ScanTool.sign => toolSignWords,
    ScanTool.erase => toolEraseWords,
    ScanTool.blackOut => toolBlackOutWords,
    ScanTool.stamps => toolStampsWords,
    ScanTool.watermark => toolWatermarkWords,
    ScanTool.password => toolPasswordWords,
    ScanTool.makeSmaller => toolMakeSmallerWords,
    ScanTool.merge => toolMergeWords,
    ScanTool.takeOutPages => toolTakeOutPagesWords,
    ScanTool.reorderPages => toolReorderPagesWords,
    ScanTool.print => toolPrintWords,
    ScanTool.lockApp => toolLockAppWords,
  };

  String? toolAbout(ScanTool tool) => switch (tool) {
    ScanTool.textFile => toolTextFileAbout,
    ScanTool.longPicture => toolLongPictureAbout,
    ScanTool.pagesToPhotos => toolPagesToPhotosAbout,
    ScanTool.sign => toolSignAbout,
    ScanTool.erase => toolEraseAbout,
    ScanTool.blackOut => toolBlackOutAbout,
    ScanTool.stamps => toolStampsAbout,
    ScanTool.watermark => toolWatermarkAbout,
    ScanTool.merge => toolMergeAbout,
    ScanTool.takeOutPages => toolTakeOutPagesAbout,
    ScanTool.reorderPages => toolReorderPagesAbout,
    ScanTool.password => toolPasswordAbout,
    ScanTool.makeSmaller => toolMakeSmallerAbout,
    ScanTool.print => toolPrintAbout,
    ScanTool.scanPages ||
    ScanTool.idCard ||
    ScanTool.book ||
    ScanTool.businessCard ||
    ScanTool.importPictures ||
    ScanTool.importPdfs ||
    ScanTool.lockApp => null,
  };

  bool toolMatches(ScanTool tool, String query) {
    final wanted = foldTitle(query.trim());
    return wanted.isEmpty ||
        foldTitle('${toolName(tool)} ${toolWords(tool)}').contains(wanted);
  }
}

extension ToolIcon on ScanTool {
  IconData get icon => switch (this) {
    ScanTool.scanPages => Icons.document_scanner_outlined,
    ScanTool.idCard => Icons.badge_outlined,
    ScanTool.book => Icons.menu_book_outlined,
    ScanTool.businessCard => Icons.contact_mail_outlined,
    ScanTool.importPictures => Icons.add_photo_alternate_outlined,
    ScanTool.importPdfs => Icons.picture_as_pdf_outlined,
    ScanTool.textFile => Icons.article_outlined,
    ScanTool.longPicture => Icons.view_day_outlined,
    ScanTool.pagesToPhotos => Icons.photo_library_outlined,
    ScanTool.sign => Icons.draw_outlined,
    ScanTool.erase => Icons.auto_fix_high_outlined,
    ScanTool.blackOut => Icons.rectangle_rounded,
    ScanTool.stamps => Icons.approval_outlined,
    ScanTool.watermark => Icons.branding_watermark_outlined,
    ScanTool.password => Icons.password_rounded,
    ScanTool.makeSmaller => Icons.compress_rounded,
    ScanTool.merge => Icons.call_merge_rounded,
    ScanTool.takeOutPages => Icons.call_split_rounded,
    ScanTool.reorderPages => Icons.swap_vert_rounded,
    ScanTool.print => Icons.print_outlined,
    ScanTool.lockApp => Icons.lock_outline,
  };
}
