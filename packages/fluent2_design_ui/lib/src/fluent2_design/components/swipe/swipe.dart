import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../styled.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// A button behind a row in [Fluent2SwipeActions].
///
/// ```dart
/// Fluent2SwipeAction(label: 'Archive', icon: Fluent2Icon(Fluent2Icons.archive), tone: Fluent2Tone.success, onPressed: archive)
/// ```
@immutable
class Fluent2SwipeAction {
  /// A button with [icon] and [label].
  const Fluent2SwipeAction({
    this.labelWidget,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tone = Fluent2Tone.informative,
  });

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// The icon.
  final Widget icon;

  /// Called when the button is pressed, or by a full swipe.
  final VoidCallback onPressed;

  /// The colour, such as [Fluent2Tone.danger] for deleting.
  final Fluent2Tone tone;
}

/// A row that the user swipes sideways to show buttons behind it, as in a mail
/// app. With a keyboard the arrow keys show them, and a screen reader offers
/// them as actions.
///
/// ```dart
/// Fluent2SwipeActions(leading: [Fluent2SwipeAction(label: 'Archive', icon: Fluent2Icon(Fluent2Icons.archive), tone: Fluent2Tone.success, onPressed: archive)], trailing: [Fluent2SwipeAction(label: 'Delete', icon: Fluent2Icon(Fluent2Icons.delete), tone: Fluent2Tone.danger, onPressed: delete)], child: row)
/// ```
class Fluent2SwipeActions extends StatelessWidget {
  /// Buttons behind [child].
  const Fluent2SwipeActions({
    required this.child,
    this.leading = const [],
    this.trailing = const [],
    this.fullSwipe = false,
    this.initiallyOpen = false,
    this.style,
    super.key,
  });

  /// The row. It needs a background, or the buttons show through.
  final Widget child;

  /// The buttons at the start, the one at the edge first.
  final List<Fluent2SwipeAction> leading;

  /// The buttons at the end, the one at the edge first.
  final List<Fluent2SwipeAction> trailing;

  /// Whether a long swipe, over 60% of the row, calls the button at the edge
  /// right away.
  final bool fullSwipe;

  /// Whether the buttons show at first, to hint that the row can be swiped.
  final bool initiallyOpen;

  /// The width of a button.
  static const double paneWidth = 80;

  static List<RawSwipeAction> _kit(List<Fluent2SwipeAction> acts) => [
    for (final a in acts)
      RawSwipeAction(
        label: a.label,
        onPressed: a.onPressed,
        isDestructiveAction: a.tone == Fluent2Tone.danger,
        data: a,
      ),
  ];

  /// Its style, over [Fluent2ComponentThemes.swipeActions], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.swipeActions],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    // The row slides inside its own bounds: the face moved aside is cut at
    // the row's start and end, never carried past the page's margin, and
    // only there, so a ring or shadow above and below stays whole. The whole row
    // shows the click cursor: it drags, and while it stands open a tap on
    // its strip shuts it (the row's own parts, absorbed while it is open,
    // show theirs when it is shut).
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: ClipRect(
        clipper: const _AlongTheRow(),
        child: RawSwipeActions(
          startActions: _kit(leading),
          endActions: _kit(trailing),
          actionExtent: paneWidth,
          fullSwipe: fullSwipe,
          // Fluent opens a row past 40% of its panes' width.
          openFraction: 0.4,
          initiallyOpen: initiallyOpen,
          actionBuilder: (context, action, state) => _Pane(
            action: action.data! as Fluent2SwipeAction,
            states: state.states,
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(
        IterableProperty<Fluent2SwipeAction>(
          'leading',
          leading,
          defaultValue: const [],
        ),
      )
      ..add(
        IterableProperty<Fluent2SwipeAction>(
          'trailing',
          trailing,
          defaultValue: const [],
        ),
      )
      ..add(FlagProperty('fullSwipe', value: fullSwipe, ifTrue: 'fullSwipe'))
      ..add(
        FlagProperty(
          'initiallyOpen',
          value: initiallyOpen,
          ifTrue: 'initiallyOpen',
        ),
      );
  }
}

class _Pane extends StatelessWidget {
  const _Pane({required this.action, required this.states});

  final Fluent2SwipeAction action;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final colors = t.tone(action.tone);
    final ink = colors.onSolid;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        ColoredBox(
          color: colors.solid,
          child: ClipRect(
            child: OverflowBox(
              minWidth: Fluent2SwipeActions.paneWidth,
              maxWidth: Fluent2SwipeActions.paneWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: t.spacing.xs,
                children: [
                  fluent2IconSlot(
                    action.icon,
                    size: Fluent2IconSize.i20,
                    color: ink,
                  ),
                  // Whole, 8 in from the pane's sides: drawn smaller where
                  // a large text size would run it past them, never cut.
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: t.spacing.s),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: fluent2Text(
                        action.labelWidget ?? Text(action.label),
                        maxLines: 1,
                        softWrap: false,
                        style: t.caption1Strong.c(ink),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (states.focused)
          const Positioned.fill(
            child: IgnorePointer(child: Fluent2FocusRing(radius: 0)),
          ),
      ],
    );
  }
}

// The row's clip: at its start and end only, open above and below by its own
// height. Its approximate rect is the clip itself, so a reader of the paint
// clip sees where it cuts.
class _AlongTheRow extends CustomClipper<Rect> {
  const _AlongTheRow();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -size.height, size.width, 2 * size.height);

  @override
  Rect getApproximateClipRect(Size size) => getClip(size);

  @override
  bool shouldReclip(_AlongTheRow oldClipper) => false;
}
