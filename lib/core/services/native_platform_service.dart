import 'package:flutter/services.dart';

class NativePlatformService {
  const NativePlatformService._();

  static const _channel = MethodChannel('todo_app/native');

  static Future<String?> localTimezone() async {
    try {
      return _channel.invokeMethod<String>('localTimezone');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  static Future<void> shareText(String text) async {
    try {
      await _channel.invokeMethod<void>('shareText', {'text': text});
    } on PlatformException {
      await Clipboard.setData(ClipboardData(text: text));
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }
}
