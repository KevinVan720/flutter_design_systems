import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/frame_scope.dart';
import '../../parts/places.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../icon-button/icon_button.dart';
import '../navigation/navigation.dart';
import '../../knobs.dart' show civicSpringOf;

// A place's glyph in ui_core's terms; Civic's place draws the destination's
// own widget instead.
const Widget _drawnByThePlace = SizedBox.shrink();

/// A button in the navigation of a [CivicAppShell], for the most common action
/// of the app.
///
/// From a window width of [CivicLayout.expanded] it shows the [label]; below,
/// only the [icon].
///
/// ```dart
/// CivicShellAction(
///   icon: Icon(LucideIcons.plus),
///   label: 'Apply for a permit',
///   onPressed: (context) => Navigator.of(context).pushNamed('/apply'),
/// )
/// ```
@immutable
class CivicShellAction {
  /// A button with [icon].
  const CivicShellAction({
    required this.icon,
    required this.onPressed,
    this.label,
    this.accent = false,
    this.key,
  });

  /// The icon.
  final Widget icon;

  /// Called when pressed. The context is below the app's navigator.
  final void Function(BuildContext context) onPressed;

  /// The label, which also names the button for a screen reader. Always set it:
  /// without one a screen reader has no name for the button.
  final String? label;

  /// Whether it has the action colour, to stand out.
  final bool accent;

  /// The key of the button.
  final Key? key;
}

