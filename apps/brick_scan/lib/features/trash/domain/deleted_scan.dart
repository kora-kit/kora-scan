import 'package:brick_scan/features/documents/domain/scan_document.dart';

const keepDeletedDays = 30;

typedef DeletedScan = ({ScanDocument document, int daysLeft});

typedef RestoredScan = ({ScanDocument document, bool folderMissing});
