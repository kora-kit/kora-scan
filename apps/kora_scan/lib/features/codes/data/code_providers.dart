import 'package:kora_scan/features/codes/data/device_code_actions.dart';
import 'package:kora_scan/features/codes/domain/code_actions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'code_providers.g.dart';

@Riverpod(keepAlive: true)
CodeActions codeActions(Ref ref) => const DeviceCodeActions();