/// The frame of an app: its navigation, with the page beside or above it.
///
/// The navigation is at the bottom on a phone, a narrow column at the side from
/// a window width of [CivicLayout.medium], and a wide one with [brand] from
/// [CivicLayout.expanded].
///
/// With [CivicAppShell.branches] every item has pages of its own: a pushed page
/// leaves the navigation beside it, and a press on the current item goes back
/// to its first page. The unnamed constructor shows [child], such as the one of
/// a router.
///
/// ```dart
/// CivicAppShell.branches(
///   destinations: const [
///     CivicNavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
///     CivicNavigationDestination(icon: Icon(LucideIcons.fileText), label: 'Applications'),
///   ],
///   selectedIndex: index,
///   onDestinationSelected: (i) => setState(() => index = i),
///   branches: [
///     (context) => const HomePage(),
///     (context) => const ApplicationsPage(),
///   ],
/// )
/// ```
class CivicAppShell extends StatelessWidget {
  /// A frame around [child].
  const CivicAppShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required Widget this.child,
    this.action,
    this.brand,
    this.showPlaces = true,
  }) : branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = false;

  /// A frame in which every item has pages of its own, starting with the one in
  /// [branches].
  const CivicAppShell.branches({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.action,
    this.brand,
    this.showPlaces = true,
  }) : child = null;

  /// The items, in order.
  final List<CivicNavigationDestination> destinations;

  /// The index of the current item.
  final int selectedIndex;

  /// Called with the index of the pressed item, also when it is the current
  /// one; null disables them.
  final ValueChanged<int>? onDestinationSelected;

  /// The current page; null with [branches].
  final Widget? child;

  /// The first page of every item; null with [child].
  final List<WidgetBuilder>? branches;

  /// The keys of the items' navigators, to push a page from outside, such as
  /// from a notification; when null, the frame makes its own.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// Where the back button goes from the first page of an item: to the first
  /// item and then out of the app, unless you set it.
  final RawBranchBackBehavior backBehavior;

  /// Whether the navigation at the bottom hides while a page is pushed. At the
  /// side it always stays. Only with [CivicAppShell.branches].
  final bool hideBarOnPush;

  /// A button beside the items; null for none.
  final CivicShellAction? action;

  /// The name of the service, above the items from a window width of
  /// [CivicLayout.expanded].
  final String? brand;

  /// Whether the navigation at the bottom is shown. At the side it always is.
  final bool showPlaces;

  /// Where the navigation is in a window of [width].
  static RawNavigationMode modeFor(double width) => !CivicLayout.isApp(width)
      ? RawNavigationMode.sidebar
      : width >= CivicLayout.medium
      ? RawNavigationMode.rail
      : RawNavigationMode.bar;

  @override
  Widget build(BuildContext context) {
    final pages = branches;
    if (destinations.isEmpty) {
      return child ??
          (pages == null || pages.isEmpty
              ? const SizedBox()
              : pages.first(context));
    }
    // The places' mode and the pages' frame from the one width: the
    // frame's own.
    return LayoutBuilder(
      builder: (context, constraints) => _frame(
        context,
        modeFor(
          constraints.hasBoundedWidth
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width,
        ),
      ),
    );
  }

  Widget _frame(BuildContext context, RawNavigationMode mode) {
    final t = context.civicTheme;
    final styles = [null, t.navigationStyle];
    final labels = [for (final p in destinations) p.label];
    final act = action;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // The places beside the page take no inset on the page's side.
    Widget beside(Widget navigation) => MediaQuery.removePadding(
      context: context,
      removeRight: !rtl,
      removeLeft: rtl,
      child: navigation,
    );
    // ui_core's places carry a glyph of their own; Civic's are widgets,
    // drawn by the place from the destination itself.
    final raw = [
      for (final p in destinations)
        RawNavigationDestination(
          label: p.label,
          icon: _drawnByThePlace,
          data: p,
        ),
    ];
    Widget place(
      BuildContext context,
      RawNavigationDestination destination,
      RawDestinationDetails details,
    ) {
      final selected = details.states.contains(WidgetState.selected);
      // The key a test finds the place by, as the place's own.
      return KeyedSubtree(
        key: destinations[details.index].key,
        child: details.mode == RawNavigationMode.sidebar
            ? CivicSidePlace(
                styles: styles,
                label: destination.label,
                labelWidget: destinations[details.index].labelWidget,
                states: details.states,
                selected: selected,
              )
            : CivicBarPlace(
                styles: styles,
                icon: destinations[details.index].icon,
                selectedIcon: destinations[details.index].selectedIcon,
                label: destination.label,
                labelWidget: destinations[details.index].labelWidget,
                states: details.states,
                selected: selected,
                rail: details.mode == RawNavigationMode.rail,
              ),
      );
    }

    Widget navigation(BuildContext context, RawNavigationDetails details) =>
        switch (details.mode) {
          // A phone: the places along the foot, the act's square at their
          // end. A bar is a tab bar to a screen reader, which holds its tabs
          // alone: the shell's group stands round the places, the act
          // outside it. Civic's places never stand in a header ([modeFor]).
          RawNavigationMode.bar || RawNavigationMode.top => CivicPlacesBand(
            styles: styles,
            labels: labels,
            places: details.destinations,
            group: details.group,
            trailing: act == null
                ? null
                : Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: CivicSpacing.s4,
                      end: CivicSpacing.s8,
                    ),
                    child: _Act(act, wide: false),
                  ),
          ),
          // A tablet: the phone's places down the start, the act over them.
          RawNavigationMode.rail => beside(
            CivicPlacesRail(
              styles: styles,
              labels: labels,
              lead: act == null ? null : _Act(act, wide: false),
              places: details.destinations,
            ),
          ),
          RawNavigationMode.sidebar => beside(
            CivicPlacesSide(
              styles: styles,
              headerInset: brand == null
                  ? CivicSpacing.s24
                  : MediaQuery.paddingOf(context).top +
                        civicHeaderInset(context, context.civicText.headingS),
              header: brand == null
                  ? null
                  : Text(brand!, style: context.civicText.headingS),
              footer: act == null ? null : _Act(act, wide: true),
              places: details.destinations,
            ),
          ),
        };

    final pages = branches;
    // The pages' bar and column line up with the places beside them.
    return CivicFrameScope(
      besideNavigation: mode != RawNavigationMode.bar,
      pageWidth: CivicFrameScope.pageWidthOf(context),
      child: pages == null
          ? RawAdaptiveShell(
              navigationMotion: RawMotion.spring(
                dampingRatio: civicSpringOf(context.civicTheme.motion.panel)
                    .dampingRatio,
                stiffness: civicSpringOf(context.civicTheme.motion.panel)
                    .stiffness,
              ),
              modeForWidth: modeFor,
              showNavigation: showPlaces,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinations: raw,
              destinationBuilder: place,
              navigationBuilder: navigation,
              body: child!,
            )
          : RawAdaptiveShell.branches(
              navigationMotion: RawMotion.spring(
                dampingRatio: civicSpringOf(context.civicTheme.motion.panel)
                    .dampingRatio,
                stiffness: civicSpringOf(context.civicTheme.motion.panel)
                    .stiffness,
              ),
              modeForWidth: modeFor,
              showNavigation: showPlaces,
              hideBarOnPush: hideBarOnPush,
              backBehavior: backBehavior,
              navigatorKeys: navigatorKeys,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinations: raw,
              destinationBuilder: place,
              navigationBuilder: navigation,
              branches: pages,
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('selectedIndex', selectedIndex))
      ..add(IntProperty('branches', branches?.length, defaultValue: null))
      ..add(StringProperty('brand', brand, defaultValue: null))
      ..add(
        FlagProperty(
          'hideBarOnPush',
          value: hideBarOnPush,
          ifFalse: 'bar under pushed pages',
        ),
      )
      ..add(
        FlagProperty('showPlaces', value: showPlaces, ifFalse: 'places hidden'),
      );
  }
}

/// The button of the navigation.
class _Act extends StatelessWidget {
  const _Act(this.action, {required this.wide});

  final CivicShellAction action;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final (fill, ink) = action.accent
        ? (t.action, t.onAction)
        : (t.textPrimary, t.background);
    final words = action.label;
    void press() => action.onPressed(context);
    if (wide && words != null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: action.accent
            ? CivicButton(
                key: action.key,
                icon: action.icon,
                expand: false,
                onPressed: press,
                child: Text(words),
              )
            : CivicButton.secondary(
                key: action.key,
                icon: action.icon,
                expand: false,
                onPressed: press,
                child: Text(words),
              ),
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: CivicIconButton(
        key: action.key,
        icon: action.icon,
        semanticLabel: words ?? '',
        onPressed: press,
        style: CivicStyle(
          backgroundColor: WidgetStatePropertyAll(fill),
          foregroundColor: WidgetStatePropertyAll(ink),
        ),
      ),
    );
  }
}
