/// The level of a heading that is given none. Inside ui_core; not exported.
library;

import 'package:flutter/foundation.dart';

/// TalkBack jumps from heading to heading only where they have a level: for
/// it, a heading without one is a text like any other. Other platforms take
/// the header flag alone; null there.
int? get rawHeadingLevel =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android ? 2 : null;
