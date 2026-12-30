import 'package:flutter/services.dart';

class BrowserPicker {
  static const MethodChannel _channel = MethodChannel('chatify/browser_picker');

  static Future<void> show() async {
    await _channel.invokeMethod('showBrowserPicker');
  }
}
