import 'dart:typed_data';

enum PrintHandOff { sent, dismissed, unavailable }

abstract interface class PagePrinter {
  Future<PrintHandOff> print(Uint8List pdf, {required String name});
}
