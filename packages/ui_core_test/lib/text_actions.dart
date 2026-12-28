/// A device that answers the text fields of a test, so that a page that has
/// left is let go.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers the text fields of every test of a file: nothing more can be done
/// with a chosen text.
///
/// Flutter's text field asks the device, as it is built, what other apps can
/// do with a chosen text. In a test nobody answers, and the question that waits
/// keeps the field, and the whole page it is on, to the end of the file. A file
/// of some hundred tests with a field in each grows to gigabytes
/// (https://github.com/flutter/flutter/issues/196291).
///
/// Call it once, in the `flutter_test_config.dart` of a package or at the start
/// of a file's `main`:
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
