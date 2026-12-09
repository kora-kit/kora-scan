import 'package:brick_scan/features/documents/domain/page_look.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_look.g.dart';

@Riverpod(keepAlive: true)
class SessionLook extends _$SessionLook {
  @override
  PageLook? build() => null;

  PageLook? get look => state;

  set look(PageLook? look) => state = look;
}
