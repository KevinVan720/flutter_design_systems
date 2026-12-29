import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'lamp_row.dart';
import 'tabs.dart';

/// Where an app's places stand: a bar, a rail or a sidebar.
///
/// {@category Navigation}
typedef AuroraNavigationMode = RawNavigationMode;

/// What going back does at a place's first page.
///
/// {@category Navigation}
typedef AuroraBackBehavior = RawBranchBackBehavior;

/// One place of an [AuroraScaffold].
///
/// {@category Navigation}
@immutable
class AuroraDestination {
  /// A place shown as [icon] and [label].
  const AuroraDestination({
    required this.icon,
    required this.label,
    this.badge,
  });

  /// Its icon.
  final Widget icon;

  /// Its name.
  final String label;

  /// A short count after the name, where the names stand beside the icons.
  final String? badge;
}

/// An app's places round its pages: a floating bar on a phone, a narrow rail
/// on a tablet, a column with names on a desktop.
///
/// The place that is open lies on a grey piece lit from below, which glides
/// to the next.
///
/// [AuroraScaffold.branches] keeps a navigator for each place, so that a page
/// opened in one is still there after a visit to another.
///
/// While a phone's keyboard is up the page ends at its top. The bar stays
/// where it is, under the keyboard.
///
/// ```dart
/// AuroraScaffold(
///   destinations: const [
///     AuroraDestination(icon: AuroraIcon(AuroraIcons.home), label: 'Today'),
///     AuroraDestination(icon: AuroraIcon(AuroraIcons.check), label: 'Tasks'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (index) => setState(() => place = index),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class AuroraScaffold extends StatelessWidget {
  /// The [destinations] round [body].
  const AuroraScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.header,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = modeFor,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = true;

  /// The [destinations] round a navigator for each of them, which begins on
  /// its page of [branches].
  ///
  /// ```dart
  /// AuroraScaffold.branches(
  ///   destinations: places,
  ///   selectedIndex: place,
  ///   onDestinationSelected: (index) => setState(() => place = index),
  ///   branches: [
  ///     (context) => const Today(),
  ///     (context) => const Tasks(),
  ///   ],
  /// )
  /// ```
  const AuroraScaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.header,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = modeFor,
    this.style,
  }) : body = null;

  /// The places, in order.
  final List<AuroraDestination> destinations;

  /// Which is open.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The open page. Under a phone's bar it runs on, with the bar's height in
  /// its [MediaQueryData.padding].
  final Widget? body;

  /// The first page of each place, each in a navigator of its own.
  final List<WidgetBuilder>? branches;

  /// The keys of the places' navigators, to open a page in one from outside.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// What going back does at a place's first page.
  final AuroraBackBehavior backBehavior;

  /// Whether a phone's bar goes away while a place has a page open over its
  /// first.
  final bool hideBarOnPush;

  /// What stands over the places in the wide column, such as the app's name.
  final Widget? header;

  /// What stands at the foot of the wide column, such as who is signed in.
  final Widget? footer;

  /// Whether the bar shows on a phone; it slides away where a page is open
  /// over the place.
  final bool showNavigation;

  /// Which navigation a width gets.
  final RawNavigationModeForWidth modeForWidth;

  /// The places' look over [AuroraThemeData.navigationStyle]: the light, the
  /// words, the icons and the cursor; [AuroraStyle.backgroundColor] in
  /// [WidgetState.selected] is the open place's face.
  final AuroraStyle? style;

  /// A bar under 600, a rail under 1024, the wide column from there.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).navigationStyle];
    final places = [
      for (final d in destinations)
        RawNavigationDestination(label: d.label, icon: d.icon),
    ];
    final cursor = AuroraPart.cursor(layers);
    Widget place(
      BuildContext context,
      RawNavigationDestination _,
      RawDestinationDetails details,
    ) => _Place(
      destination: destinations[details.index],
      names: destinations.map((d) => d.label),
      open: details.index == selectedIndex,
      wide: details.mode == RawNavigationMode.sidebar,
      states: details.states,
      layers: layers,
    );
    Widget navigation(BuildContext context, RawNavigationDetails details) =>
        switch (details.mode) {
          RawNavigationMode.bar => _bar(context, layers, details),
          _ => _column(
            context,
            layers,
            details,
            wide: details.mode == RawNavigationMode.sidebar,
          ),
        };
    return LayoutBuilder(
      builder: (context, box) {
        final under = modeForWidth(box.maxWidth) == RawNavigationMode.bar;
        final pages = branches;
        if (pages == null) {
          return RawAdaptiveShell(
            resizeToAvoidBottomInset: true,
            modeForWidth: modeForWidth,
            showNavigation: showNavigation,
            extendBody: under,
            destinations: places,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            mouseCursor: cursor,
            destinationBuilder: place,
            navigationBuilder: navigation,
            body: body!,
          );
        }
        return RawAdaptiveShell.branches(
          resizeToAvoidBottomInset: true,
          modeForWidth: modeForWidth,
          showNavigation: showNavigation,
          extendBody: under,
          navigatorKeys: navigatorKeys,
          backBehavior: backBehavior,
          hideBarOnPush: hideBarOnPush,
          destinations: places,
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          mouseCursor: cursor,
          destinationBuilder: place,
          navigationBuilder: navigation,
          branches: pages,
        );
      },
    );
  }

  Widget _bar(
    BuildContext context,
    List<AuroraStyle?> layers,
    RawNavigationDetails details,
  ) {
    final part = AuroraPart(context, layers, const {});
    final c = part.colors;
    final bar = Padding(
      padding: EdgeInsets.fromLTRB(
        14,
        _fade,
        14,
        math.max(14, MediaQuery.paddingOf(context).bottom),
      ),
      child: _barPiece(
        context,
        layers,
        details.destinations,
        selectedIndex,
        // Away, it leaves no shadow at the foot of the page.
        lift: showNavigation ? 16 : 0,
        group: details.group,
      ),
    );
    // The page goes out under the bar instead of being cut by it.
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _GoingOut(c.ground)),
          ),
        ),
        bar,
      ],
    );
  }

  // How far over a phone's bar the page begins to go out.
  static const double _fade = 20;

  Widget _column(
    BuildContext context,
    List<AuroraStyle?> layers,
    RawNavigationDetails details, {
    required bool wide,
  }) {
    final top = header;
    final foot = footer;
    return SafeArea(
      right: false,
      left: false,
      child: SizedBox(
        width: wide ? 232 : 88,
        child: Padding(
          padding: wide
              ? const EdgeInsetsDirectional.fromSTEB(18, 26, 14, 22)
              : const EdgeInsetsDirectional.fromSTEB(12, 26, 8, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide && top != null) ...[top, const SizedBox(height: 26)],
              Expanded(
                child: SingleChildScrollView(
                  child: details.group(
                    _railPlaces(
                      context,
                      layers,
                      details.destinations,
                      selectedIndex,
                      wide: wide,
                    ),
                  ),
                ),
              ),
              if (wide && foot != null) foot,
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('destinations', destinations.length))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

// The piece of a bar at a phone's foot, with its places in a row.
Widget _barPiece(
  BuildContext context,
  List<AuroraStyle?> layers,
  List<Widget> places,
  int selected, {
  double lift = 16,
  Widget Function(Widget child)? group,
}) {
  final part = AuroraPart(context, layers, const {});
  final c = part.colors;
  final row = AuroraLampRow(
    index: selected,
    expand: true,
    lamp: auroraLamp(
      context,
      layers,
      radius: 17,
      // In the light look the bar is white, and a white piece would not show.
      fill: c.isDark ? null : c.tray,
      flare: const AuroraFlare(strength: 0.62, width: 0.5, height: 20),
      rim: false,
    ),
    children: places,
  );
  return AuroraSurface(
    face: part.rimmed(
      AuroraFace(
        fill: c.float,
        hairline: 0.09,
        radius: 22,
        reach: 0,
        lift: lift,
      ),
    ),
    effects: part.effects,
    child: Padding(
      padding: const EdgeInsets.all(5),
      child: group == null ? row : group(row),
    ),
  );
}

// The places of a rail or a sidebar, under each other.
Widget _railPlaces(
  BuildContext context,
  List<AuroraStyle?> layers,
  List<Widget> places,
  int selected, {
  required bool wide,
}) => AuroraLampRow(
  index: selected,
  direction: Axis.vertical,
  expand: true,
  gap: 2,
  lamp: auroraLamp(context, layers, radius: wide ? 11 : 17, rim: false),
  children: places,
);

// The places as buttons, for a bar or a rail that stands by itself.
List<Widget> _places(
  List<AuroraStyle?> layers,
  List<AuroraDestination> destinations,
  int selected,
  ValueChanged<int>? onSelected, {
  required bool wide,
}) => [
  for (final (index, destination) in destinations.indexed)
    RawButton(
      onPressed: onSelected == null ? null : () => onSelected(index),
      selected: index == selected,
      semanticSelected: index == selected,
      semanticLabel: destination.badge == null
          ? destination.label
          : '${destination.label}, ${destination.badge}',
      excludeSemantics: true,
      mouseCursor: AuroraPart.cursor(layers, enabled: onSelected != null),
      builder: (context, states, _) => _Place(
        destination: destination,
        names: destinations.map((d) => d.label),
        open: index == selected,
        wide: wide,
        states: states,
        layers: layers,
      ),
    ),
];

/// An app's places in a row, for a phone's foot; the open one is lit from
/// below.
///
/// [AuroraScaffold] brings one by itself on a narrow window. Use this where an
/// app lays out its own frame.
///
/// ```dart
/// AuroraNavigationBar(
///   destinations: const [
///     AuroraDestination(icon: AuroraIcon(AuroraIcons.home), label: 'Today'),
///     AuroraDestination(icon: AuroraIcon(AuroraIcons.check), label: 'Tasks'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class AuroraNavigationBar extends StatelessWidget {
  /// A bar of [destinations] with the one at [selectedIndex] open.
  const AuroraNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The places, three to five of them.
  final List<AuroraDestination> destinations;

  /// The open one.
  final int selectedIndex;

  /// Called with the place that is pressed; null turns the bar off.
  final ValueChanged<int>? onDestinationSelected;

  /// Its look over [AuroraThemeData.navigationStyle].
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).navigationStyle];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: _barPiece(
        context,
        layers,
        _places(
          layers,
          destinations,
          selectedIndex,
          onDestinationSelected,
          wide: false,
        ),
        selectedIndex,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// An app's places under each other, for the side of a tablet or a desktop
/// window; the open one is lit from below.
///
/// [AuroraScaffold] brings one by itself on a wider window. Use this where an
/// app lays out its own frame, or in an [AuroraSideSheet].
///
/// {@category Navigation}
class AuroraNavigationRail extends StatelessWidget {
  /// A rail of [destinations] with the one at [selectedIndex] open.
  const AuroraNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.extended = false,
    this.header,
    this.footer,
    this.style,
  });

  /// The places.
  final List<AuroraDestination> destinations;

  /// The open one.
  final int selectedIndex;

  /// Called with the place that is pressed; null turns the rail off.
  final ValueChanged<int>? onDestinationSelected;

  /// Whether the names stand beside the icons, as in a sidebar, rather than
  /// under them.
  final bool extended;

  /// What stands over the places.
  final Widget? header;

  /// What stands at the rail's foot.
  final Widget? footer;

  /// Its look over [AuroraThemeData.navigationStyle].
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).navigationStyle];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SizedBox(
        width: extended ? null : 68,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header case final top?) ...[top, const SizedBox(height: 18)],
            Expanded(
              child: SingleChildScrollView(
                child: _railPlaces(
                  context,
                  layers,
                  _places(
                    layers,
                    destinations,
                    selectedIndex,
                    onDestinationSelected,
                    wide: extended,
                  ),
                  selectedIndex,
                  wide: extended,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.names,
    required this.open,
    required this.wide,
    required this.states,
    required this.layers,
  });

  final AuroraDestination destination;

  /// Every place's name, which under the icons are all in one size.
  final Iterable<String> names;

  final bool open, wide;
  final Set<WidgetState> states;
  final List<AuroraStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    final type = part.theme.textTheme;
    final ink = part.ink(open || part.isOver ? c.ink : c.inkMuted);
    // A row of a side list has a face under a mouse, as every row does.
    final faced = wide ? part : AuroraPart(context, layers, part.still);
    final shown = !open && (faced.isOver || part.isFocused);
    return AuroraPressable(
      child: AuroraSurface(
        states: faced.states,
        effects: part.effects,
        face: AuroraFace(
          fill: c.piece.withValues(alpha: shown ? 1 : 0),
          hairline: 0.05,
          radius: wide ? 11 : 17,
          reach: open ? 0 : 1,
          line: part.isFocused ? 1 : 0,
        ),
        child: wide
            ? _row(part, type.label, ink)
            : _stack(context, part, part.text(type.caption, ink)),
      ),
    );
  }

  Widget _row(AuroraPart part, TextStyle style, Color ink) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: part.height),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      child: AuroraWords(
        style: part.text(style, ink),
        child: Row(
          children: [
            destination.icon,
            const SizedBox(width: 11),
            Expanded(child: Text(destination.label)),
            if (destination.badge case final badge?)
              Text(
                badge,
                style: part.theme.textTheme.secondary.copyWith(
                  color: part.colors.inkMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
      ),
    ),
  );

  double _widest(BuildContext context, TextStyle style) {
    var most = 0.0;
    for (final name in names) {
      final text = TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      most = math.max(most, text.width);
      text.dispose();
    }
    return most.ceilToDouble();
  }

  Widget _stack(
    BuildContext context,
    AuroraPart part,
    TextStyle style,
  ) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 52),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
      child: AuroraWords(
        style: style,
        textAlign: TextAlign.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Builder(
              builder: (context) => IconTheme.merge(
                data: const IconThemeData(size: 21),
                child: destination.icon,
              ),
            ),
            const SizedBox(height: 2),
            // One line: where a long name has no room, all of them step down
            // together, each being as wide as the longest.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: _widest(context, style),
                child: Text(destination.label, maxLines: 1, softWrap: false),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// The page's ground over the page's foot, stronger downwards. Its edges are
// not smoothed: smoothed, a browser builds one more program the first time the
// bar slides away.
class _GoingOut extends CustomPainter {
  const _GoingOut(this.ground);

  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.drawRect(
      box,
      Paint()
        ..isAntiAlias = false
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ground.withValues(alpha: 0), ground],
          stops: const [0, 0.55],
        ).createShader(box),
    );
  }

  @override
  bool shouldRepaint(_GoingOut old) => old.ground != ground;
}
