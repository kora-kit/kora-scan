import 'dart:io';

import 'package:brick_scan/features/feedback/domain/device_source.dart';
import 'package:flutter/services.dart';

class SystemDeviceSource implements DeviceSource {
  const new();

  @override
  DeviceSystem read() => (
    appVersion: appBuildName ?? '',
    appBuild: appBuildNumber ?? '',
    platform: Platform.operatingSystem,
    osVersion: Platform.operatingSystemVersion,
  );
}

class MemoryDeviceSource implements DeviceSource {
  const new({
    this.appVersion = '1.0.0',
    this.appBuild = '1',
    this.platform = 'testos',
    this.osVersion = '1.2.3',
  });

  final String appVersion;
  final String appBuild;
  final String platform;
  final String osVersion;

  @override
  DeviceSystem read() => (
    appVersion: appVersion,
    appBuild: appBuild,
    platform: platform,
    osVersion: osVersion,
  );
}
