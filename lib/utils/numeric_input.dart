import 'package:flutter/widgets.dart';

/// Shared editing behavior for screens that use `CustomNumericKeypad`.
///
/// Keeps the input rules (single decimal point, leading zero handling and a
/// maximum length) in one place instead of duplicating them per screen.
mixin NumericInputState<T extends StatefulWidget> on State<T> {
  static const int _maxLength = 12;

  String inputText = '0';

  void onKeyPressed(String key) {
    setState(() {
      if (key == '.') {
        if (inputText.contains('.')) return;
        inputText = inputText.isEmpty ? '0.' : '$inputText.';
        return;
      }

      if (inputText == '0') {
        inputText = key;
      } else if (inputText.length < _maxLength) {
        inputText += key;
      }
    });
  }

  void onBackspace() {
    setState(() {
      inputText = inputText.length <= 1
          ? '0'
          : inputText.substring(0, inputText.length - 1);
    });
  }
}
