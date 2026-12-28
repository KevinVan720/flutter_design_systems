import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'even_row.dart';
import 'select.dart';
import 'tabs.dart';

/// One place of a [BacklitScaffold].
///
/// {@category Navigation}
@immutable
class BacklitDestination {
  /// A place shown as [icon] and [label].
  const BacklitDestination({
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
/// The place that is open lies on a raised panel with a lamp behind it.
///
/// While a phone's keyboard is up the page ends at its top. The bar stays
/// where it is, under the keyboard.
///
/// ```dart
/// BacklitScaffold(
///   destinations: const [
///     BacklitDestination(icon: BacklitIcon(BacklitIcons.home), label: 'Today'),
///     BacklitDestination(icon: BacklitIcon(BacklitIcons.check), label: 'Tasks'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (index) => setState(() => place = index),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class BacklitScaffold extends StatelessWidget {
  /// The [destinations] round [body].
  const BacklitScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.header,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = modeFor,
    this.style,
  });

  /// The places, in order.
  final List<BacklitDestination> destinations;

  /// Which is open.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The open page. Under a phone's bar it runs on, with the bar's height in
  /// its [MediaQueryData.padding].
  final Widget body;

  /// What stands over the places in the wide column, such as the app's name.
  final Widget? header;

  /// What stands at the foot of the wide column, such as who is signed in.
  final Widget? footer;

  /// Whether the bar shows on a phone; it slides away where a page is open
  /// over the place.
  final bool showNavigation;

  /// Which navigation a width gets.
  final RawNavigationModeForWidth modeForWidth;

  /// The places' look over [BacklitThemeData.navigationStyle]: the light, the
  /// words, the icons and the cursor; [BacklitStyle.backgroundColor] in
  /// [WidgetState.selected] is the open place's panel.
  final BacklitStyle? style;

