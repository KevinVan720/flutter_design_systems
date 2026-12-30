// A day's field and a time's typed as one (RawDateTimeField): typing goes on
// from the last segment of the day to the first of the time.
import 'package:flutter/widgets.dart';

/// A field typed in segments, as the field beside it sees it.
abstract interface class SegmentedField {
  /// Goes on typing in the first segment. [gap] is the text typed between the
  /// two fields.
  void typeFrom(String gap);

  /// Types [text] from the first segment on if all of it fits, and returns
  /// whether it does. With [dry] it only checks.
  bool insertFrom(String gap, String text, {bool dry = false});

  /// Moves the focus back to the last segment of this field.
  void typeBack();

  /// Its place on the screen.
  Rect get place;

  /// Whether a segment is empty.
  bool get isIncomplete;

  /// Takes a press at [position] on the screen, beside the segments: the focus
  /// goes to the first empty one, or else to the nearest.
  void pressBeside(Offset position);
}

/// Connects a date field and a time field, so that typing goes on from one to
/// the other.
class JoinedSegments extends InheritedWidget {
  /// Connects the [fields] in [child].
  const JoinedSegments({super.key, required this.fields, required super.child});

  /// The date field, then the time field. Each adds itself.
  final List<SegmentedField?> fields;

  /// The connected fields round [context]; null without any.
  static List<SegmentedField?>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<JoinedSegments>()?.fields;

  @override
  bool updateShouldNotify(JoinedSegments oldWidget) =>
      !identical(oldWidget.fields, fields);
}
