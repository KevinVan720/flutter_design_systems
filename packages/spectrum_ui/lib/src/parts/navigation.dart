import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'badge.dart';
import 'common.dart';
import 'opening.dart';
import 'tooltip.dart';

/// Where the places of a [SpectrumScaffold] stand: at the page's foot, or in a
/// column beside it, as icons or with their names.
///
/// {@category Navigation}
typedef SpectrumNavigationMode = RawNavigationMode;

/// What the way back does in a [SpectrumScaffold.branches].
///
/// {@category Navigation}
typedef SpectrumBackBehavior = RawBranchBackBehavior;

/// One place of an app.
///
/// {@category Navigation}
@immutable
class SpectrumDestination {
  /// A place called [label].
  const SpectrumDestination({
    required this.icon,
    required this.label,
    this.badge,
  });

  /// Its icon.
  final Widget icon;

  /// Its name.
  final String label;

  /// How many things are new there: a number beside its name, a dot on its
  /// icon.
  final String? badge;
}

/// An app's frame: its places and the page of the open one.
///
/// On a phone the places are a bar at the foot, in a wider window a column of
/// icons, and from 1000 on a side navigation with their names.
///
/// ```dart
/// SpectrumScaffold(
///   destinations: const [
///     SpectrumDestination(
///       icon: SpectrumIcon(SpectrumIcons.home),
///       label: 'Home',
///     ),
///     SpectrumDestination(
///       icon: SpectrumIcon(SpectrumIcons.folder),
///       label: 'Projects',
///     ),
///   ],
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
///   body: pages[place],
/// )
/// ```
///
/// {@category Navigation}
class SpectrumScaffold extends StatelessWidget {
  /// The places [destinations] round [body].
  const SpectrumScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.action,
    this.header,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = modeFor,
    this.style,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = true;

  /// A frame whose places each keep pages of their own open, one on another.
  const SpectrumScaffold.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.action,
    this.header,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = modeFor,
    this.style,
  }) : body = null;

  /// The places, in order.
  final List<SpectrumDestination> destinations;

  /// Which one is open.
  final int selectedIndex;

  /// Called with the place chosen.
  final ValueChanged<int> onDestinationSelected;

  /// The open page.
  final Widget? body;

  /// Each place's first page.
  final List<WidgetBuilder>? branches;

  /// Each place's navigator, to open pages from outside it.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// What the way back does on a place's first page.
  final SpectrumBackBehavior backBehavior;

  /// Whether the bar at the foot goes while a page is open over a place's
  /// first one.
  final bool hideBarOnPush;

  /// A button over the end of the page's foot, a
  /// `SpectrumFloatingActionButton`, where the places are a bar.
  final Widget? action;

  /// What stands over the places in the side navigation: the app's name.
  final Widget? header;

  /// What stands under them: the settings, an account.
  final Widget? footer;

  /// Whether the places show.
  final bool showNavigation;

  /// Where they stand in a window this wide.
  final RawNavigationModeForWidth modeForWidth;

  /// The places' look over [SpectrumThemeData.navigationStyle]: their words and
  /// icons, and the ground under them.
  final SpectrumStyle? style;

  /// Where the places stand when nothing else is said: at the foot under 600,
  /// as icons under 1000, with their names from there on.
  static RawNavigationMode modeFor(double width) => width < 600
      ? RawNavigationMode.bar
      : width < 1000
      ? RawNavigationMode.rail
      : RawNavigationMode.sidebar;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).navigationStyle];
    final places = [
      for (final d in destinations)
        RawNavigationDestination(label: _spoken(d), icon: d.icon),
    ];
    final cursor = SpectrumPart.cursor(layers);
    Widget place(
      BuildContext context,
      RawNavigationDestination _,
      RawDestinationDetails details,
    ) => _Place(
      destination: destinations[details.index],
      isOpen: details.index == selectedIndex,
      states: details.states,
      layers: layers,
      mode: details.mode,
    );
    Widget navigation(BuildContext context, RawNavigationDetails details) =>
        details.mode == RawNavigationMode.bar
        ? RawToasterKeepClear(
            child: _Foot(
              layers: layers,
              child: details.group(_row(details.destinations)),
            ),
          )
        : _Column(
            layers: layers,
            isWide: details.mode == RawNavigationMode.sidebar,
            header: header,
            footer: footer,
            safe: true,
            child: details.group(
              _stack([
                for (final (index, place) in details.destinations.indexed)
                  details.mode == RawNavigationMode.rail
                      ? _named(destinations[index], place)
                      : place,
              ]),
            ),
          );
    if (branches case final pages?) {
      return RawAdaptiveShell.branches(
        resizeToAvoidBottomInset: true,
        modeForWidth: modeForWidth,
        showNavigation: showNavigation,
        navigatorKeys: navigatorKeys,
        backBehavior: backBehavior,
        hideBarOnPush: hideBarOnPush,
        destinations: places,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        mouseCursor: cursor,
        destinationBuilder: place,
        navigationBuilder: navigation,
        branches: [
          for (final page in pages) (context) => _withAction(page(context)),
        ],
      );
    }
    return RawAdaptiveShell(
      resizeToAvoidBottomInset: true,
      modeForWidth: modeForWidth,
      showNavigation: showNavigation,
      destinations: places,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      mouseCursor: cursor,
      destinationBuilder: place,
      navigationBuilder: navigation,
      body: _withAction(body!),
    );
  }

  Widget _withAction(Widget page) => action == null
      ? page
      : _Over(modeForWidth: modeForWidth, action: action!, child: page);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('destinations', destinations.length))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        FlagProperty(
          'showNavigation',
          value: showNavigation,
          ifFalse: 'places hidden',
        ),
      )
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// The page with the button over the end of its foot, where the places are a
// bar.
class _Over extends StatelessWidget {
  const _Over({
    required this.modeForWidth,
    required this.action,
    required this.child,
  });

