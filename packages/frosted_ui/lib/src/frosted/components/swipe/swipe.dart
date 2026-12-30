import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/face.dart';
import '../../parts/panel.dart';
import '../../theme.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';

/// The colours of a [FrostedSwipeAction].
enum FrostedSwipeTone {
  /// Grey.
  quiet,

  /// Dark, for the main action.
  accent,

  /// Red, for an action that loses something.
  destructive,
}

/// An action behind a row that can be swiped.
@immutable
class FrostedSwipeAction {
  /// An action with a [label] and an [icon].
  const FrostedSwipeAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tone = FrostedSwipeTone.quiet,
  });

  /// The label, also for a screen reader.
  final Widget label;

  /// The icon.
  final Widget icon;

  /// Called when it is pressed.
  final VoidCallback onPressed;

  /// Its colour.
  final FrostedSwipeTone tone;
}

/// A row with actions that a swipe to the side shows. Let go after half their
/// width, the row stays open. A press on the row or on an action closes it.
///
/// With [fullSwipe] a long swipe runs the first action. The arrow keys open the
/// row and Escape closes it, and a screen reader has the actions too.
///
/// With [initiallyOpen] the row is open at first, as a hint that it can be
/// swiped.
///
/// ```dart
/// FrostedSwipeActions(trailing: [FrostedSwipeAction(label: Text('Delete'), icon: Icon(FrostedGlyphs.delete), tone: FrostedSwipeTone.destructive, onPressed: delete)], fullSwipe: true, child: row)
/// ```
class FrostedSwipeActions extends StatelessWidget {
  /// A [child] with [leading] and [trailing] actions.
  const FrostedSwipeActions({
    required this.child,
    this.leading = const [],
    this.trailing = const [],
    this.fullSwipe = false,
    this.initiallyOpen = false,
    this.style,
    super.key,
  });

  /// The row.
  final Widget child;

  /// The actions at the start.
  final List<FrostedSwipeAction> leading;

  /// The actions at the end.
  final List<FrostedSwipeAction> trailing;

  /// Whether a long swipe runs the first action of that side.
  final bool fullSwipe;

  /// Whether the row is open at first, with the [trailing] actions, or the
  /// [leading] ones when there are no others.
  final bool initiallyOpen;

  static RawSwipeAction _behind(FrostedSwipeAction a) => RawSwipeAction(
    label: frostedPlainText(a.label) ?? '',
    onPressed: a.onPressed,
    isDestructiveAction: a.tone == FrostedSwipeTone.destructive,
    data: a,
  );

