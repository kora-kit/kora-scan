import 'package:brick_scan/app/engine_providers.dart';
import 'package:brick_scan/features/print/data/bridge_print_repository.dart';
import 'package:brick_scan/features/print/data/system_page_printer.dart';
import 'package:brick_scan/features/print/domain/page_printer.dart';
import 'package:brick_scan/features/print/domain/print_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'print_providers.g.dart';

@Riverpod(keepAlive: true)
PrintRepository printRepository(Ref ref) =>
    BridgePrintRepository(() => ref.read(scanEngineProvider.future));

@Riverpod(keepAlive: true)
PagePrinter pagePrinter(Ref ref) => const SystemPagePrinter();
