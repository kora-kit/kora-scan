import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/sign/data/bridge_sign_repository.dart';
import 'package:brick_scan/features/sign/data/system_screen_posture.dart';
import 'package:brick_scan/features/sign/domain/screen_posture.dart';
import 'package:brick_scan/features/sign/domain/sign_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sign_providers.g.dart';

@Riverpod(keepAlive: true)
SignRepository signRepository(Ref ref) =>
    BridgeSignRepository(() => ref.read(scanEngineProvider.future));

@Riverpod(keepAlive: true)
ScreenPosture screenPosture(Ref ref) => const SystemScreenPosture();
