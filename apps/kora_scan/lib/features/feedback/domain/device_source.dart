typedef DeviceSystem = ({
  String appVersion,
  String appBuild,
  String platform,
  String osVersion,
});

abstract interface class DeviceSource {
  DeviceSystem read();
}
