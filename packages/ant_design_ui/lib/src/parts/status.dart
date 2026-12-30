import 'package:flutter/widgets.dart';

import '../theme/colors.dart';

/// The status of something, which sets its colour.
///
/// {@category Feedback}
enum AntStatus {
  /// Nothing special; grey.
  neutral,

  /// In progress, or information; blue.
  processing,

  /// A success; green.
  success,

  /// A warning; orange.
  warning,

  /// An error; red.
  error,
}

/// The colours of [status]; null for a grey one.
AntTone? antStatusTone(AntColors c, AntStatus status) => switch (status) {
  AntStatus.neutral => null,
  AntStatus.processing => c.info,
  AntStatus.success => c.success,
  AntStatus.warning => c.warning,
  AntStatus.error => c.error,
};

/// The text of [text] for a screen reader; null when it isn't a [Text].
String? antWordsOf(Widget? text) =>
    text is Text ? text.data ?? text.textSpan?.toPlainText() : null;
