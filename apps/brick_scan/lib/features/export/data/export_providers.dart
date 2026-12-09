import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/export/data/bridge_export_repository.dart';
import 'package:brick_scan/features/export/data/device_export_target.dart';
import 'package:brick_scan/features/export/data/preferences_export_store.dart';
import 'package:brick_scan/features/export/domain/export_options.dart';
import 'package:brick_scan/features/export/domain/export_repository.dart';
import 'package:brick_scan/features/export/domain/export_target.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'export_providers.g.dart';

@Riverpod(keepAlive: true)
ExportRepository exportRepository(Ref ref) =>
    BridgeExportRepository(() => ref.read(scanEngineProvider.future));

@Riverpod(keepAlive: true)
ExportTarget exportTarget(Ref ref) => const DeviceExportTarget();

@Riverpod(keepAlive: true)
ExportPreferences exportPreferences(Ref ref) => const PreferencesExportStore();
