/// The intent with which the arrow keys move in a group.
library;

import 'package:flutter/widgets.dart';

import 'roving_focus.dart' show RawRovingFocusGroup;
import 'tabs.dart' show RawTabBar;
import 'toggle_group.dart' show RawSegmentedButton;

/// Where a [RawRovingFocusIntent] moves the focus.
///
/// {@category Accessibility}
enum RawRovingFocusMove {
  /// To the next enabled item.
  next,

  /// To the previous enabled item.
  previous,

  /// To the first enabled item.
  first,

  /// To the last enabled item.
  last,
}

/// The intent with which the arrow keys, Home and End move the focus in a [RawRovingFocusGroup], a [RawTabBar] or a
/// [RawSegmentedButton].
///
/// To change what a key does, put an [Actions] for this intent round the group. To add a key, put a [Shortcuts] for it
/// there.
///
/// ```dart
/// Actions(
///   actions: {RawRovingFocusIntent: DoNothingAction(consumesKey: false)},
///   child: RawTabBar(
///     controller: controller,
///     tabs: const [
///       RawTab(label: 'Inbox'),
///       RawTab(label: 'Sent'),
///     ],
///     tabBuilder: (context, tab, details) => Text(tab.label),
///   ),
/// )
/// ```
///
/// {@category Accessibility}
class RawRovingFocusIntent extends Intent {
  /// Moves the focus as [move] says.
  const RawRovingFocusIntent(this.move);

  /// Where the focus goes.
  final RawRovingFocusMove move;
}
