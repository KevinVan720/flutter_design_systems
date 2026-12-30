import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// Says [message] to a screen reader, on platforms that can.
void civicAnnounce(BuildContext context, String message) {
  if (!(MediaQuery.maybeSupportsAnnounceOf(context) ?? false)) return;
  unawaited(
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.maybeOf(context) ?? TextDirection.ltr,
    ),
  );
}
