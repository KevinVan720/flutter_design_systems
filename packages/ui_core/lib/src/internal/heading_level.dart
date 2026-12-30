/// The default level of a heading. Inside ui_core; not exported.
library;

import 'package:flutter/foundation.dart';

/// On Android 2, because TalkBack only finds headings with a level; null on
/// other platforms.
int? get rawHeadingLevel =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android ? 2 : null;
