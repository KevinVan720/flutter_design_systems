// A day's field and a time's typed as one (RawDateTimeField): typing goes on
// from the last segment of the day to the first of the time.
import 'package:flutter/widgets.dart';

/// A field typed in segments, as the field beside it reaches it.
abstract interface class SegmentedField {
  /// Typing goes on to the first segment; [gap] is the text typed between the
  /// two fields so far.
  void typeFrom(String gap);

  /// Types [text] from the first segment, if all of it fits. With [dry] it
  /// only says whether it does.
  bool insertFrom(String gap, String text, {bool dry = false});

  /// A Backspace in the empty first segment of the field after this one.
  void typeBack();

  /// Where it stands on the screen.
  Rect get place;

  /// Whether a segment of it is empty.
  bool get isIncomplete;

  /// A press at [position] on the screen, beside the segments: to the first
  /// empty one while there is one, else to the nearest.
  void pressBeside(Offset position);
}

/// Joins the fields below it.
class JoinedSegments extends InheritedWidget {
  /// Joins the [fields] below it.
  const JoinedSegments({super.key, required this.fields, required super.child});

  /// The day's field, then the time's; each puts itself in when it is built.
  final List<SegmentedField?> fields;

  /// The fields joined round [context]; null where a field stands alone.
  static List<SegmentedField?>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<JoinedSegments>()?.fields;

  @override
  bool updateShouldNotify(JoinedSegments oldWidget) =>
      !identical(oldWidget.fields, fields);
}
