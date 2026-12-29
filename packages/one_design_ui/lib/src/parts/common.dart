import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/fading.dart';
import '../face/face.dart';
import '../face/glow.dart';
import '../face/ground.dart';
import '../face/soft.dart';
import '../face/surface.dart';
import '../theme/colors.dart';
import '../theme/feel.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show OneFootScope;

// What every part shares. Not exported.

/// Where the outline of keyboard focus stands on a piece whose neighbours lie
/// close to it, or that ends at the edge of a card: inside it.
const double oneInside = -3;

/// Whether the pieces under it stand close together: in a bar of tools, a row
/// of pages. Not exported.
class OneTight extends InheritedWidget {
  /// The pieces in [child] stand close together.
  const OneTight({super.key, required super.child});

  /// Whether those at [context] do.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneTight>() != null;

  @override
  bool updateShouldNotify(OneTight old) => false;
}

/// One part at its states: its style, its feel and what its states say.
class OnePart {
  /// The part whose styles are [layers] (the first wins), in [states].
  OnePart(BuildContext context, List<OneStyle?> layers, this.states)
    : _layers = layers,
      theme = OneTheme.of(context),
      look = RawStyleOf(layers, states),
      direction = Directionality.of(context),
      ground = OneGround.of(context),
      isTight = OneTight.of(context),
      isStrong = MediaQuery.maybeHighContrastOf(context) ?? false {
    feel = oneFeelOf(context, style: look);
  }

  final List<OneStyle?> _layers;

  /// Its states.
  final Set<WidgetState> states;

  /// The theme round it.
  final OneThemeData theme;

  /// Its style read at [states].
  final RawStyleOf look;

  /// The reading direction.
  final TextDirection direction;

  /// What it stands on.
  final OneGroundKind ground;

  /// Whether its neighbours leave no room for a line round it.
  final bool isTight;

  /// Whether the system asks for more contrast.
  final bool isStrong;

  /// How solid a part is: one that can't be used lets most of its ground
  /// through.
  double get opacity => isDisabled ? 0.4 : 1;

  /// Its feel.
  late final OneFeel feel;

  /// A grey [fill] of a part that can't be used: half gone into its ground.
  Color faded(Color fill) => Color.lerp(
    fill,
    ground.isPage ? colors.page : ground.cardColor(colors),
    0.5,
  )!;

  /// The look's colours.
  OneColors get colors => theme.colors;

  /// Its accent: the feel's, or the theme's.
  Color get accent => feel.accent ?? colors.accent;

  /// Words and icons on [accent].
  Color get onAccent =>
      feel.onAccent ??
      (feel.accent == null ? colors.onAccent : oneOn(feel.accent!));

  /// Words in the accent, dark enough (in the dark look, light enough) to read.
  Color get accentInk => feel.accent == null
      ? colors.accentInk
      : OneColors.inkOf(feel.accent!, brightness: colors.brightness);

  /// Under a pointer.
  bool get isHovered => states.contains(WidgetState.hovered);

  /// Under a press.
  bool get isPressed => states.contains(WidgetState.pressed);

  /// Under a pointer or a press.
  bool get isOver => !isDisabled && (isHovered || isPressed);

  /// Keyboard focus on it.
  bool get isFocused => states.contains(WidgetState.focused) && !isDisabled;

  /// Chosen, or on.
  bool get isSelected => states.contains(WidgetState.selected);

  /// Off.
  bool get isDisabled => states.contains(WidgetState.disabled);

  /// Wrong.
  bool get isError => states.contains(WidgetState.error);

  /// [own] at the theme's density.
  double height(double own) => theme.density.height(own, least: 20);

  /// [own] with the line and the shadows of the style alone, where a part puts
  /// the rest of it on by itself.
  OneFace rimmed(OneFace own) {
    final color = look.sideColor;
    return own.copyWith(
      rim:
          look.side ??
          (color == null
              ? null
              : BorderSide(
                  color: color,
                  width: own.edgeWidth > 0 ? own.edgeWidth : 1,
                )),
      shadows: look.shadows,
    );
  }

  /// The room at the sides of a field's words: a field on a line begins and ends
  /// with it, one in the box that a style draws stands off it.
  double get fieldInset {
    final side = look.side, shadows = look.shadows;
    final isBoxed =
        side != null && side.style != BorderStyle.none ||
        shadows != null && shadows.isNotEmpty;
    return isBoxed ? 12 : 0;
  }

