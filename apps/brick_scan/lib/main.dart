import 'package:brick_scan/app/app.dart';
import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/src/rust/frb_generated.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  container.read(databaseKeyProvider.future).ignore();
  await RustLib.init();
  container.read(scanEngineProvider.future).ignore();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const BrickScanApp(),
    ),
  );
}
