import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../parts/shell_faces.dart';
import '../parts/side_inset.dart';
import '../theme.dart';
import 'nav_bar.dart';
import 'side_bar.dart';
import '../parts/content.dart';

/// The layout of a whole app with destinations: a tab bar on a phone, a rail
/// from [railFrom] wide and a sidebar from [LedgerLayout.wide].
///
/// [LedgerAppShell.branches] gives each destination its own pages, which stay
/// as they are while another one is open. A page pushed on the app's root
/// navigator covers the bar too.
///
/// ```dart
/// LedgerAppShell.branches(
///   destinations: const [
///     LedgerNavItem(Icon(LucideIcons.house), 'Home'),
///     LedgerNavItem(Icon(LucideIcons.list), 'Activity'),
///   ],
///   selectedIndex: index,
///   onDestinationSelected: (i) => setState(() => index = i),
///   brand: Text('Quill'),
///   branches: [
///     (context) => const HomePage(),
///     (context) => const ActivityPage(),
///   ],
/// )
/// ```
class LedgerAppShell extends StatelessWidget {
  /// A layout around a [body] of your own.
  const LedgerAppShell({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.body,
    this.brand,
    this.raised = true,
    this.action,
    super.key,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// A layout in which each destination has pages of its own, starting with its
  /// page in [branches].
  const LedgerAppShell.branches({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.brand,
    this.raised = true,
    this.action,
    super.key,
  }) : body = null;

  /// The destinations.
  final List<LedgerNavItem> destinations;

  /// The index of the selected destination.
  final int selectedIndex;

  /// Called with the index of the destination that is pressed.
  final ValueChanged<int> onDestinationSelected;

  /// The page of the selected destination; null with [branches].
  final Widget? body;

  /// The first page of each destination; null with [body].
  final List<WidgetBuilder>? branches;

  /// The keys of the destinations' navigators, to push a page from outside;
  /// null creates them.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where the system's back button leads from the first page of a destination.
  final RawBranchBackBehavior backBehavior;

  /// Whether a phone's tab bar is hidden while a page is pushed on a
  /// destination.
  final bool hideBarOnPush;

  /// The app's name in the sidebar; null shows none.
  final Widget? brand;

  /// Whether the middle one of five destinations is the main action, as a round
  /// button on a phone.
  final bool raised;

  /// The main action, when it isn't one of the [destinations].
  final LedgerShellAction? action;

  /// The width from which there is a rail in place of the tab bar.
  static const double railFrom = 600;

  /// Whether an app [width] wide has a tab bar, a rail or a sidebar.
  static RawNavigationMode modeFor(double width) => width < railFrom
      ? RawNavigationMode.bar
      : width >= LedgerLayout.wide
      ? RawNavigationMode.sidebar
      : RawNavigationMode.rail;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerNavItem>('destinations', destinations))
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
      ..add(EnumProperty<RawBranchBackBehavior>('backBehavior', backBehavior))
      ..add(
        FlagProperty(
          'hideBarOnPush',
          value: hideBarOnPush,
          ifTrue: 'bar hidden on push',
        ),
      )
      ..add(ledgerSlotProperty('brand', brand, defaultValue: null))
      ..add(FlagProperty('raised', value: raised, ifFalse: 'none raised'))
      ..add(
        DiagnosticsProperty<LedgerShellAction>(
          'action',
          action,
          defaultValue: null,
        ),
      );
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
        // Ledger's bars draw the item's own glyph widget (the item rides in
        // data); ui_core's shell is given a blank glyph it never draws.
        RawNavigationDestination(
          label: item.label,
          icon: const SizedBox.shrink(),
          data: item,
        ),
    ];
    Widget face(
      BuildContext context,
      RawNavigationDestination _,
      RawDestinationDetails details,
    ) => LedgerShellDestination(index: details.index, states: details.states);
    Widget navigation(BuildContext context, RawNavigationDetails details) {
      if (details.mode != RawNavigationMode.bar &&
          details.mode != RawNavigationMode.top) {
        return LedgerShellDestinations(
          destinations: details.destinations,
          child: LedgerSideBar(
            items: destinations,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            raised: raised,
            action: act,
            brand: brand,
            extended: details.mode == RawNavigationMode.sidebar,
          ),
        );
      }
      final bar = LedgerShellDestinations(
        destinations: details.destinations,
        child: LedgerNavBar(
          items: destinations,
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          raised: raised,
          action: act,
        ),
      );
      if (act == null) return bar;
      // The tab bar's act stands among the tabs, but a tab bar holds tabs
      // alone: the tab bar's group stands round the bar, and a screen reader
      // hears the act as a button beside it, over the act's column (a
      // pointer goes through to the act itself). It steps away with the bar.
      final count = destinations.length;
      return LayoutBuilder(
        builder: (context, room) {
          final column =
              (room.maxWidth - 2 * LedgerChromeMetrics.tabBarSide) /
              (count + 1);
          return Stack(
            children: [
              details.group(bar),
              PositionedDirectional(
                start:
                    LedgerChromeMetrics.tabBarSide +
                    LedgerNavBar.discAction(count) * column,
                width: column,
                bottom: 0,
                height: LedgerNavBar.bandIn(
                  context,
                  inset: MediaQuery.paddingOf(context).bottom,
                  count: count,
                  action: true,
                  labels: [
                    for (final item in destinations) item.label,
                    ?act.label,
                  ],
                  width: room.maxWidth,
                ),
                child: Semantics(
                  container: true,
                  button: true,
                  label: act.label,
                  onTap: () => act.onPressed(context),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          );
        },
      );
    }

    final pages = branches;
    // Beside the rail or the side bar the page's masthead heads it.
    return LedgerSideInset(
      inset: 0,
      beside: mode != RawNavigationMode.bar,
      child: pages == null
          ? RawAdaptiveShell(
              mode: mode,
              destinations: raw,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinationBuilder: face,
              navigationBuilder: navigation,
              body: body!,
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
              branches: pages,
            ),
    );
  }
}
