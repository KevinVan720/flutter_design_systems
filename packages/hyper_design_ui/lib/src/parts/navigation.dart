import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/fading.dart';
import '../face/ground.dart';
import '../face/scene.dart';
import '../face/surface.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'app_bar.dart' show hyperWideWidth;
import 'button.dart';
import 'common.dart';
import 'edge_fade.dart';
import 'kit.dart';
import 'pill_row.dart';
import 'places.dart';

/// One place of a [HyperScaffold].
///
/// {@category Navigation}
@immutable
class HyperDestination {
  /// A place shown as [icon] and [label].
  const HyperDestination({
    required this.icon,
    required this.label,
    this.badge,
    this.badgeLabel,
  });

  /// Its icon: a filled one.
  final Widget icon;

  /// Its name.
  final String label;

  /// A short count: on the icon in the bar, after the name in the list.
  final String? badge;

  /// What a screen reader says for [badge]: "3 unread" for a 3. The badge
  /// itself when null.
  final String? badgeLabel;

  // The name and the count, as a screen reader says them.
  String get _spoken =>
      badge == null ? label : '$label, ${badgeLabel ?? badge}';
}

/// An app's places round its pages: a floating bar on a phone, a list at the
/// side of a wide window.
///
/// The list can be put away; a small bar at the top takes its place then, as it
/// does from the start on a tablet held upright.
///
/// ```dart
/// HyperScaffold(
///   destinations: const [
///     HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
///     HyperDestination(icon: HyperIcon(HyperIcons.checklist), label: 'Tasks'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (index) => setState(() => place = index),
///   floatingAction: HyperFloatingActionButton(
///     icon: const HyperIcon(HyperIcons.add),
///     semanticLabel: 'New task',
///     onPressed: add,
///   ),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class HyperScaffold extends StatefulWidget {
  /// The [destinations] round [body].
  const HyperScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.floatingAction,
    this.sideActions = const [],
    this.sideChildren = const [],
    this.showNavigation = true,
    this.bar,
    this.backdrop,
    this.style,
  });

  /// The places, in order.
  final List<HyperDestination> destinations;

  /// Which is open.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The open page. Under a phone's bar it runs on, with the bar's height in
  /// its [MediaQueryData.padding]. It stands over a phone's keyboard, which
  /// covers the bar.
  final Widget body;

  /// The app's main action, beside a phone's bar: a
  /// `HyperFloatingActionButton`. A wide window has room for it on the page.
  final Widget? floatingAction;

  /// Buttons at the top of the list at the side.
  final List<Widget> sideActions;

  /// What stands under the places in the list at the side: an app's projects,
  /// its folders.
  final List<Widget> sideChildren;

  /// Whether the bar shows on a phone; it goes away where a page is open over
  /// the place.
  final bool showNavigation;

  /// Whether a phone's bar floats or stands at the foot;
  /// [HyperThemeData.bar] when null.
  final HyperBarPlace? bar;

  /// The ground of the open page, behind the bar and the list at the side too;
  /// the look's plain page when null. Everything on it is glass, as
  /// [HyperScene] says.
  final HyperBackdrop? backdrop;

  /// The places' look over [HyperThemeData.navigationStyle]: the levers, the
  /// words, the icons and the cursor; [HyperStyle.backgroundColor] in
  /// [WidgetState.selected] is the pill under the open place.
  final HyperStyle? style;

  @override
  State<HyperScaffold> createState() => _HyperScaffoldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('destinations', destinations.length))
      ..add(EnumProperty<HyperBarPlace>('bar', bar, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperBackdrop>(
          'backdrop',
          backdrop,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _HyperScaffoldState extends State<HyperScaffold> {
  // Whether the list at the side is open: null until someone said.
  bool? _side;

  // From here on the list stands beside the page; under it, over the page.
  static const double _beside = 1180;

  // How much of the window the list takes: more for large words, so that a long
  // one isn't broken.
  static double _widthOf(BuildContext context) =>
      272 * (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 1.35);

  void _choose(int index, {required bool over}) {
    if (over && (_side ?? false)) setState(() => _side = false);
    widget.onDestinationSelected(index);
  }

  @override
  Widget build(BuildContext context) => HyperSceneTheme(
    backdrop: widget.backdrop,
    child: LayoutBuilder(builder: _shell),
  );

  Widget _shell(BuildContext context, BoxConstraints box) {
    final layers = [widget.style, HyperTheme.of(context).navigationStyle];
    final place = widget.bar ?? HyperTheme.of(context).bar;
    final wide = box.maxWidth >= hyperWideWidth;
    return HyperGrounded(
      backdrop: widget.backdrop,
      // On a phone two pages go past each other, each on its own ground.
      paints: wide,
      child: Builder(
        builder: (context) {
          final beside = box.maxWidth >= _beside + _widthOf(context) - 272;
          final open = wide && (_side ?? beside);
          return RawAdaptiveShell(
            mode: wide ? RawNavigationMode.sidebar : RawNavigationMode.bar,
            showNavigation: widget.showNavigation,
            navigationMotion: HyperMotion.fold,
            extendBody: true,
            destinations: [
              for (final d in widget.destinations)
                RawNavigationDestination(label: d._spoken, icon: d.icon),
            ],
            selectedIndex: widget.selectedIndex,
            onDestinationSelected: (index) => _choose(index, over: !beside),
            mouseCursor: HyperPart.cursor(layers),
            destinationBuilder: (context, _, details) => _Place(
              destination: widget.destinations[details.index],
              open: details.index == widget.selectedIndex,
              wide: wide,
              states: details.states,
              layers: layers,
            ),
            navigationBuilder: (context, details) => wide
                ? _list(context, layers, details, open: open, beside: beside)
                : _dock(context, layers, details, place),
            body: wide
                ? _page(context, layers, open, beside)
                : HyperPlaces(
                    index: widget.selectedIndex,
                    slides: widget.showNavigation,
                    page: widget.backdrop == null
                        ? HyperTheme.of(context).colors.page
                        : null,
                    child: HyperGrounded(
                      backdrop: widget.backdrop,
                      place: widget.selectedIndex,
                      child: RawAboveKeyboard(child: widget.body),
                    ),
                  ),
          );
        },
      ),
    );
  }

  // The page beside the list, or under it, with the small bar at its top while
  // the list is away.
  Widget _page(
    BuildContext context,
    List<HyperStyle?> layers,
    bool open,
    bool beside,
  ) => Builder(
    builder: (context) {
      final media = MediaQuery.of(context);
      final width = _widthOf(context);
      final view = MediaQueryData.fromView(View.of(context));
      final start = Directionality.of(context) == TextDirection.ltr
          ? view.padding.left
          : view.padding.right;
      final padding = media.padding.copyWith(
        left: view.padding.left,
        right: view.padding.right,
        top: media.padding.top + (open ? 0 : 58),
      );
      final page = MediaQuery(
        data: media.copyWith(padding: padding),
        child: RawAboveKeyboard(child: widget.body),
      );
      return HyperSprung(
        value: open ? 1 : 0,
        motion: HyperMotion.fold,
        builder: (context, t, page) => Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: beside ? (start + width) * math.max(0, t) : 0,
              ),
              child: page,
            ),
            if (t < 0.999)
              PositionedDirectional(
                top: media.padding.top + 16,
                start: beside ? (start + width) * math.max(0, t) : 0,
                end: 0,
                child: IgnorePointer(
                  ignoring: open,
                  child: ExcludeSemantics(
                    excluding: open,
                    child: HyperFading(
                      opacity: AlwaysStoppedAnimation((1 - t).clamp(0.0, 1.0)),
                      child: Transform.translate(
                        offset: Offset(0, -14 * t),
                        child: Transform.scale(
                          scale: 1 - 0.2 * t,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Center(child: _small(context, layers)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        child: page,
      );
    },
  );

  // The small bar at the top of a wide window without its list.
  Widget _small(BuildContext context, List<HyperStyle?> layers) {
    final part = HyperPart(context, layers, const {});
    return RawToasterKeepClear(
      child: _GlassBar(
        part: part,
        // Over whatever a wide page shows it covers more than a phone's bar.
        fill: part.colors.isDark || part.colors.isScene
            ? null
            : part.colors.bar.withValues(alpha: 0.78),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HyperIconButton.plain(
                style: const HyperStyle(
                  minimumSize: WidgetStatePropertyAll(Size(46, 38)),
                ),
                icon: const HyperIcon(HyperIcons.sidebar, size: 22),
                semanticLabel: RawWidgetsLocalizations.of(context)
                    .showSidebarTooltip,
                onPressed: () => setState(() => _side = true),
              ),
              // Wider than the window, the places scroll.
              Flexible(
                child: HyperEdgeFade(
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: HyperInView(
                        index: widget.selectedIndex,
                        isChosen: (place) =>
                            place is RawButton && place.selected,
                        child: HyperPillRow(
                          index: widget.selectedIndex,
                          pill: (context, held) =>
                              _pill(part, layers, held: held),
                          children: [
                            for (final (index, d)
                                in widget.destinations.indexed)
                              _smallPlace(d, index, layers),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _smallPlace(
    HyperDestination place,
    int index,
    List<HyperStyle?> layers,
  ) => RawButton(
    onPressed: () => widget.onDestinationSelected(index),
    selected: index == widget.selectedIndex,
    semanticSelected: index == widget.selectedIndex,
    mouseCursor: HyperPart.cursor(layers),
    builder: (context, states, _) {
      final part = HyperPart(context, layers, states);
      return HyperSurface(
        states: states,
        feel: part.feel,
        washes: index != widget.selectedIndex,
        face: HyperFace(
          fill: part.colors.bar.withValues(alpha: 0),
          radius: 100,
          line: part.isFocused ? 1 : 0,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 38),
          child: Padding(
            // On a small tablet the names stand closer.
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 900 ? 10 : 16,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                place.label,
                maxLines: 1,
                style: part.text(
                  part.theme.textTheme.control.copyWith(fontSize: 15.3),
                  part.ink(part.colors.ink),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  // The list at the side: a card of its own, clear of the window's edges.
  Widget _list(
    BuildContext context,
    List<HyperStyle?> layers,
    RawNavigationDetails details, {
    required bool open,
    required bool beside,
  }) {
    final part = HyperPart(context, layers, const {});
    final toStart = Directionality.of(context) == TextDirection.ltr ? -1 : 1;
    final width = _widthOf(context);
    final c = part.colors;
    final list = SafeArea(
      child: SizedBox(
        width: width,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: HyperSurface(
            feel: part.feel,
            face: part.rimmed(
              HyperFace(
                // Beside the page nothing goes on behind it that could be seen.
                fill: beside && !c.isScene
                    ? Color.lerp(c.page, c.card, 0.45)!
                    : c.raised,
                edge: c.isScene
                    ? null
                    : Color(c.isDark ? 0x14FFFFFF : 0xFFFFFFFF),
                edgeWidth: c.isScene ? 0 : 1,
                material: beside ? HyperMaterial.card : HyperMaterial.glass,
                radius: 20 * part.feel.corners!,
                lift: HyperLift.low,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      HyperIconButton.plain(
                        icon: const HyperIcon(HyperIcons.sidebar),
                        semanticLabel: RawWidgetsLocalizations.of(context)
                            .hideSidebarTooltip,
                        onPressed: () => setState(() => _side = false),
                      ),
                      const Spacer(),
                      ...widget.sideActions,
                    ],
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          details.group(
                            HyperPillRow(
                              index: widget.selectedIndex,
                              direction: Axis.vertical,
                              expand: true,
                              gap: 2,
                              pill: (context, held) =>
                                  _pill(part, layers, held: held),
                              children: details.destinations,
                            ),
                          ),
                          if (widget.sideChildren.isNotEmpty) ...[
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: HyperDivider(indent: 8),
                            ),
                            ...widget.sideChildren,
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return ExcludeFocus(
      excluding: !open,
      child: ExcludeSemantics(
        excluding: !open,
        child: IgnorePointer(
          ignoring: !open,
          child: HyperSprung(
            value: open ? 1 : 0,
            motion: HyperMotion.fold,
            // Away it takes no room, which a toast would keep clear.
            builder: (context, t, child) => t <= 0.001
                ? const SizedBox.shrink()
                : Transform.translate(
                    offset: Offset((width + 20) * toStart * (1 - t), 0),
                    child: HyperFading(
                      opacity: AlwaysStoppedAnimation(
                        (t * 1.4).clamp(0.0, 1.0),
                      ),
                      child: child!,
                    ),
                  ),
            child: list,
          ),
        ),
      ),
    );
  }

  // A phone's bar with the main action beside it; the page goes out under it.
  Widget _dock(
    BuildContext context,
    List<HyperStyle?> layers,
    RawNavigationDetails details,
    HyperBarPlace place,
  ) {
    final c = HyperTheme.of(context).colors;
    final foot = MediaQuery.paddingOf(context).bottom;
    final action = widget.floatingAction;
    final bar = _BarPiece(
      layers: layers,
      names: [for (final place in widget.destinations) place.label],
      places: details.destinations,
      // A round button and its gap.
      beside: action == null ? 0 : 12 + 55,
      selected: widget.selectedIndex,
      fixed: place == HyperBarPlace.fixed,
      onSelected: widget.onDestinationSelected,
      group: details.group,
    );
    if (place == HyperBarPlace.fixed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (action != null)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 16, bottom: 16),
                child: action,
              ),
            ),
          _FootBar(
            layers: layers,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const HyperDivider(),
                Padding(
                  padding: EdgeInsets.only(bottom: foot),
                  child: bar,
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    c.page.withValues(alpha: 0),
                    c.page.withValues(
                      alpha: hyperHasGround(context) ? 0 : 0.62,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(12, 20, 12, math.max(25.5, foot)),
          // The two blur what lies behind them together.
          child: BackdropGroup(
            child: HyperDockScope(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(child: bar),
                  if (action != null) ...[const SizedBox(width: 12), action],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// The pill under the open place.
Widget _pill(HyperPart part, List<HyperStyle?> layers, {required bool held}) {
  final c = part.colors;
  final own = RawStyleOf(layers, const {WidgetState.selected}).backgroundColor;
  return HyperSurface(
    feel: part.feel,
    face: HyperFace(
      fill: own ?? (held ? c.held : hyperChosenInBar(c, atFoot: true)),
      radius: part.feel.corners == 0 ? 0 : 100,
      edge: const Color(0x99FFFFFF),
      edgeWidth: held ? 1 : 0,
    ),
  );
}

// The bar at a phone's foot, with its places in a row.
class _BarPiece extends StatelessWidget {
  const _BarPiece({
    required this.layers,
    required this.names,
    required this.places,
    required this.selected,
    required this.onSelected,
    this.fixed = false,
    this.beside = 0,
    this.group,
  });

  final List<HyperStyle?> layers;
  final List<String> names;
  final List<Widget> places;
  final int selected;
  final ValueChanged<int>? onSelected;
  final bool fixed;

  /// The room the main action takes beside it.
  final double beside;
  final Widget Function(Widget child)? group;

  // How far the names may grow with the reader's text: by a third at most, all
  // to one size, and no further than the longest has room for.
  double _most(BuildContext context, HyperPart part) {
    const most = 1.3;
    final reader = MediaQuery.textScalerOf(context);
    if (reader.scale(10) <= 10) return most;
    final window =
        MediaQuery.sizeOf(context).width -
        MediaQuery.paddingOf(context).horizontal;
    final room = fixed
        ? window
        : math.min(window - 24 - beside - 15, 82.0 * places.length);
    final style = part.text(part.theme.textTheme.caption, part.colors.ink);
    final icon = reader.scale(part.look.iconSize ?? 23);
    for (var size = most; size > 1; size -= 0.05) {
      var wide = 0.0;
      for (final name in names) {
        final words = TextPainter(
          text: TextSpan(text: name, style: style),
          textDirection: Directionality.of(context),
          textScaler: reader.clamp(maxScaleFactor: size),
          maxLines: 1,
        )..layout();
        // Never narrower than its icon, with a little air at both sides.
        wide += math.max(icon, words.width) + 5;
        words.dispose();
      }
      if (wide <= room) return size;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, layers, const {});
    final row = HyperPillRow(
      index: selected,
      expand: true,
      onCarried: fixed ? null : onSelected,
      spread: fixed
          ? const EdgeInsets.symmetric(horizontal: -6, vertical: -4)
          : const EdgeInsets.symmetric(horizontal: 4.8, vertical: -2.7),
      pill: (context, held) => _pill(part, layers, held: held),
      children: places,
    );
    final whole = _NameSize(
      most: _most(context, part),
      child: group == null ? row : group!(row),
    );
    if (fixed) return SizedBox(width: double.infinity, child: whole);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 82.0 * places.length + 15),
      child: _GlassBar(
        part: part,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7.5),
          child: whole,
        ),
      ),
    );
  }
}

// How far the names under a bar's icons may grow with the reader's text.
class _NameSize extends InheritedWidget {
  const _NameSize({required this.most, required super.child});

  final double most;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NameSize>()?.most ?? 1.3;

  @override
  bool updateShouldNotify(_NameSize old) => most != old.most;
}

// The ground of a bar that stands at the foot from side to side: solid on a
// plain page. Over a picture it is glass, or the words that go under it would
// be read through it.
class _FootBar extends StatelessWidget {
  const _FootBar({required this.layers, required this.child});

  final List<HyperStyle?> layers;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, layers, const {});
    final c = part.colors;
    if (!hyperHasGround(context)) {
      return ColoredBox(color: Color.alphaBlend(c.bar, c.page), child: child);
    }
    return HyperSurface(
      // It runs out of the window on three sides: no rim there.
      feel: part.feel.copyWith(
        glass: part.feel.glass?.copyWith(rim: 0, bend: 0),
      ),
      face: HyperFace(
        fill: c.bar,
        material: HyperMaterial.glass,
        radius: 0,
        lift: HyperLift.none,
      ),
      child: child,
    );
  }
}

// The pill of glass an app's places stand on.
class _GlassBar extends StatelessWidget {
  const _GlassBar({required this.part, required this.child, this.fill});

  final HyperPart part;
  final Widget child;

  /// Its colour; the bar's own when null.
  final Color? fill;

  @override
  Widget build(BuildContext context) => HyperGround(
    kind: HyperGroundKind.glass,
    child: HyperSurface(
      feel: part.feel,
      face: part.rimmed(
        HyperFace(
          fill: fill ?? part.colors.bar,
          material: HyperMaterial.glass,
          radius: part.feel.corners == 0 ? 0 : 100,
          edge: part.isStrong ? part.colors.rule : null,
          edgeWidth: part.isStrong ? 1 : 0,
          lift: HyperLift.low,
        ),
      ),
      child: child,
    ),
  );
}

/// An app's places in a row, for a phone's foot: a grey pill lies under the
/// open one, and a finger can carry it to another.
///
/// [HyperScaffold] brings one by itself on a narrow window. Use this where an
/// app lays out its own frame.
///
/// ```dart
/// HyperNavigationBar(
///   destinations: const [
///     HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
///     HyperDestination(icon: HyperIcon(HyperIcons.time), label: 'Time'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (index) => setState(() => place = index),
/// )
/// ```
///
/// {@category Navigation}
class HyperNavigationBar extends StatelessWidget {
  /// The [destinations], at [selectedIndex].
  const HyperNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.semanticLabel,
    this.style,
  });

  /// The places, in order.
  final List<HyperDestination> destinations;

  /// Which is open.
  final int selectedIndex;

  /// Called with the place chosen; null turns them off.
  final ValueChanged<int>? onDestinationSelected;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.navigationStyle], as [HyperScaffold.style].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).navigationStyle];
    final choose = onDestinationSelected;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: Center(
        heightFactor: 1,
        child: _BarPiece(
          layers: layers,
          selected: selectedIndex,
          onSelected: choose,
          names: [for (final place in destinations) place.label],
          places: [
            for (final (index, destination) in destinations.indexed)
              RawButton(
                onPressed: choose == null ? null : () => choose(index),
                selected: index == selectedIndex,
                semanticSelected: index == selectedIndex,
                semanticLabel: destination._spoken,
                excludeSemantics: true,
                mouseCursor: HyperPart.cursor(layers, enabled: choose != null),
                builder: (context, states, _) => _Place(
                  destination: destination,
                  open: index == selectedIndex,
                  wide: false,
                  states: states,
                  layers: layers,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// An app's places under each other, for the side of a tablet or a desktop
/// window: a grey pill lies under the open one.
///
/// [HyperScaffold] brings a list at the side by itself on a wide window. Use
/// this where an app lays out its own frame, or in a [HyperSideSheet].
///
/// {@category Navigation}
class HyperNavigationRail extends StatelessWidget {
  /// A rail of [destinations] with the one at [selectedIndex] open.
  const HyperNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.extended = false,
    this.header,
    this.footer,
    this.semanticLabel,
    this.style,
  });

  /// The places, in order.
  final List<HyperDestination> destinations;

  /// Which is open.
  final int selectedIndex;

  /// Called with the place chosen; null turns them off.
  final ValueChanged<int>? onDestinationSelected;

  /// Whether the names stand beside the icons, as in a list, rather than
  /// under them.
  final bool extended;

  /// What stands over the places.
  final Widget? header;

  /// What stands at the rail's foot.
  final Widget? footer;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.navigationStyle], as [HyperScaffold.style].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).navigationStyle];
    final part = HyperPart(context, layers, const {});
    final choose = onDestinationSelected;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: SizedBox(
        width: extended ? null : 76,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header case final top?) ...[top, const SizedBox(height: 12)],
            Expanded(
              child: SingleChildScrollView(
                child: HyperPillRow(
                  index: selectedIndex,
                  direction: Axis.vertical,
                  gap: extended ? 2 : 8,
                  pill: (context, held) => _pill(part, layers, held: held),
                  children: [
                    for (final (index, destination) in destinations.indexed)
                      RawButton(
                        onPressed: choose == null ? null : () => choose(index),
                        selected: index == selectedIndex,
                        semanticSelected: index == selectedIndex,
                        semanticLabel: destination._spoken,
                        excludeSemantics: true,
                        mouseCursor: HyperPart.cursor(
                          layers,
                          enabled: choose != null,
                        ),
                        builder: (context, states, _) => _Place(
                          destination: destination,
                          open: index == selectedIndex,
                          wide: extended,
                          states: states,
                          layers: layers,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            ?footer,
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(FlagProperty('extended', value: extended, ifTrue: 'extended'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A row of the list at a wide window's side, under the app's places: a
/// project, a folder.
///
/// {@category Navigation}
class HyperSideItem extends StatelessWidget {
  /// A row that reads [label].
  const HyperSideItem({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.badge,
    this.selected = false,
    this.style,
  });

  /// Its words.
  final String label;

  /// Called on a press; null turns it off.
  final VoidCallback? onPressed;

  /// An icon or a [HyperTile] before them.
  final Widget? icon;

  /// A short count after them.
  final String? badge;

  /// Whether it is what is open.
  final bool selected;

  /// Its look over [HyperThemeData.navigationStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).navigationStyle];
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RawButton(
        onPressed: onPressed,
        selected: selected,
        semanticSelected: selected,
        mouseCursor: HyperPart.cursor(layers, enabled: onPressed != null),
        builder: (context, states, _) => _Place(
          destination: HyperDestination(
            icon: icon ?? const SizedBox.shrink(),
            label: label,
            badge: badge,
          ),
          open: selected,
          wide: true,
          fills: true,
          states: states,
          layers: layers,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'));
  }
}

class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.open,
    required this.wide,
    required this.states,
    required this.layers,
    this.fills = false,
  });

  final HyperDestination destination;
  final bool open, wide;

  /// Whether it brings its own face when it is open: no pill lies under it.
  final bool fills;

  final Set<WidgetState> states;
  final List<HyperStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    final type = part.theme.textTheme;
    final ink = part.ink(c.ink);
    return HyperPressable(
      child: HyperSurface(
        states: part.states,
        feel: part.feel,
        // The pill under the open place answers for it.
        washes: wide && (!open || fills),
        face: HyperFace(
          fill: open && fills ? c.chosen : c.chosen.withValues(alpha: 0),
          radius: part.feel.corners == 0 ? 0 : 100,
          line: part.isFocused ? 1 : 0,
          lineGap: wide ? -2.5 : 0,
        ),
        child: wide
            ? _row(part, ink)
            : _stack(part, part.text(type.caption, ink)),
      ),
    );
  }

  Widget _row(HyperPart part, Color ink) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: part.height(44)),
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 14, 6),
      child: HyperWords(
        style: part.text(
          part.theme.textTheme.bodyStrong.copyWith(
            fontSize: 16.3,
            height: 22 / 16.3,
          ),
          ink,
        ),
        iconSize: 22,
        child: Row(
          children: [
            // The words begin at one place after an icon and after a tile.
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 28),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: destination.icon,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(destination.label)),
            if (destination.badge case final badge?)
              Text(
                badge,
                style: part.theme.textTheme.secondary.copyWith(
                  color: part.colors.inkFaint,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _stack(HyperPart part, TextStyle style) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 54),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      child: HyperWords(
        style: style,
        textAlign: TextAlign.center,
        iconSize: part.look.iconSize ?? 23,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (destination.badge case final badge?)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  destination.icon,
                  PositionedDirectional(
                    start: 14,
                    top: -5,
                    child: _Count(badge, part.colors),
                  ),
                ],
              )
            else
              destination.icon,
            const SizedBox(height: 2.5),
            // Small words in a small place: they grow by a third at most, and
            // end in dots where they have no room.
            Builder(
              builder: (context) => MediaQuery.withClampedTextScaling(
                maxScaleFactor: _NameSize.of(context),
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// The red count on a place's icon.
class _Count extends StatelessWidget {
  const _Count(this.words, this.colors);

  final String words;
  final HyperColors colors;

  @override
  Widget build(BuildContext context) {
    final strong = MediaQuery.maybeHighContrastOf(context) ?? false;
    final fill = strong ? colors.danger : const Color(0xFFF5222D);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(9),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              words,
              style: HyperTheme.of(context).textTheme.caption
                  .copyWith(fontSize: 11, height: 1.2, color: hyperOn(fill)),
            ),
          ),
        ),
      ),
    );
  }
}
