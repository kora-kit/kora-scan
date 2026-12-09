import 'package:brick_scan/features/print/domain/page_printer.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

class SystemPagePrinter implements PagePrinter {
  const new();

  @override
  Future<PrintHandOff> print(Uint8List pdf, {required String name}) async {
    try {
      final sent = await Printing.layoutPdf(
        onLayout: (_) => pdf,
        name: name,
        dynamicLayout: false,
      );
      return sent ? PrintHandOff.sent : PrintHandOff.dismissed;
    } on PlatformException {
      return PrintHandOff.unavailable;
    } on MissingPluginException {
      return PrintHandOff.unavailable;
    }
  }
}