  /// [face], a field's, with the line of the style. Where the style has one line
  /// for every state, focus and what is wrong keep their colour on it: [says],
  /// [width] wide where the style takes the line away.
  OneFace rimmedField(
    OneFace face, {
    required Color? says,
    required double width,
  }) {
    final own = rimmed(face);
    final rim = own.rim;
    if (rim == null || says == null) return own;
    // Without a line and without a ground of its own it is part of what stands
    // round it, which has the frame: in no state does it draw one more.
    if (rim.style == BorderStyle.none && look.backgroundColor?.a == 0) {
      return own;
    }
    final rest = RawStyleOf(
      _layers,
      states.difference(const {WidgetState.focused, WidgetState.error}),
    );
    if (rest.side != look.side || rest.sideColor != look.sideColor) return own;
    return own.copyWith(
      rim: BorderSide(
        color: says,
        width: rim.style == BorderStyle.none ? width : rim.width,
      ),
    );
  }

  /// [own] with what the style and the feel give, with [rim] the style's line
  /// and shadows too, and the outline of keyboard focus.
  OneFace face(OneFace own, {bool rim = true}) {
    final given = look.borderRadius?.resolve(direction).topLeft.x;
    final face = own.copyWith(
      fill: look.backgroundColor,
      radius: given ?? own.radius * feel.corners!,
      smooth: own.smooth * feel.smooth!,
      line: isFocused ? 1 : null,
      lineGap: isTight && own.lineGap > oneInside ? oneInside : null,
      edge: isStrong && own.edge == null && own.opacity == 1
          ? colors.rule
          : null,
      edgeWidth: isStrong && own.edge == null ? 1 : null,
    );
    return rim ? rimmed(face) : face;
  }

  /// The words' colour: the style's, or [own].
  Color ink(Color own) =>
      isDisabled ? colors.inkOff : look.foregroundColor ?? own;

  /// An icon's colour: the style's, or [own].
  Color iconInk(Color own) => isDisabled
      ? colors.inkOff
      : look.iconColor ?? look.foregroundColor ?? own;

  /// The words' style: [own] with the style's over it, in [ink].
  TextStyle text(TextStyle own, Color ink) {
    final given = look.textStyle;
    // A colour in the style's words counts where it sets none for the part.
    final color = isDisabled || look.foregroundColor != null
        ? ink
        : given?.color ?? ink;
    return own.merge(given).copyWith(color: color);
  }

  /// The room inside: the style's, or [own] at the theme's density.
  EdgeInsets padding(EdgeInsetsGeometry own) =>
      look.padding(direction) ?? own.resolve(direction);

  /// The pointer's shape over it.
  static MouseCursor? cursor(List<OneStyle?> layers, {bool enabled = true}) =>
      RawStyleOf(layers, {if (!enabled) WidgetState.disabled}).mouseCursor;

  /// A piece with [own] as this part's face; without the [rim] of the style on
  /// what is no box of its own, and without the [ring] of keyboard focus on what
  /// shows it otherwise. One that [isQuiet] has a chosen one beside it.
  Widget surface(
    OneFace own, {
    bool rim = true,
    bool ring = true,
    bool washes = true,
    bool sinks = false,
    bool isQuiet = false,
    Color? wash,
    Widget? child,
    Color? foreground,
    Widget Function(BuildContext context, Color foreground)? builder,
  }) => OneSurface(
    face: ring ? face(own, rim: rim) : face(own, rim: rim).copyWith(line: 0),
    states: states,
    feel: feel,
    washes: washes,
    sinks: sinks,
    isQuiet: isQuiet,
    wash: wash,
    foreground: foreground,
    builder: builder,
    child: child,
  );
}

// How much of the page lies over what goes under the buttons at its top, from the
// top of the window down.
const _wayOut = [
  (0.0, 1.0),
  (0.1, 1.0),
  (0.16, 0.95),
  (0.29, 0.84),
  (0.39, 0.73),
  (0.48, 0.58),
  (0.65, 0.38),
  (0.81, 0.22),
  (0.92, 0.08),
  (1.0, 0.0),
];

/// Paints how what scrolls goes out into [page] under the buttons at the top, in
/// [box]; [shown] from 0 to 1.
void onePaintWayOut(Canvas canvas, Rect box, Color page, double shown) =>
    onePaintRows(canvas, box, [
      for (final (at, share) in _wayOut) (at, _thin(page, share * shown)),
    ]);

