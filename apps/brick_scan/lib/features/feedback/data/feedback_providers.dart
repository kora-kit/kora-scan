import 'package:brick_scan/features/export/data/export_providers.dart';
import 'package:brick_scan/features/feedback/data/device_feedback_outbox.dart';
import 'package:brick_scan/features/feedback/data/system_device_source.dart';
import 'package:brick_scan/features/feedback/data/ui_picture_workshop.dart';
import 'package:brick_scan/features/feedback/domain/device_source.dart';
import 'package:brick_scan/features/feedback/domain/feedback_channels.dart';
import 'package:brick_scan/features/feedback/domain/feedback_outbox.dart';
import 'package:brick_scan/features/feedback/domain/feedback_picture.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'feedback_providers.g.dart';

@Riverpod(keepAlive: true)
FeedbackOutbox feedbackOutbox(Ref ref) =>
    DeviceFeedbackOutbox(ref.watch(exportTargetProvider));

@Riverpod(keepAlive: true)
PictureWorkshop pictureWorkshop(Ref ref) => const UiPictureWorkshop();

@Riverpod(keepAlive: true)
DeviceSource deviceSource(Ref ref) => const SystemDeviceSource();

@Riverpod(keepAlive: true)
FeedbackChannels feedbackChannels(Ref ref) => const FeedbackChannels();