  /// Its style, over [FrostedComponentThemes.swipeActions], for the surface
  /// round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.swipeActions],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    var extent = FrostedChromeMetrics.swipeBlock;
    for (final action in [...leading, ...trailing]) {
      final text = TextPainter(
        text: TextSpan(
          text: upperCaseFor(
            frostedPlainText(action.label) ?? '',
            Localizations.maybeLocaleOf(context),
          ),
          style: context.frostedTheme.textTheme.overline,
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final required =
          text.width.ceilToDouble() + FrostedChromeMetrics.swipeGap + 12;
      if (required > extent) extent = required;
      text.dispose();
    }
    return ClipRect(
      // The row slides within its own lane: what it leaves behind goes under
      // the lane's start or end, never out over the page's gutter (ui_core
      // clips the actions only). The lane reaches as far as a tile's focus
      // ring along the swipe and is open above and below, as ui_core's strip
      // is, so no shadow is cut there.
      clipper: const _Lane(
        FrostedChromeMetrics.focusRingGap + FrostedChromeMetrics.focusRingWidth,
      ),
      // A pointer drags the row too: the open hand over it while it has acts
      // to show, open or shut (a part in the row that takes a press, and the
      // acts once shown, keep their own cursor).
      child: MouseRegion(
        cursor: leading.isEmpty && trailing.isEmpty
            ? MouseCursor.defer
            : SystemMouseCursors.grab,
        child: RawSwipeActions(
          startActions: [for (final a in leading) _behind(a)],
          endActions: [for (final a in trailing) _behind(a)],
          actionExtent: extent,
          fullSwipe: fullSwipe,
          fullSwipeFraction: FrostedChromeMetrics.swipeFull,
          initiallyOpen: initiallyOpen,
          actionBuilder: (tileContext, action, state) => _Tile(
            action.data! as FrostedSwipeAction,
            state.states,
            Directionality.of(context),
          ),
          // The tiles stand as tall as the row, so the row is at least a
          // target tall: the floor, 40.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: FrostedBreakpoints.hitTargetOf(context),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(
        IterableProperty<FrostedSwipeAction>(
          'leading',
          leading,
          defaultValue: const [],
        ),
      )
      ..add(
        IterableProperty<FrostedSwipeAction>(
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

class _Lane extends CustomClipper<Rect> {
  const _Lane(this.reach);

  final double reach;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-reach, -size.height, size.width + reach, 2 * size.height);

  // The clip itself, so a reader of the paint clip sees where it cuts.
  @override
  Rect getApproximateClipRect(Size size) => getClip(size);

  @override
  bool shouldReclip(_Lane old) => old.reach != reach;
}

/// An action: the icon above the label. It becomes paler while it is pressed.
class _Tile extends StatelessWidget {
  const _Tile(this.action, this.states, this.direction);

  final FrostedSwipeAction action;
  final Set<WidgetState> states;

  /// The reading direction of the page. The actions at the end are laid out in
  /// reverse, but their text isn't.
  final TextDirection direction;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final (
      Color ink,
      Color? fill,
      List<Gradient> gradients,
      Color? ring,
      Color? sheen,
      List<BoxShadow> shadows,
    ) = switch (action.tone) {
      FrostedSwipeTone.quiet => (
        t.colorScheme.textPrimary,
        t.glass.tint,
        const <Gradient>[],
        t.colorScheme.border,
        null,
        const <BoxShadow>[],
      ),
      FrostedSwipeTone.accent => (
        t.colorScheme.onButton,
        null,
        <Gradient>[t.colorScheme.buttonFill],
        null,
        t.colorScheme.buttonSheen,
        // Flat, as the other tones are: the tiles lie in the row's lane,
        // under its edges, where a button's drop was cut flat at their foot.
        const <BoxShadow>[],
      ),
      FrostedSwipeTone.destructive => (
        t.colorScheme.onDanger,
        t.colorScheme.danger,
        const <Gradient>[],
        null,
        t.colorScheme.buttonSheen,
        const <BoxShadow>[],
      ),
    };
    final face = FrostedGlass(
      material: FrostedMaterial.paint,
      radius: BorderRadius.circular(
        t.corner(RawCorner.medium, FrostedCorners.r14),
      ),
      color: fill,
      gradients: gradients,
      ring: ring,
      sheen: sheen,
      shadows: shadows,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: FrostedSpacing.s4,
        children: [
          IconTheme.merge(
            data: IconThemeData(size: FrostedIconSize.i20, color: ink),
            child: action.icon,
          ),
          frostedText(
            context,
            frostedUpper(
              action.label,
              locale: Localizations.maybeLocaleOf(context),
            ),
            t.textTheme.overline.c(ink),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
    return Padding(
      // The tiles lie in a row whose start is the row's edge.
      padding: const EdgeInsetsDirectional.only(
        end: FrostedChromeMetrics.swipeGap,
      ),
      child: Directionality(
        textDirection: direction,
        child: frostedRingFor(
          states,
          states.contains(WidgetState.pressed)
              ? Opacity(opacity: 0.7, child: face)
              : face,
          radius: t.corner(RawCorner.medium, FrostedCorners.r14),
        ),
      ),
    );
  }
}
