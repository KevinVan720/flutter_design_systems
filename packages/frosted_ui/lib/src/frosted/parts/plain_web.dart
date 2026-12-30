/// How the page is drawn on the web.
library;

import 'package:flutter/foundation.dart';

/// Whether this is a web build without WebAssembly, where shapes with special
/// corners are slow. A test can change it.
bool frostedWithoutWasm = kIsWeb && !kIsWasm;

/// Whether this is a web build. A test can change it.
bool frostedOnWeb = kIsWeb;
