import 'package:brick_scan/features/codes/data/device_code_actions.dart';
import 'package:brick_scan/features/codes/domain/code_actions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'code_providers.g.dart';

@Riverpod(keepAlive: true)
CodeActions codeActions(Ref ref) => const DeviceCodeActions();