  final RawNavigationModeForWidth modeForWidth;
  final Widget action, child;

  @override
  Widget build(BuildContext context) {
    final shown =
        modeForWidth(MediaQuery.sizeOf(context).width) == RawNavigationMode.bar;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (shown)
          PositionedDirectional(
            end: 16,
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
            child: action,
          ),
      ],
    );
  }
}

Widget _row(List<Widget> places) =>
    Row(children: [for (final place in places) Expanded(child: place)]);

Widget _stack(List<Widget> places) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 6,
  children: places,
);

// The bar at the page's foot: flat, on the app's frame, with a line over it.
class _Foot extends StatelessWidget {
  const _Foot({required this.layers, required this.child});

  final List<SpectrumStyle?> layers;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, layers, const {});
    return DecoratedBox(
      decoration: BoxDecoration(
        color: part.look.backgroundColor ?? part.colors.layer1,
        border: Border(top: BorderSide(color: part.colors.gray[200])),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 1, 4, 0),
          child: child,
        ),
      ),
    );
  }
}

// The places under one another on the app's frame, what stands over them, and
// what stands at the foot; all of it scrolls where there is no room.
class _Column extends StatelessWidget {
  const _Column({
    required this.layers,
    required this.isWide,
    required this.header,
    required this.footer,
    required this.child,
    this.safe = false,
  });

  final List<SpectrumStyle?> layers;
  final bool isWide, safe;
  final Widget? header, footer;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, layers, const {});
    // The names have room to grow with the text.
    final larger = (MediaQuery.textScalerOf(context).scale(16) / 16 - 1).clamp(
      0,
      1,
    );
    final name = part.type.heading.xl;
    final line =
        MediaQuery.textScalerOf(context).scale(name.fontSize!) * name.height!;
    final places = LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: box.hasBoundedHeight ? box.maxHeight : 0,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              child,
              if (footer case final foot? when isWide)
                Padding(padding: const EdgeInsets.only(top: 24), child: foot),
            ],
          ),
        ),
      ),
    );
    final column = SizedBox(
      width: isWide
          ? part.px(240) + 72 * larger
          : math.max(part.px(42), 48) + 16,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header case final top? when isWide) ...[
              // On the line of the page's name beside it.
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: 16 + line),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  heightFactor: 1,
                  child: top,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Expanded(child: places),
          ],
        ),
      ),
    );
    return ColoredBox(
      color: part.look.backgroundColor ?? part.colors.layer1,
      child: safe ? SafeArea(right: false, child: column) : column,
    );
  }
}

