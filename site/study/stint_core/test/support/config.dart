import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// What every test of the site runs under: a device that answers its text
/// fields.
///
/// A field asks the device what other apps can do with a chosen text. In a test
/// nobody answers, and the question that waits keeps the field, and the whole
/// page it is on, to the end of the file: gigabytes, where a file opens every
/// page of every edition. A package takes this in its own
/// `test/flutter_test_config.dart`, as Flutter looks for that file no higher.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() {
    // A test without widgets has no fields, and no device to answer them.
    if (BindingBase.debugBindingType() == null) return;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          SystemChannels.processText,
          (_) async => const <String, String>{},
        );
  });
  await testMain();
}
