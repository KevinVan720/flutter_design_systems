/// Keeps the pages of finished tests from staying in memory.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers a request that each Flutter text field sends to the device, about
/// which apps can use selected text.
///
/// Without an answer, each text field in a test stays in memory with its whole
/// page until the file ends (https://github.com/flutter/flutter/issues/196291).
/// With hundreds of tests in a file, that is gigabytes.
///
/// Call it once in the `flutter_test_config.dart` of a package, or at the start
/// of `main`:
///
/// ```dart
/// Future<void> testExecutable(FutureOr<void> Function() testMain) async {
///   answerTextActions();
///   await testMain();
/// }
/// ```
void answerTextActions() {
  setUp(() {
    // A test without widgets has no fields, and no device to answer them.
    if (BindingBase.debugBindingType() == null) return;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.processText,
          (_) async => const <String, String>{},
        );
  });
}
