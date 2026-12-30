import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'badge.dart';
import 'common.dart';
import 'row_face.dart';

/// How a [WeScaffold] shows its places: a bar at the foot, a rail or a
/// sidebar.
///
/// {@category Navigation}
typedef WeNavigationMode = RawNavigationMode;

/// What going back does at the first page of a place of
/// [WeScaffold.branches].
///
/// {@category Navigation}
typedef WeBackBehavior = RawBranchBackBehavior;

/// One place of a [WeScaffold].
///
/// {@category Navigation}
@immutable
class WeDestination {
  /// A place shown as [icon] and [label].
  const WeDestination({
    required this.icon,
    this.selectedIcon,
    required this.label,
    this.badge,
    this.badgeLabel,
  });

  /// Its icon, an outlined one.
  final Widget icon;

  /// The icon while the place is open, the filled one; [icon] when null.
  final Widget? selectedIcon;

  /// Its name.
  final String label;

  /// A short count on the icon, white on red; an empty string for a dot.
  final String? badge;

  /// What a screen reader says for [badge], such as "3 questions"; a count
  /// itself when null.
  final String? badgeLabel;
}

/// An app's places round its pages: a bar of icons and names from edge to edge
/// at a phone's foot, the same bar at the side of a wider window.
///
/// The open place is green, and its icon filled.
///
/// ```dart
/// WeScaffold(
///   destinations: const [
///     WeDestination(
///       icon: WeIcon(WeIcons.home),
///       selectedIcon: WeIcon(WeIcons.homeFilled),
///       label: 'Today',
///     ),
///     WeDestination(
///       icon: WeIcon(WeIcons.checklist),
///       label: 'Tasks',
///     ),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (index) => setState(() => place = index),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class WeScaffold extends StatelessWidget {
  /// The [destinations] round [body].
  const WeScaffold({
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
  /// WeScaffold.branches(
  ///   destinations: places,
  ///   selectedIndex: place,
  ///   onDestinationSelected: (index) => setState(() => place = index),
  ///   branches: [
  ///     (context) => const Today(),
  ///     (context) => const Tasks(),
  ///   ],
  /// )
  /// ```
  const WeScaffold.branches({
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
  final List<WeDestination> destinations;

  /// Which is open.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The open page. It ends over a phone's bar, and over its keyboard, which
  /// covers the bar.
  final Widget? body;

  /// The first page of each place, each in a navigator of its own.
  final List<WidgetBuilder>? branches;

  /// The keys of the places' navigators, to open a page in one from outside.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// What going back does at a place's first page.
  final WeBackBehavior backBehavior;

  /// Whether a phone's bar goes away while a place has a page open over its
  /// first.
  final bool hideBarOnPush;

  /// What stands over the places in the bar at the side, such as the reader's
  /// picture.
  final Widget? header;

  /// What stands at the foot of the bar at the side, such as a button for the
  /// settings.
  final Widget? footer;

  /// Whether the bar shows on a phone; it goes where a page is open over the
  /// place.
  final bool showNavigation;

  /// Which navigation a width gets.
  final RawNavigationModeForWidth modeForWidth;

  /// The places' look over [WeThemeData.navigationStyle]: the words, the icons
  /// and the cursor, in [WidgetState.selected] those of the open place.
  final WeStyle? style;

  /// The bar at the foot under 640, at the side from there. An app that has room
  /// for the names beside the icons gives [RawNavigationMode.sidebar].
  static RawNavigationMode modeFor(double width) =>
      width < 640 ? RawNavigationMode.bar : RawNavigationMode.rail;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).navigationStyle];
    final places = [
      for (final d in destinations)
        RawNavigationDestination(label: _spoken(d), icon: d.icon),
    ];
    final cursor = WePart.cursor(layers);
    Widget place(
      BuildContext context,
      RawNavigationDestination _,
      RawDestinationDetails details,
    ) => details.mode == RawNavigationMode.sidebar
        ? _Name(
            destination: destinations[details.index],
            open: details.index == selectedIndex,
            states: details.states,
            layers: layers,
          )
        : _Tab(
            destination: destinations[details.index],
            open: details.index == selectedIndex,
            inRail: details.mode == RawNavigationMode.rail,
            states: details.states,
            layers: layers,
          );
    Widget navigation(BuildContext context, RawNavigationDetails details) =>
        details.mode == RawNavigationMode.bar
        ? _Bar(places: details.destinations, wrap: details.group)
        : _Side(
            extended: details.mode == RawNavigationMode.sidebar,
            header: header,
            footer: footer,
            wrap: details.group,
            places: details.destinations,
          );
    final pages = branches;
    return pages == null
        ? RawAdaptiveShell(
            modeForWidth: modeForWidth,
            showNavigation: showNavigation,
            resizeToAvoidBottomInset: true,
            destinations: places,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            mouseCursor: cursor,
            destinationBuilder: place,
            navigationBuilder: navigation,
            body: body!,
          )
        : RawAdaptiveShell.branches(
            modeForWidth: modeForWidth,
            showNavigation: showNavigation,
            resizeToAvoidBottomInset: true,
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
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('destinations', destinations.length))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// The bar at a phone's foot, as deep as the edge under it asks.
class _Bar extends StatelessWidget {
  const _Bar({required this.places, this.wrap});

  final List<Widget> places;
  final Widget Function(Widget child)? wrap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final place in places) Expanded(child: place)],
    );
    return ColoredBox(
      color: WeTheme.of(context).colors.bar,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const WeHairline(),
          SafeArea(top: false, child: wrap?.call(row) ?? row),
        ],
      ),
    );
  }
}

