import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/archive/data/bridge_archive_repository.dart';
import 'package:brick_scan/features/archive/data/file_picker_archive_source.dart';
import 'package:brick_scan/features/archive/domain/archive_file_source.dart';
import 'package:brick_scan/features/archive/domain/archive_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'archive_providers.g.dart';

@Riverpod(keepAlive: true)
ArchiveRepository archiveRepository(Ref ref) =>
    BridgeArchiveRepository(() => ref.read(scanEngineProvider.future));

@Riverpod(keepAlive: true)
ArchiveFileSource archiveFileSource(Ref ref) => const FilePickerArchiveSource();