/// How a page goes out under what floats at its foot: it begins well over it,
/// and hardly to be seen. It takes the lowest [share] of a page that looks like
/// [ground].
class OneFootFade extends Decoration {
  /// The lowest [share] of [ground].
  const OneFootFade(this.ground, {this.share = 0.2, this.under = 0});

  /// The page's colours.
  final OneGroundLook ground;

  /// How much of the page's height it takes.
  final double share;

  /// How much of the page's height lies under it, behind a keyboard.
  final double under;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) =>
      _FootFadePainter(this);

  @override
  bool operator ==(Object other) =>
      other is OneFootFade &&
      other.ground == ground &&
      other.share == share &&
      other.under == under;

  @override
  int get hashCode => Object.hash(ground, share, under);
}

class _FootFadePainter extends BoxPainter {
  _FootFadePainter(this.fade);

  final OneFootFade fade;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) =>
      onePaintRows(canvas, offset & configuration.size!, [
        for (final (i, much) in const [0.0, 0.1, 0.38, 0.78, 0.95].indexed)
          (
            i / 4,
            _thin(
              fade.ground.at(1 - fade.under - fade.share * (1 - i / 4)),
              much,
            ),
          ),
      ]);
}

Color _thin(Color color, double much) =>
    color.withValues(alpha: color.a * much);

/// The face of a card or a group of rows on what [part] stands on.
OneFace oneCardFace(OnePart part) => OneFace(
  fill: part.ground.cardColor(part.colors),
  smooth: OneFace.running,
  lift: part.ground == OneGroundKind.glow ? OneLift.slight : OneLift.none,
);

/// The room a field keeps round the line being typed on as the page scrolls to
/// it: clear of what floats at the page's foot. Not exported.
EdgeInsets oneRoomRoundLine(BuildContext context) =>
    const EdgeInsets.all(20) +
    EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom);

/// Says that the parts in [child] stand at the foot of a page, over it: a button
/// is large there, and one that [isAlone] has a shadow. Not exported.
class OneAtFoot extends InheritedWidget {
  /// Tells [child].
  const OneAtFoot({super.key, this.isAlone = true, required super.child});

  /// Whether nothing stands beside it.
  final bool isAlone;

  static OneAtFoot? _at(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneAtFoot>();

  /// Whether [context] is at a page's foot.
  static bool of(BuildContext context) => _at(context) != null;

  /// Whether [context] is there by itself.
  static bool isAloneAt(BuildContext context) => _at(context)?.isAlone ?? false;

  @override
  bool updateShouldNotify(OneAtFoot old) => isAlone != old.isAlone;
}

/// Keeps the notes of a page clear of [child], which stays where it is.
///
/// A [RawToasterKeepClear] round [child] itself would take it along with a bar
/// that leaves under it. Not exported.
class OneKeepsClear extends StatelessWidget {
  /// Keeps them clear of [child].
  const OneKeepsClear({super.key, required this.child});

  /// What stands at the page's foot.
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    clipBehavior: Clip.none,
    children: [
      const Positioned.fill(
        child: RawToasterKeepClear(child: SizedBox.expand()),
      ),
      child,
    ],
  );
}

/// [child], a sheet over the page, as if no bar of places stood under it: it
/// goes over the bar to the window's foot. Not exported.
///
/// A sheet of ui_core's stands on the bar that the nearest toaster keeps clear,
/// and this one keeps nothing clear.
class OneOverBar extends StatelessWidget {
  /// Puts [child] over the bar.
  const OneOverBar({super.key, required this.child});

  /// What the sheet's route draws.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawToaster(
    focusShortcut: null,
    toastBuilder: (context, details) => const SizedBox.shrink(),
    child: child,
  );
}

/// The route of a sheet at the window's foot. Not exported.
class OneBottomRoute<T> extends RawBottomSheetRoute<T> with OneRouteFade<T> {
  /// Shows what [builder] builds.
  OneBottomRoute({
    required super.builder,
    super.snapSizes,
    super.useSafeArea,
    super.dialogFrom,
    super.barrierDismissible,
    super.barrierColor,
    super.semanticLabel,
  }) : super(
         // Over the navigation bar, as on every phone.
         coversNavigationBar: true,
         motion: OneMotion.sheet,
       );

