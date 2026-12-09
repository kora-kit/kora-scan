import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/document_view/data/bridge_document_view_repository.dart';
import 'package:brick_scan/features/document_view/data/preferences_view_preferences.dart';
import 'package:brick_scan/features/document_view/data/system_text_outlet.dart';
import 'package:brick_scan/features/document_view/domain/document_view_repository.dart';
import 'package:brick_scan/features/document_view/domain/text_outlet.dart';
import 'package:brick_scan/features/document_view/domain/view_preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_view_providers.g.dart';

@Riverpod(keepAlive: true)
DocumentViewRepository documentViewRepository(Ref ref) =>
    BridgeDocumentViewRepository(() => ref.read(scanEngineProvider.future));

@Riverpod(keepAlive: true)
TextOutlet textOutlet(Ref ref) => const SystemTextOutlet();

@Riverpod(keepAlive: true)
ViewPreferences viewPreferences(Ref ref) => const PreferencesViewPreferences();