// The bar at the side of a wider window: the same places under each other, or
// with the names beside the icons.
class _Side extends StatelessWidget {
  const _Side({
    required this.extended,
    required this.header,
    required this.footer,
    required this.places,
    this.wrap,
  });

  final bool extended;
  final Widget? header, footer;
  final List<Widget> places;
  final Widget Function(Widget child)? wrap;

  @override
  Widget build(BuildContext context) {
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: places,
    );
    // The names have room to grow with the text.
    final larger = (MediaQuery.textScalerOf(context).scale(10) / 10 - 1).clamp(
      0.0,
      1.0,
    );
    final foot = footer;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header case final top?)
          Padding(
            // Words over the places stand on the line of the page's name.
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: extended ? top : Center(heightFactor: 1, child: top),
          ),
        Expanded(
          child: _overFoot(
            wrap?.call(column) ?? column,
            foot == null
                ? null
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: extended
                        ? foot
                        : Center(heightFactor: 1, child: foot),
                  ),
          ),
        ),
      ],
    );
    return ColoredBox(
      color: WeTheme.of(context).colors.bar,
      child: Stack(
        children: [
          SafeArea(
            left: false,
            right: false,
            // The line at its end is within its width, so that the page beside
            // it begins on a whole pixel.
            child: SizedBox(
              width: extended ? 240 + 80 * larger : 60 + 30 * larger,
              child: content,
            ),
          ),
          const PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            child: WeHairline(direction: Axis.vertical),
          ),
        ],
      ),
    );
  }
}

// The places with [foot] at the column's end; it scrolls with them where there
// is no room for both.
Widget _overFoot(Widget places, Widget? foot) => foot == null
    ? SingleChildScrollView(child: places)
    : LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [places, foot],
            ),
          ),
        ),
      );

// The places as buttons, for a rail that stands by itself.
List<Widget> _places(
  List<WeStyle?> layers,
  List<WeDestination> destinations,
  int selected,
  ValueChanged<int>? onSelected, {
  required bool wide,
}) => [
  for (final (index, destination) in destinations.indexed)
    RawButton(
      onPressed: onSelected == null ? null : () => onSelected(index),
      selected: index == selected,
      semanticSelected: index == selected,
      semanticLabel: _spoken(destination),
      excludeSemantics: true,
      mouseCursor: WePart.cursor(layers, enabled: onSelected != null),
      builder: (context, states, _) => wide
          ? _Name(
              destination: destination,
              open: index == selected,
              states: states,
              layers: layers,
            )
          : _Tab(
              destination: destination,
              open: index == selected,
              inRail: true,
              states: states,
              layers: layers,
            ),
    ),
];

String _spoken(WeDestination destination) {
  final badge = destination.badge;
  final said = badge == null ? null : destination.badgeLabel ?? badge;
  return said == null || said.isEmpty
      ? destination.label
      : '${destination.label}, $said';
}

