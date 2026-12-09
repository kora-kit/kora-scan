import 'package:brick_scan/features/codes/domain/code_actions.dart';

class MemoryCodeActions implements CodeActions {
  final List<String> copied = [];
  final List<String> shared = [];
  final List<String> opened = [];

  @override
  Future<void> copy(String text) async => copied.add(text);

  @override
  Future<void> share(String text) async => shared.add(text);

  @override
  Future<bool> openWebAddress(String address) async {
    opened.add(address);
    return true;
  }
}
