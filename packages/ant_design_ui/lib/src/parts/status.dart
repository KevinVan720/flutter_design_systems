import 'package:flutter/widgets.dart';

import '../theme/colors.dart';

/// How something stands: the colour of a tag and of a dot.
///
/// {@category Feedback}
enum AntStatus {
  /// Nothing to say; grey.
  neutral,

  /// It goes on; blue.
  processing,

  /// It worked; green.
  success,

  /// It needs care; orange.
  warning,

  /// It went wrong; red.
  error,
}

/// The tone of [status]; null for a grey one. Not exported.
AntTone? antStatusTone(AntColors c, AntStatus status) => switch (status) {
  AntStatus.neutral => null,
  AntStatus.processing => c.info,
  AntStatus.success => c.success,
  AntStatus.warning => c.warning,
  AntStatus.error => c.error,
};

/// [text] where it is one line of plain words, for a screen reader.
String? antWordsOf(Widget? text) =>
    text is Text ? text.data ?? text.textSpan?.toPlainText() : null;