  // At the foot it doesn't fade, and is built as if it did: what is typed in it
  // stays when it goes to the middle of a window that grows.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final built = super.buildTransitions(
      context,
      animation,
      secondaryAnimation,
      child,
    );
    return built is OneFading
        ? built
        : OneFading(opacity: kAlwaysCompleteAnimation, child: built);
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => OneOverBar(
    child: super.buildPage(context, animation, secondaryAnimation),
  );
}

/// White or black, whichever shows better on [color].
Color oneOn(Color color) => color.computeLuminance() > 0.42
    ? const Color(0xFF000000)
    : const Color(0xFFFFFFFF);

/// Words and icons in one colour.
Widget oneWords(
  Widget child, {
  required TextStyle style,
  Color? icon,
  double? iconSize,
  int? maxLines,
  TextAlign? textAlign,
}) => IconTheme.merge(
  data: IconThemeData(color: icon ?? style.color, size: iconSize),
  child: DefaultTextStyle(
    style: style,
    maxLines: maxLines,
    textAlign: textAlign,
    overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
    child: child,
  ),
);

/// Words that change colour with their part, never at once.
class OneWords extends StatefulWidget {
  /// [child] in [style].
  const OneWords({
    super.key,
    required this.style,
    this.maxLines,
    this.textAlign,
    this.iconSize,
    required this.child,
  });

  /// The words' style; its colour is the icons' too.
  final TextStyle style;

  /// The most lines they take.
  final int? maxLines;

  /// How they stand.
  final TextAlign? textAlign;

  /// How large the icons among them are.
  final double? iconSize;

  /// The words.
  final Widget child;

  @override
  State<OneWords> createState() => _OneWordsState();
}

class _OneWordsState extends State<OneWords> {
  OneColors? _colors;