String _spoken(SpectrumDestination destination) => destination.badge == null
    ? destination.label
    : '${destination.label}, ${destination.badge}';

/// The places of an app in a bar at the page's foot, by themselves; usually a
/// [SpectrumScaffold] shows them.
///
/// {@category Navigation}
class SpectrumNavigationBar extends StatelessWidget {
  /// The places [destinations], at [selectedIndex].
  const SpectrumNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.style,
  });

  /// The places, in order.
  final List<SpectrumDestination> destinations;

  /// Which one is open.
  final int selectedIndex;

  /// Called with the place chosen; null turns them off.
  final ValueChanged<int>? onDestinationSelected;

  /// The places' look over [SpectrumThemeData.navigationStyle].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).navigationStyle];
    final change = onDestinationSelected;
    return RawTabGroup<int>(
      groupValue: selectedIndex,
      onChanged: change,
      child: _Foot(
        layers: layers,
        child: _row([
          for (final (index, destination) in destinations.indexed)
            RawTabGroupTab<int>(
              value: index,
              enabled: change != null,
              mouseCursor: SpectrumPart.cursor(layers, enabled: change != null),
              builder: (context, states, _) => Semantics(
                label: _spoken(destination),
                child: ExcludeSemantics(
                  child: _Place(
                    destination: destination,
                    isOpen: index == selectedIndex,
                    states: states,
                    layers: layers,
                    mode: RawNavigationMode.bar,
                  ),
                ),
              ),
            ),
        ]),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// The places of an app in a column beside the page, by themselves; usually a
/// [SpectrumScaffold] shows them.
///
/// ```dart
/// SpectrumSideNavigation(
///   destinations: places,
///   selectedIndex: place,
///   onDestinationSelected: (next) => setState(() => place = next),
/// )
/// ```
///
/// {@category Navigation}
class SpectrumSideNavigation extends StatelessWidget {
  /// The places [destinations], at [selectedIndex].
  const SpectrumSideNavigation({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.isCollapsed = false,
    this.header,
    this.footer,
    this.style,
  });

  /// The places, in order.
  final List<SpectrumDestination> destinations;

  /// Which one is open.
  final int selectedIndex;

  /// Called with the place chosen; null turns them off.
  final ValueChanged<int>? onDestinationSelected;

  /// Whether only the icons show.
  final bool isCollapsed;

  /// What stands over the places while their names show.
  final Widget? header;

  /// What stands under them.
  final Widget? footer;

  /// The places' look over [SpectrumThemeData.navigationStyle].
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).navigationStyle];
    final change = onDestinationSelected;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: _Column(
        layers: layers,
        isWide: !isCollapsed,
        header: header,
        footer: footer,
        child: _stack([
          for (final (index, destination) in destinations.indexed)
            (isCollapsed ? _named : _plain)(
              destination,
              RawButton(
                onPressed: change == null ? null : () => change(index),
                selected: index == selectedIndex,
                semanticSelected: index == selectedIndex,
                semanticLabel: _spoken(destination),
                excludeSemantics: true,
                mouseCursor: SpectrumPart.cursor(
                  layers,
                  enabled: change != null,
                ),
                builder: (context, states, _) => _Place(
                  destination: destination,
                  isOpen: index == selectedIndex,
                  states: states,
                  layers: layers,
                  mode: isCollapsed
                      ? RawNavigationMode.rail
                      : RawNavigationMode.sidebar,
                ),
              ),
            ),
        ]),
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
        FlagProperty('isCollapsed', value: isCollapsed, ifTrue: 'collapsed'),
      )
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// An icon alone says its name to a pointer that rests on it and to the keys; a
// screen reader has it already.
Widget _named(SpectrumDestination destination, Widget place) => SpectrumTooltip(
  richMessage: Text(destination.label),
  placement: SpectrumPlacement.end,
  wait: const Duration(milliseconds: 500),
  child: place,
);

Widget _plain(SpectrumDestination _, Widget place) => place;

// One place: a tile in the bar, an icon or a row in the column.
class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.isOpen,
    required this.states,
    required this.layers,
    required this.mode,
  });

  final SpectrumDestination destination;
  final bool isOpen;
  final Set<WidgetState> states;
  final List<SpectrumStyle?> layers;
  final RawNavigationMode mode;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(
      context,
      [
        // The ground is the bar's or the column's.
        for (final layer in layers) spectrumItemStyle(layer),
      ],
      {...states, if (isOpen) WidgetState.selected},
    );
    return switch (mode) {
      RawNavigationMode.bar => _tile(part),
      RawNavigationMode.rail => _icon(part),
      _ => _name(part),
    };
  }

  Color _ink(SpectrumPart part) => part.ink(
    isOpen
        ? part.colors.body
        : part.isDisabled
        ? part.colors.disabled
        : part.isActive
        ? part.colors.body
        : part.colors.subdued,
  );

  Widget _sign(SpectrumPart part, double size) {
    final icon = IconTheme.merge(
      data: IconThemeData(
        color: part.iconInk(_ink(part)),
        size: part.look.iconSize ?? size,
        applyTextScaling: false,
      ),
      child: destination.icon,
    );
    return destination.badge == null
        ? icon
        : SpectrumNotificationBadge(semanticLabel: '', child: icon);
  }

  // Its icon over its name; the open one on a grey tile.
  Widget _tile(SpectrumPart part) {
    final c = part.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
      child: part.surface(
        SpectrumFace(
          // Under a pointer another place is paler than the open one.
          fill: isOpen
              ? c.gray[part.isActive ? 200 : 100]
              : c.gray[75].withValues(alpha: part.isActive ? null : 0),
          radius: part.corners.control,
          focusGap: -2,
        ),
        child: SizedBox(
          height: 50,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 1,
            children: [
              _sign(part, 24),
              // The names have one line and a fifth of a phone: they grow a
              // little with the text, and no further.
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: part
                      .text(
                        spectrumWeight(part.type.ui.xs, isOpen ? 700 : 400),
                        _ink(part),
                      )
                      .copyWith(fontSize: 12, height: 1.25),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // The short line before the open place, and a paler one under a pointer.
  Widget _marked(SpectrumPart part, {required Widget child}) {
    final c = part.colors;
    return Stack(
      alignment: AlignmentDirectional.centerStart,
      children: [
        child,
        if (isOpen || part.isHovered)
          PositionedDirectional(
            start: 4,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: isOpen
                    ? part.look.sideColor ?? c.gray[800]
                    : c.gray[400],
              ),
              child: SizedBox(width: 2, height: part.px(18)),
            ),
          ),
      ],
    );
  }

  Widget _icon(SpectrumPart part) => SpectrumPressable(
    child: part.surface(
      SpectrumFace(
        fill: part.colors.layer1.withValues(alpha: 0),
        radius: part.corners.control,
        focusGap: -2,
      ),
      child: _marked(
        part,
        child: SizedBox(
          height: part.px(32),
          width: double.infinity,
          child: Center(child: _sign(part, part.line)),
        ),
      ),
    ),
  );

  Widget _name(SpectrumPart part) {
    final ink = _ink(part);
    final many = destination.badge;
    return SpectrumPressable(
      child: part.surface(
        SpectrumFace(
          fill: part.colors.layer1.withValues(alpha: 0),
          radius: part.corners.control,
          focusGap: -2,
        ),
        child: _marked(
          part,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: part.look.minimumSize?.height ?? part.px(32),
            ),
            child: Padding(
              padding: part.padding(
                EdgeInsetsDirectional.fromSTEB(
                  12,
                  (part.px(32) - part.line) / 2,
                  8,
                  (part.px(32) - part.line) / 2,
                ),
              ),
              child: SpectrumWords(
                style: part.text(
                  isOpen ? spectrumWeight(part.words, 700) : part.words,
                  ink,
                ),
                icon: part.iconInk(ink),
                iconSize: part.look.iconSize ?? part.line,
                child: Row(
                  children: [
                    destination.icon,
                    SizedBox(width: part.gap),
                    Expanded(child: Text(destination.label)),
                    if (many != null)
                      Text(
                        many,
                        style: part.type.ui.s.copyWith(
                          color: part.colors.detail,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
