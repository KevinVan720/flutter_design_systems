// Here the shader is not loaded before a test begins, as it is for the tests in
// the folder above.
import 'dart:async';

Future<void> testExecutable(FutureOr<void> Function() testMain) async =>
    testMain();