  @override
  Widget build(BuildContext context) {
    // From light to dark the page turns at once, and the words with it: a slow
    // turn would show them white on white.
    final colors = OneTheme.of(context).colors;
    final turned = _colors != null && _colors != colors;
    _colors = colors;
    final maxLines = widget.maxLines;
    final time = oneTimed(
      OneMotion.colour,
      RawMotionScope.of(context),
      effects: true,
    );
    return AnimatedDefaultTextStyle(
      duration: turned ? Duration.zero : time.duration,
      curve: time.curve,
      style: widget.style,
      maxLines: maxLines,
      textAlign: widget.textAlign,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
      child: Builder(
        builder: (context) => IconTheme.merge(
          data: IconThemeData(
            color: DefaultTextStyle.of(context).style.color,
            size: widget.iconSize,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// How high a field of one line on a page is: every one the same, with a button at
/// its end and without. Not exported.
double oneFieldHeight(BuildContext context, OnePart part) {
  final words = part.theme.textTheme.body;
  return math.max(
    part.height(
      RawTapTargets.of(context).inputOn() == RawInput.touch ? 44 : 36,
    ),
    MediaQuery.textScalerOf(context).scale(words.fontSize!) * words.height! +
        12,
  );
}

/// How high one line of words in [style] is at [context]'s text size.
double oneLineHeight(BuildContext context, TextStyle style) {
  final line = TextPainter(
    text: TextSpan(text: '0', style: style),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final height = line.height;
  line.dispose();
  return height;
}

/// [style] at [weight], in a typeface with one axis for it too.
TextStyle oneWeight(TextStyle style, double weight) => style.copyWith(
  fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
  fontVariations: style.fontVariations == null
      ? null
      : [FontVariation.weight(weight)],
);

/// A number on its way: [builder] draws it as it goes to [value], from
/// wherever it is. Not exported.
class OneSprung extends StatefulWidget {
  /// [value], moved by [motion].
  const OneSprung({
    super.key,
    required this.value,
    required this.motion,
    this.effects = false,
    required this.builder,
    this.child,
  });

  /// Where it goes.
  final double value;

  /// How it goes there.
  final RawMotion motion;

  /// Whether it is a colour or an opacity, which Reduce Motion lets change,
  /// and not a place or a size, which it doesn't.
  final bool effects;

  /// Draws it.
  final ValueWidgetBuilder<double> builder;

  /// What doesn't change with it.
  final Widget? child;

  @override
  State<OneSprung> createState() => _OneSprungState();
}

class _OneSprungState extends State<OneSprung>
    with SingleTickerProviderStateMixin {
  late final AnimationController _at = AnimationController.unbounded(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(OneSprung old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      final mode = RawMotionScope.of(context);
      widget.motion.drive(
        _at,
        widget.value,
        mode: widget.effects || mode == RawMotionMode.full
            ? mode
            : RawMotionMode.off,
        effects: widget.effects,
      );
    }
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _at,
    builder: (context, child) => widget.builder(context, _at.value, child),
    child: widget.child,
  );
}

/// The soft disc round something small while a finger holds it: a box, a ring, a
/// switch's knob. Not exported.
class OneHalo extends StatelessWidget {
  /// A disc of [size] behind [child], while [shows].
  const OneHalo({
    super.key,
    required this.part,
    required this.shows,
    this.size = 30,
    required this.child,
  });

  /// The part it belongs to.
  final OnePart part;

  /// Whether it is there.
  final bool shows;

  /// How wide it is.
  final double size;

  /// What it goes round.
  final Widget child;

  @override
  Widget build(BuildContext context) => OneSprung(
    value: shows && !part.isDisabled ? 1 : 0,
    motion: shows ? OneMotion.pressIn : OneMotion.pressOut,
    effects: true,
    builder: (context, t, child) => CustomPaint(
      painter: _HaloPainter(
        part.colors.wash.withValues(
          alpha: part.colors.wash.a * t.clamp(0.0, 1.0) * part.feel.press!,
        ),
        size,
      ),
      child: child,
    ),
    child: child,
  );
}

class _HaloPainter extends CustomPainter {
  const _HaloPainter(this.color, this.size);

  final Color color;
  final double size;

  @override
  void paint(Canvas canvas, Size box) {
    if (color.a < 0.002) return;
    canvas.drawCircle(
      box.center(Offset.zero),
      size / 2,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_HaloPainter old) =>
      color != old.color || size != old.size;
}

/// A pressable part: its target is at least what a finger or a pointer needs,
/// round [child]'s face.
class OnePressable extends StatelessWidget {
  /// A target round [child].
  const OnePressable({
    super.key,
    this.minSize,
    this.alignment = AlignmentDirectional.center,
    this.merges = true,
    required this.child,
  });

  /// Whether a screen reader hears all that is in it as one. A row with a
  /// control in it doesn't: it is as high as a target by itself, and has no
  /// room round it.
  final bool merges;

  /// The least target; the app's when null.
  final Size? minSize;

  /// Where the face stands in a larger target.
  final AlignmentGeometry alignment;

  /// The face.
  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
    // The room round a target takes a press anywhere in it, and so does a row.
    behavior: merges ? HitTestBehavior.deferToChild : HitTestBehavior.opaque,
    onPointerDown: (_) {
      OnePressedPlace._note(context);
      OneRowPress._take(context);
    },
    child: merges
        ? RawTapTargetPadding(
            minSize: minSize,
            alignment: alignment,
            child: child,
          )
        : child,
  );
}

/// Where the part stands that was pressed a moment ago: on a wide window what
/// opens from it opens beside it. Not exported.
abstract final class OnePressedPlace {
  static Rect? _place;
  static final Stopwatch _since = Stopwatch();

  static void _note(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    _place = box.localToGlobal(Offset.zero) & box.size;
    _since
      ..reset()
      ..start();
  }

  /// Its place in the window; null when nothing was pressed just now.
  static Rect? get now {
    if (_place != null && _since.elapsedMilliseconds < 1500) return _place;
    // With the keyboard it is what has the focus.
    final focus = FocusManager.instance.primaryFocus;
    return focus is FocusScopeNode ||
            FocusManager.instance.highlightMode !=
                FocusHighlightMode.traditional
        ? null
        : focus?.rect;
  }
}

/// The least height a dialog's or a sheet's content scrolls in by itself: a
/// field with its name, at the reader's text size.
double oneFieldRoom(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(40) + 40;

/// The buttons at the foot of a dialog or a sheet: words side by side with a
/// short line between two of them, or each on a line of its own where they have
/// no room. Null when there are none.
Widget? oneFoot(List<Widget> actions, {double gap = 10}) => actions.isEmpty
    ? null
    // Lines part them.
    : OneTight(
        child: _Foot(gap: gap, actions: actions),
      );

class _Foot extends StatefulWidget {
  const _Foot({required this.gap, required this.actions});

  final double gap;
  final List<Widget> actions;

  @override
  State<_Foot> createState() => _FootState();
}

class _FootState extends State<_Foot> {
  bool _stacked = false;

  @override
  Widget build(BuildContext context) => OneFootScope(
    child: Padding(
      padding: EdgeInsets.only(top: widget.gap),
      child: RawActionBar(
        spacing: 9,
        overflowSpacing: 0,
        expanded: true,
        onStackedChanged: (stacked) => setState(() => _stacked = stacked),
        children: [
          for (final (i, action) in widget.actions.indexed)
            if (i == 0)
              action
            else
              Stack(
                fit: StackFit.passthrough,
                clipBehavior: Clip.none,
                alignment: AlignmentDirectional.centerStart,
                children: [
                  action,
                  // In the middle of the room between the two.
                  if (!_stacked)
                    const PositionedDirectional(
                      start: -5,
                      top: 0,
                      bottom: 0,
                      child: Center(child: OneSplit(height: 16)),
                    ),
                ],
              ),
        ],
      ),
    ),
  );
}

/// The short upright line before a switch, and between two buttons of a
/// dialog. Not exported.
class OneSplit extends StatelessWidget {
  /// A line [height] high.
  const OneSplit({super.key, this.height = 22});

  /// How high it is.
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 1,
    height: height,
    child: ColoredBox(color: OneTheme.of(context).colors.split),
  );
}

/// [style] without its face and its corner, which are the whole part's: for
/// the rows and items on it.
OneStyle? oneItemStyle(OneStyle? style) => style?.copyWith(
  backgroundColor: const WidgetStatePropertyAll(null),
  borderRadius: const WidgetStatePropertyAll(null),
  padding: const WidgetStatePropertyAll(null),
  minimumSize: const WidgetStatePropertyAll(null),
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);

/// One run of Tab's stops, in the app's own way of going to them: the bar at a
/// page's top is one, and what goes by under it another. Sorted by their
/// places alone, the rows that have gone up behind the bar would come before
/// it, and its buttons between two rows. Not exported.
class OneTabRun extends StatelessWidget {
  /// Round a box or a sliver.
  const OneTabRun({super.key, required this.child});

  /// What Tab goes through as one.
  final Widget child;

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    policy: ReadingOrderTraversalPolicy(
      requestFocusCallback: FocusTraversalGroup.maybeOf(context)
          ?.requestFocusCallback,
    ),
    child: child,
  );
}

/// A row that something in it can be pressed for itself: a switch, a button.
/// That one shows the press then, and the row does not. Not exported.
class OneRowPress extends StatefulWidget {
  /// Builds the row.
  const OneRowPress({super.key, required this.builder});

  /// The row, and the states it shows of those it has.
  final Widget Function(
    BuildContext context,
    Set<WidgetState> Function(Set<WidgetState> states) own,
    Widget Function(Widget child) inside,
  )
  builder;

  static void _take(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_InRowPress>()?.row._isTaken = true;

  @override
  State<OneRowPress> createState() => _OneRowPressState();
}

class _OneRowPressState extends State<OneRowPress> {
  // Whether the press now going down began on something in the row, and
  // whether the last one did. The innermost hears of it first, and the row's
  // own button asks once all have.
  bool _isTaken = false, _wasTaken = false;

  Set<WidgetState> _own(Set<WidgetState> states) =>
      _wasTaken ? ({...states}..remove(WidgetState.pressed)) : states;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) {
      _wasTaken = _isTaken;
      _isTaken = false;
    },
    child: widget.builder(
      context,
      _own,
      (child) => _InRowPress(row: this, child: child),
    ),
  );
}

class _InRowPress extends InheritedWidget {
  const _InRowPress({required this.row, required super.child});

  final _OneRowPressState row;

  @override
  bool updateShouldNotify(_InRowPress old) => false;
}

/// Tells a field that it stands in a row, whose own line is under it. Not
/// exported.
class OneInRow extends InheritedWidget {
  /// Tells [child].
  const OneInRow({super.key, required super.child});

  /// Whether [context] is in a row.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OneInRow>() != null;

  @override
  bool updateShouldNotify(OneInRow old) => false;
}

/// [style], a theme's, without its line and its shadows: for what has no box to
/// put them round, such as a button of words alone. Not exported.
OneStyle? oneBoxlessStyle(OneStyle? style) => style?.copyWith(
  sideColor: const WidgetStatePropertyAll(null),
  side: const WidgetStatePropertyAll(null),
  shadows: const WidgetStatePropertyAll(null),
);
