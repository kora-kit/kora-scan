import 'package:brick_scan/features/codes/domain/code_actions.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class DeviceCodeActions implements CodeActions {
  const new();

  @override
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  @override
  Future<void> share(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Future<bool> openWebAddress(String address) async {
    final uri = Uri.tryParse(address.trim());
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
      return false;
    }
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
