/// The navigation around an app's pages.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../parts/child_widgets.dart';

import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../parts/shell_destinations.dart';
import 'fab.dart';
import 'nav.dart';

/// The navigation around an app's pages: a bar at the bottom on a phone, a rail
/// at the side from 600 wide, and a rail with labels beside the icons from
/// 1200.
///
/// With [ExpressiveAppShell.branches] every destination keeps its own stack of
/// pages. Use the constructor with a [body] for a router that keeps them.
///
/// ```dart
/// ExpressiveAppShell.branches(
///   destinations: const [
///     ExpressiveNavItem(Icon(ExpressiveSymbols.home), Text('Home')),
///     ExpressiveNavItem(Icon(ExpressiveSymbols.search), Text('Search')),
///     ExpressiveNavItem(Icon(ExpressiveSymbols.settings), Text('Settings')),
///   ],
///   selectedIndex: index,
///   onDestinationSelected: (i) => setState(() => index = i),
///   branches: [
///     (context) => const HomePage(),
///     (context) => const SearchPage(),
///     (context) => const SettingsPage(),
///   ],
/// )
/// ```
class ExpressiveAppShell extends StatelessWidget {
  /// A layout around a [body] of your own.
  const ExpressiveAppShell({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.showNavigation = true,
    this.action,
    super.key,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// A layout in which every destination keeps its own pages.
  ///
  /// Push one with `Navigator.of(context).push`. The root navigator covers the
  /// navigation too.
  const ExpressiveAppShell.branches({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.action,
    super.key,
  }) : body = null,
       showNavigation = true;

  /// The destinations, in order: three to five on a phone.
  final List<ExpressiveNavItem> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination pressed, also when it is the
  /// selected one, which then goes back to its first page.
  final ValueChanged<int> onDestinationSelected;

  /// The current page; null with [branches].
  final Widget? body;

  /// The first page of each destination; null with [body].
  final List<WidgetBuilder>? branches;

  /// The navigator keys of the destinations, to push a page from outside, as
  /// from a notification; null creates them.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where back goes from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Whether a page that is pushed hides the bar of a phone, with [branches].
  final bool hideBarOnPush;

  /// Whether the bar of a phone is shown, with a [body].
  final bool showNavigation;

  /// The app's most important action, usually an
  /// [ExpressiveFloatingActionButton]. It is above the bar of a phone, or at
  /// the top of the rail.
  final Widget? action;

  /// The width from which there is a rail in place of the bar.
  static const double railFrom = ExpressiveChromeMetrics.railMinWindowWidth;

  /// The width from which the rail has labels beside the icons.
  static const double expandedFrom =
      ExpressiveChromeMetrics.expandedRailMinWindowWidth;

  /// The kind of navigation for this [width].
  static RawNavigationMode modeFor(double width) => width < railFrom
      ? RawNavigationMode.bar
      : width >= expandedFrom
      ? RawNavigationMode.sidebar
      : RawNavigationMode.rail;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ExpressiveNavItem>('destinations', destinations))
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onDestinationSelected',
          onDestinationSelected,
        ),
      )
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(
        IterableProperty<GlobalKey<NavigatorState>>(
          'navigatorKeys',
          navigatorKeys,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<RawBranchBackBehavior>(
          'backBehavior',
          backBehavior,
          defaultValue: RawBranchBackBehavior.firstDestination,
        ),
      )
      ..add(
        FlagProperty(
          'hideBarOnPush',
          value: hideBarOnPush,
          ifTrue: 'bar hidden on push',
        ),
      )
      ..add(
        FlagProperty(
          'showNavigation',
          value: showNavigation,
          ifFalse: 'navigation hidden',
          defaultValue: true,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('action', action, defaultValue: null));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, room) => _frame(
      context,
      modeFor(
        room.hasBoundedWidth ? room.maxWidth : MediaQuery.widthOf(context),
      ),
    ),
  );

  Widget _frame(BuildContext context, RawNavigationMode mode) {
    final act = action;
    final raw = [
      for (final item in destinations)
        RawNavigationDestination(
          label: expressiveChildText(item.label) ?? '',
          labelWidget: item.label,
          // The shell draws each destination's own indicator and label.
          icon: item.icon,
          selectedIcon: item.selectedIcon,
          enabled: item.enabled,
        ),
    ];
    Widget face(
      BuildContext context,
      RawNavigationDestination _,
      RawDestinationDetails details,
    ) => ExpressiveShellDestination(
      index: details.index,
      states: details.states,
    );
    Widget navigation(BuildContext context, RawNavigationDetails details) =>
        ExpressiveShellDestinations(
          destinations: details.destinations,
          group: details.group,
          child:
              details.mode == RawNavigationMode.bar ||
                  details.mode == RawNavigationMode.top
              ? ExpressiveNavigationBar(
                  destinations: destinations,
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected,
                )
              : ExpressiveNavigationRail(
                  destinations: destinations,
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected,
                  expanded: details.mode == RawNavigationMode.sidebar,
                  header: act == null
                      ? null
                      : SizedBox(
                          width: ExpressiveChromeMetrics.railWidth,
                          child: Center(child: act),
                        ),
                ),
        );
    final bar = mode == RawNavigationMode.bar;
    // On a phone the action stands over each place's first page, above the
    // bar at the end.
    Widget page(Widget child) =>
        bar && act != null ? _ActionOver(action: act, child: child) : child;
    final pages = branches;
    return pages == null
        ? RawAdaptiveShell(
            mode: mode,
            showNavigation: showNavigation,
            destinations: raw,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinationBuilder: face,
            navigationBuilder: navigation,
            body: page(body!),
          )
        : RawAdaptiveShell.branches(
            mode: mode,
            hideBarOnPush: hideBarOnPush,
            backBehavior: backBehavior,
            navigatorKeys: navigatorKeys,
            destinations: raw,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinationBuilder: face,
            navigationBuilder: navigation,
            branches: [
              for (final branch in pages) (context) => page(branch(context)),
            ],
          );
  }
}

/// [child] with the [action] over it in the bottom corner.
class _ActionOver extends StatelessWidget {
  const _ActionOver({required this.action, required this.child});

  final Widget action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final end = Directionality.of(context) == TextDirection.ltr
        ? padding.right
        : padding.left;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        PositionedDirectional(
          end: end + ExpressiveChromeMetrics.fabMargin,
          bottom: padding.bottom,
          child: RawToasterKeepClear(
            child: Padding(
              padding: const EdgeInsets.only(
                bottom: ExpressiveChromeMetrics.fabMargin,
              ),
              child: action,
            ),
          ),
        ),
      ],
    );
  }
}