  /// A bar under 600, a rail under 1024, the wide column from there.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1024
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).navigationStyle];
    return LayoutBuilder(
      builder: (context, box) => RawAdaptiveShell(
        resizeToAvoidBottomInset: true,
        modeForWidth: modeForWidth,
        showNavigation: showNavigation,
        extendBody: modeForWidth(box.maxWidth) == RawNavigationMode.bar,
        destinations: [
          for (final d in destinations)
            RawNavigationDestination(label: d.label, icon: d.icon),
        ],
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        mouseCursor: BacklitPart.cursor(layers),
        destinationBuilder: (context, _, details) => _Place(
          destination: destinations[details.index],
          names: destinations.map((d) => d.label),
          open: details.index == selectedIndex,
          mode: details.mode,
          states: details.states,
          layers: layers,
        ),
        navigationBuilder: (context, details) => switch (details.mode) {
          RawNavigationMode.bar => _bar(context, layers, details),
          _ => _column(
            context,
            layers,
            details,
            wide: details.mode == RawNavigationMode.sidebar,
          ),
        },
        body: body,
      ),
    );
  }

  Widget _bar(
    BuildContext context,
    List<BacklitStyle?> layers,
    RawNavigationDetails details,
  ) {
    final part = BacklitPart(context, layers, const {});
    final c = part.colors;
    final bar = Padding(
      padding: EdgeInsets.fromLTRB(
        14,
        _fade,
        14,
        math.max(16, MediaQuery.paddingOf(context).bottom),
      ),
      child: _barPiece(
        context,
        layers,
        details.destinations,
        // Away, it leaves no light at the foot of the page.
        away: !showNavigation,
        group: details.group,
      ),
    );
    // The page goes out under the bar instead of being cut by it.
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.wall.withValues(alpha: 0), c.wall],
                  stops: const [0, 0.5],
                ),
              ),
            ),
          ),
        ),
        bar,
      ],
    );
  }

  // 240, or as wide as the longest name needs at the reader's text size.
  double _wideFor(BuildContext context, List<BacklitStyle?> layers) {
    final part = BacklitPart(context, layers, const {});
    final names = _widest(
      context,
      destinations.map((d) => d.label),
      part.text(part.theme.textTheme.label, part.colors.ink),
    );
    final icon = MediaQuery.textScalerOf(context)
        .scale(IconTheme.of(context).size ?? 18);
    return (names + icon + 86).clamp(240, 360);
  }

  // How far over a phone's bar the page begins to go out.
  static const double _fade = 34;

  Widget _column(
    BuildContext context,
    List<BacklitStyle?> layers,
    RawNavigationDetails details, {
    required bool wide,
  }) {
    final top = header;
    final foot = footer;
    return SafeArea(
      right: false,
      left: false,
      child: SizedBox(
        width: wide ? _wideFor(context, layers) : 92,
        child: Padding(
          padding: wide
              ? const EdgeInsetsDirectional.fromSTEB(20, 30, 20, 24)
              : const EdgeInsetsDirectional.fromSTEB(14, 30, 14, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide && top != null) ...[top, const SizedBox(height: 26)],
              Expanded(
                child: SingleChildScrollView(
                  child: details.group(_railPlaces(details.destinations)),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

// The panel of a bar at a phone's foot, with its places in a row.
Widget _barPiece(
  BuildContext context,
  List<BacklitStyle?> layers,
  List<Widget> places, {
  bool away = false,
  Widget Function(Widget child)? group,
}) {
  final part = BacklitPart(context, layers, const {});
  final c = part.colors;
  final row = BacklitEvenRow(expand: true, children: places);
  return BacklitSurface(
    isWall: true,
    // It hangs over the strip of wall that the page goes out into.
    over: c.wall,
    face: BacklitFace(
      fill: c.panel,
      radius: 33,
      touch: 0,
      lamp: away || part.isPlain
          ? null
          : const BacklitLamp(power: 0.1, gap: 16),
      edge: part.isPlain ? backlitPlainEdge(part) : null,
    ),
    effects: part.effects,
    child: Padding(
      padding: const EdgeInsets.all(5),
      child: group == null ? row : group(row),
    ),
  );
}

// The places of a rail or a sidebar, under each other.
Widget _railPlaces(List<Widget> places) => BacklitEvenRow(
  direction: Axis.vertical,
  expand: true,
  gap: 4,
  children: places,
);

// The places as buttons, for a bar or a rail that stands by itself.
List<Widget> _places(
  List<BacklitStyle?> layers,
  List<BacklitDestination> destinations,
  int selected,
  ValueChanged<int>? onSelected,
  RawNavigationMode mode,
) => [
  for (final (index, destination) in destinations.indexed)
    RawButton(
      onPressed: onSelected == null ? null : () => onSelected(index),
      selected: index == selected,
      semanticSelected: index == selected,
      semanticLabel: destination.badge == null
          ? destination.label
          : '${destination.label}, ${destination.badge}',
      excludeSemantics: true,
      mouseCursor: BacklitPart.cursor(layers, enabled: onSelected != null),
      builder: (context, states, _) => _Place(
        destination: destination,
        names: destinations.map((d) => d.label),
        open: index == selected,
        mode: mode,
        states: states,
        layers: layers,
      ),
    ),
];

/// An app's places in a row, for a phone's foot; the open one has a
/// lamp behind it.
///
/// [BacklitScaffold] brings one by itself on a narrow window. Use this where an
/// app lays out its own frame.
///
/// ```dart
/// BacklitNavigationBar(
///   destinations: const [
///     BacklitDestination(icon: BacklitIcon(BacklitIcons.home), label: 'Today'),
///     BacklitDestination(icon: BacklitIcon(BacklitIcons.check), label: 'Tasks'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class BacklitNavigationBar extends StatelessWidget {
  /// A bar of [destinations] with the one at [selectedIndex] open.
  const BacklitNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The places, three to five of them.
  final List<BacklitDestination> destinations;

  /// The open one.
  final int selectedIndex;

  /// Called with the place that is pressed; null turns the bar off.
  final ValueChanged<int>? onDestinationSelected;

  /// Its look over [BacklitThemeData.navigationStyle].
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).navigationStyle];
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
          RawNavigationMode.bar,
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// An app's places under each other, for the side of a tablet or a desktop
/// window; the open one has a lamp behind it.
///
/// [BacklitScaffold] brings one by itself on a wider window. Use this where an
/// app lays out its own frame, or in a [BacklitSideSheet].
///
/// {@category Navigation}
class BacklitNavigationRail extends StatelessWidget {
  /// A rail of [destinations] with the one at [selectedIndex] open.
  const BacklitNavigationRail({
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
  final List<BacklitDestination> destinations;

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

  /// Its look over [BacklitThemeData.navigationStyle].
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).navigationStyle];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SizedBox(
        width: extended ? null : 72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header case final top?) ...[top, const SizedBox(height: 22)],
            Expanded(
              child: SingleChildScrollView(
                child: _railPlaces(
                  _places(
                    layers,
                    destinations,
                    selectedIndex,
                    onDestinationSelected,
                    extended
                        ? RawNavigationMode.sidebar
                        : RawNavigationMode.rail,
                  ),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.names,
    required this.open,
    required this.mode,
    required this.states,
    required this.layers,
  });

  final BacklitDestination destination;

  /// Every place's name, which under the icons are all in one size.
  final Iterable<String> names;

  final bool open;
  final RawNavigationMode mode;
  final Set<WidgetState> states;
  final List<BacklitStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    final type = part.theme.textTheme;
    final ink = part.ink(open || part.isOver ? c.ink : c.inkMuted);
    final wide = mode == RawNavigationMode.sidebar;
    final bar = mode == RawNavigationMode.bar;
    // A row of a side list lights under a mouse, as every row does.
    final faced = wide ? part : BacklitPart(context, layers, part.still);
    return BacklitPressable(
      child: BacklitSurface(
        states: faced.states,
        effects: part.effects,
        face: backlitPlaceFace(
          faced,
          open: open,
          radius: wide ? 22 : (bar ? 28 : 24),
          lamp: bar
              ? const BacklitLamp(power: 0.24, gap: 7)
              : const BacklitLamp(power: 0.34, gap: 9),
        ),
        child: wide
            ? _row(part, type.label, ink)
            : _stack(context, part, part.text(type.caption, ink)),
      ),
    );
  }

  Widget _row(BacklitPart part, TextStyle style, Color ink) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 44),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: BacklitWords(
        style: part.text(style, ink),
        child: Row(
          children: [
            destination.icon,
            const SizedBox(width: 12),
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

  Widget _stack(
    BuildContext context,
    BacklitPart part,
    TextStyle style,
  ) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 56),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
      child: BacklitWords(
        style: style,
        textAlign: TextAlign.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Builder(
              builder: (context) => IconTheme.merge(
                data: const IconThemeData(size: 22),
                child: destination.icon,
              ),
            ),
            const SizedBox(height: 2),
            // One line: where a long name has no room, all of them step down
            // together, each being as wide as the longest.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: _widest(context, names, style),
                child: Text(destination.label, maxLines: 1, softWrap: false),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// How wide the longest of [names] is on one line.
double _widest(BuildContext context, Iterable<String> names, TextStyle style) {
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
