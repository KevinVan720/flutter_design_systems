import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'cap.dart';

/// Lays out a picker in a low window, as a phone on its side: the title, the
/// header and the buttons at the start, and the days beside them ([lay]). For
/// Frosted's own pickers.
class FrostedPickerSides extends InheritedWidget {
  /// Puts [title], [below] and [acts] beside the days of the picker in [child].
  const FrostedPickerSides({
    required this.room,
    required this.daysWidth,
    required this.title,
    required this.below,
    required this.acts,
    required super.child,
    super.key,
  });

  /// The height inside the padding of the dialog.
  final double room;

  /// The width of the days.
  final double daysWidth;

  /// The title; null for none.
  final Widget? title;

  /// What is below the header, such as a time; null for nothing.
  final Widget? below;

  /// The buttons, which always stay visible.
  final Widget acts;

  /// The space between the two sides.
  static const double gap = FrostedSpacing.s24;

  /// The one round [context]; null in a dialog of the usual kind.
  static FrostedPickerSides? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedPickerSides>();

  /// The height of a week so that six fit below the [weekdays], between that of
  /// a tap target and [most].
  double weekIn(
    BuildContext context, {
    required double weekdays,
    required double most,
  }) {
    final target = FrostedBreakpoints.hitTargetOf(context);
    return target >= most
        ? most
        : ((room - weekdays) / 6).clamp(target, most).toDouble();
  }

  /// Lays out the title, [head], [below] and the buttons at the start and
  /// [days] beside them. The start scrolls when it is too high, but the buttons
  /// stay.
  Widget lay(BuildContext context, {required Widget days, Widget? head}) {
    // Read and walked by the keyboard as in a card that stands upright: the
    // days before what follows them.
    Widget part(double order, Widget child) => FocusTraversalOrder(
      order: NumericFocusOrder(order),
      child: FocusTraversalGroup(
        policy: ReadingOrderTraversalPolicy(
          requestFocusCallback: FocusTraversalGroup.maybeOf(context)
              ?.requestFocusCallback,
        ),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          sortKey: OrdinalSortKey(order),
          child: child,
        ),
      ),
    );
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(
        requestFocusCallback: FocusTraversalGroup.maybeOf(context)
            ?.requestFocusCallback,
      ),
      child: SizedBox(
        height: room,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: FrostedSpacing.s16,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: FrostedSpacing.s16,
                        children: [
                          if (title != null || head != null)
                            part(
                              0,
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: FrostedSpacing.s8,
                                children: [?title, ?head],
                              ),
                            ),
                          if (below case final below?) part(2, below),
                        ],
                      ),
                    ),
                  ),
                  // Over a keyboard, stacked acts leave a field's height to
                  // what is typed.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: math.max(
                        0,
                        room - FrostedSpacing.s16 - frostedFieldHeight(context),
                      ),
                    ),
                    child: SingleChildScrollView(child: part(3, acts)),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: daysWidth,
              child: part(1, SingleChildScrollView(child: days)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool updateShouldNotify(FrostedPickerSides old) =>
      room != old.room ||
      daysWidth != old.daysWidth ||
      title != old.title ||
      below != old.below ||
      acts != old.acts;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('room', room))
      ..add(DoubleProperty('daysWidth', daysWidth));
  }
}

/// How much padding a dialog has round a picker, so that a row that scrolls can
/// reach its edge. For Frosted's own pickers.
class FrostedPickerInset extends InheritedWidget {
  /// Tells the picker in its child the [inset].
  const FrostedPickerInset({
    required this.inset,
    required super.child,
    super.key,
  });

  /// The padding at each side.
  final double inset;

  /// The padding round [context]; null outside of a dialog.
  static double? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedPickerInset>()?.inset;

  @override
  bool updateShouldNotify(FrostedPickerInset old) => inset != old.inset;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('inset', inset));
  }
}