/// An app's places from edge to edge at a phone's foot: an icon and a name each,
/// green for the open one.
///
/// [WeScaffold] brings one by itself on a narrow window. Use this where an
/// app lays out its own frame.
///
/// ```dart
/// WeNavigationBar(
///   destinations: const [
///     WeDestination(icon: WeIcon(WeIcons.home), label: 'Today'),
///     WeDestination(icon: WeIcon(WeIcons.checklist), label: 'Tasks'),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class WeNavigationBar extends StatelessWidget {
  /// A bar of [destinations] with the one at [selectedIndex] open.
  const WeNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The places, three to five of them.
  final List<WeDestination> destinations;

  /// The open one.
  final int selectedIndex;

  /// Called with the place that is pressed; null turns the bar off.
  final ValueChanged<int>? onDestinationSelected;

  /// Its look over [WeThemeData.navigationStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).navigationStyle];
    final change = onDestinationSelected;
    return RawTabGroup<int>(
      groupValue: selectedIndex,
      onChanged: change,
      child: _Bar(
        places: [
          for (final (index, destination) in destinations.indexed)
            RawTabGroupTab<int>(
              value: index,
              enabled: change != null,
              mouseCursor: WePart.cursor(layers, enabled: change != null),
              builder: (context, states, _) => Semantics(
                label: _spoken(destination),
                child: ExcludeSemantics(
                  child: _Tab(
                    destination: destination,
                    open: index == selectedIndex,
                    states: states,
                    layers: layers,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// An app's places under each other, for the side of a tablet or a desktop
/// window: the bar of a phone's foot, turned to the side.
///
/// [WeScaffold] brings one by itself on a wider window. Use this where an
/// app lays out its own frame, or in a [WeSideSheet].
///
/// {@category Navigation}
class WeNavigationRail extends StatelessWidget {
  /// A rail of [destinations] with the one at [selectedIndex] open.
  const WeNavigationRail({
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
  final List<WeDestination> destinations;

  /// The open one.
  final int selectedIndex;

  /// Called with the place that is pressed; null turns the rail off.
  final ValueChanged<int>? onDestinationSelected;

  /// Whether the names stand beside the icons, as in a sidebar.
  final bool extended;

  /// What stands over the places.
  final Widget? header;

  /// What stands at the rail's foot.
  final Widget? footer;

  /// Its look over [WeThemeData.navigationStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).navigationStyle];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: _Side(
        extended: extended,
        header: header,
        footer: footer,
        places: _places(
          layers,
          destinations,
          selectedIndex,
          onDestinationSelected,
          wide: extended,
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// A place on the bar or the rail: its icon over its name.
class _Tab extends StatelessWidget {
  const _Tab({
    required this.destination,
    required this.open,
    required this.states,
    required this.layers,
    this.inRail = false,
  });

  final WeDestination destination;
  final bool open, inRail;
  final Set<WidgetState> states;
  final List<WeStyle?> layers;

  @override
  Widget build(BuildContext context) {
    // No tone under a pointer in a tab bar: WeUI's has none.
    final part = WePart(context, layers, {
      ...inRail ? states : states.difference(const {WidgetState.hovered}),
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    final icon = part.iconInk(open ? c.accent : c.inkMuted);
    final ink = part.ink(open ? c.accent : c.ink);
    final glyph = SizedBox.square(
      dimension: 28,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(
            color: icon,
            size: part.look.iconSize ?? 24,
            applyTextScaling: false,
          ),
          child: open
              ? destination.selectedIcon ?? destination.icon
              : destination.icon,
        ),
      ),
    );
    return WePressable(
      child: part.surface(
        WeFace(
          veil: part.isHovered && !part.isPressed ? part.veil : null,
          // From side to side of the rail.
          corners: inRail ? BorderRadius.zero : null,
          focusGap: -4,
        ),
        rim: false,
        child: Opacity(
          opacity: part.isPressed ? 0.5 : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60, minWidth: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (destination.badge case final badge?)
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        glyph,
                        PositionedDirectional(
                          start: badge.isEmpty ? 26 : 23,
                          top: badge.isEmpty ? 0 : -2,
                          child: badge.isEmpty
                              ? const WeBadge()
                              : WeBadge(label: badge),
                        ),
                      ],
                    )
                  else
                    glyph,
                  const SizedBox(height: 2),
                  // Five names have to stand beside each other.
                  MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.5,
                    child: Text(
                      destination.label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: part.text(part.type.micro, ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A place in a column: its icon and its name beside it.
class _Name extends StatelessWidget {
  const _Name({
    required this.destination,
    required this.open,
    required this.states,
    required this.layers,
  });

  final WeDestination destination;
  final bool open;
  final Set<WidgetState> states;
  final List<WeStyle?> layers;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, layers, {
      ...states,
      if (open) WidgetState.selected,
    });
    final c = part.colors;
    return WePressable(
      child: weRow(
        context,
        part,
        selected: open,
        // From side to side of the bar.
        corners: BorderRadius.zero,
        lead: IconTheme.merge(
          data: IconThemeData(
            color: part.iconInk(open ? c.accent : c.ink),
            size: part.look.iconSize ?? 24,
          ),
          child: open
              ? destination.selectedIcon ?? destination.icon
              : destination.icon,
        ),
        title: Text(destination.label),
        end: switch (destination.badge) {
          null => null,
          '' => const WeBadge(),
          final badge => WeBadge(label: badge),
        },
      ),
    );
  }
}
