import 'package:kora_scan/features/incoming/data/channel_incoming_files.dart';
import 'package:kora_scan/features/incoming/domain/incoming_files.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'incoming_providers.g.dart';

@Riverpod(keepAlive: true)
IncomingFiles incomingFiles(Ref ref) => ChannelIncomingFiles();
