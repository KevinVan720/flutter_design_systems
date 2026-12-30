import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'badge.dart';
import 'common.dart';
import 'menu.dart';
import 'tab_bar.dart';
import 'way_back.dart';

/// What the way back does on the first page of a place in an
/// [AntLayout.branches].
///
/// {@category Layout}
typedef AntBackBehavior = RawBranchBackBehavior;

/// The frame of an app: a side with its menu, a header, the page and a footer.
/// On a phone a bar at the top and one at the foot take the places of the header
/// and the side.
///
/// With [AntLayout.branches] each place of the app keeps the pages opened in it.
///
/// ```dart
/// AntLayout(
///   sider: AntSider(collapsed: narrow, onCollapsed: setNarrow, child: menu),
///   header: const AppHeader(),
///   navBar: const AntNavBar(title: Text('Projects')),
///   tabBar: tabs,
///   child: const ProjectsPage(),
/// )
/// ```
///
/// {@category Layout}
class AntLayout extends StatelessWidget {
  /// The frame round [child].
  const AntLayout({
    super.key,
    this.header,
    this.sider,
    this.footer,
    this.navBar,
    this.tabBar,
    this.style,
    required Widget this.child,
  }) : items = null,
       selectedIndex = null,
       onChanged = null,
       branches = null,
       navigatorKeys = null,
       backBehavior = RawBranchBackBehavior.firstDestination,
       hideBarOnPush = true,
       showBack = false;

  /// A frame whose places each keep pages of their own open, one on another.
  ///
  /// The places are a bar at a phone's foot and a menu at the side on a
  /// computer. The open one chosen again goes back to its first page. On a phone
  /// each page has an [AntNavBar] of its own; on a computer a page opened with
  /// an [AntPageRoute] has a way back at its head ([showBack]).
  ///
  /// ```dart
  /// AntLayout.branches(
  ///   items: const [
  ///     AntTabBarItem(label: 'Today', icon: AntIcon(AntIcons.homeOutlined)),
  ///     AntTabBarItem(label: 'Projects', icon: AntIcon(AntIcons.folderOutlined)),
  ///   ],
  ///   selectedIndex: place,
  ///   onChanged: (index) => setState(() => place = index),
  ///   branches: [
  ///     (context) => const TodayPage(),
  ///     (context) => const ProjectsPage(),
  ///   ],
  /// )
  /// ```
  const AntLayout.branches({
    super.key,
    required List<AntTabBarItem> this.items,
    required int this.selectedIndex,
    required this.onChanged,
    required List<WidgetBuilder> this.branches,
    this.navigatorKeys,
    this.backBehavior = RawBranchBackBehavior.firstDestination,
    this.hideBarOnPush = true,
    this.showBack = true,
    this.header,
    this.sider,
    this.footer,
    this.style,
  }) : navBar = null,
       tabBar = null,
       child = null;

  /// The places of the app, in order; null with [child].
  final List<AntTabBarItem>? items;

  /// Which of the [items] is open.
  final int? selectedIndex;

  /// Called with the place chosen; null turns them off.
  final ValueChanged<int>? onChanged;

  /// Each place's first page.
  final List<WidgetBuilder>? branches;

  /// Each place's navigator, to open pages from outside it.
  final List<GlobalKey<NavigatorState>>? navigatorKeys;

  /// What the way back does on a place's first page.
  final AntBackBehavior backBehavior;

  /// Whether the bar at a phone's foot goes while a page is open over a place's
  /// first one.
  final bool hideBarOnPush;

  /// Whether a page opened over a place's first one has a way back at its head
  /// on a computer. An [AntNavBar] or an [AntBreadcrumb] on the page takes its
  /// place, and so does a breadcrumb in the [header].
  final bool showBack;

  /// What stands over the page on a computer, 64 high or as high as it needs.
  final Widget? header;

  /// What stands beside it on a computer: an [AntSider]. With
  /// [AntLayout.branches], null is one with a menu of the [items], drawn in to
  /// its icons in a window under 992; where the [header] holds the menu, give a
  /// `SizedBox.shrink()`.
  final Widget? sider;

  /// What stands under it on a computer.
  final Widget? footer;

  /// What stands over the page on a phone: an [AntNavBar].
  final Widget? navBar;

  /// What stands under it on a phone: an [AntTabBar].
  final Widget? tabBar;

  /// Its look over [AntThemeData.layoutStyle]: the grey behind the page.
  final AntStyle? style;

  /// The page; null with [branches].
  final Widget? child;

  @override
  Widget build(BuildContext context) =>
      branches == null ? _frame(context, child!) : _Places(this);

  // The bars and the side round [page]. With [branches] the places are [side],
  // or the bar that [page] draws itself on a phone.
  // What leads back in the header is told to [ways].
  Widget _frame(
    BuildContext context,
    Widget page, {
    Widget? side,
    AntWaysBack? ways,
  }) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).layoutStyle,
    ], const {});
    final phone = part.isMobile;
    final beside = phone ? null : side ?? sider;
    final foot = footer;
    final top = switch (phone ? navBar : header) {
      final bar? when ways != null => AntWaysBackScope(ways: ways, child: bar),
      final bar => bar,
    };
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (top != null)
          phone
              ? top
              : ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 64),
                  child: top,
                ),
        // The bars keep clear of the clock and the home bar for the page.
        Expanded(
          child: MediaQuery(
            data: MediaQuery.of(context)
                .removePadding(
                  removeTop: top != null,
                  removeBottom: phone ? tabBar != null : foot != null,
                )
                .removeViewInsets(removeBottom: phone),
            child: page,
          ),
        ),
        if (phone)
          _OverKeyboard(child: tabBar)
        else if (foot != null)
          DefaultTextStyle(
            style: part.type.base,
            textAlign: TextAlign.center,
            child: LayoutBuilder(
              builder: (context, box) => Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: math.min(50, box.maxWidth * 0.05),
                  vertical: 24,
                ),
                child: foot,
              ),
            ),
          ),
      ],
    );
    return ColoredBox(
      color: part.look.backgroundColor ?? part.colors.layout,
      child: phone && branches != null
          ? page
          : phone
          ? column
          : beside == null
          ? RawAboveKeyboard(child: column)
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // A message stands in the middle of the page beside it.
                RawToasterKeepClear(
                  edge: RawKeepClearEdge.start,
                  child: beside,
                ),
                Expanded(child: RawAboveKeyboard(child: column)),
              ],
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items?.length, defaultValue: null))
      ..add(IntProperty('selectedIndex', selectedIndex, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// The places of an [AntLayout.branches] and their pages: ui_core's shell with
// the bar on a phone, and without its own navigation beside the side.
class _Places extends StatefulWidget {
  const _Places(this.layout);

  final AntLayout layout;

  @override
  State<_Places> createState() => _PlacesState();
}

class _PlacesState extends State<_Places> {
  // The pages stay as a window goes from a phone's width to a computer's.
  final GlobalKey _shell = GlobalKey(debugLabel: 'AntLayout pages');
  final List<GlobalKey<NavigatorState>> _own = [];
  final AntWaysBack _ways = AntWaysBack();

  @override
  void dispose() {
    _ways.dispose();
    super.dispose();
  }

  List<GlobalKey<NavigatorState>> get _navigators {
    if (widget.layout.navigatorKeys case final given?) return given;
    while (_own.length < widget.layout.items!.length) {
      _own.add(GlobalKey(debugLabel: 'AntLayout place ${_own.length}'));
    }
    return _own;
  }

  // The open place chosen again goes back to its first page, as on the bar.
  void _choose(int index) {
    if (index == widget.layout.selectedIndex) {
      _navigators[index].currentState?.popUntil((route) => route.isFirst);
    }
    widget.layout.onChanged!(index);
  }

  @override
  Widget build(BuildContext context) {
    final layout = widget.layout;
    final items = layout.items!;
    final theme = AntTheme.of(context);
    final phone = AntPart(context, [
      layout.style,
      theme.layoutStyle,
    ], const {}).isMobile;
    final bar = [theme.tabBarStyle];
    final media = MediaQuery.of(context);
    final pages = RawAdaptiveShell.branches(
      key: _shell,
      mode: phone ? RawNavigationMode.bar : RawNavigationMode.rail,
      resizeToAvoidBottomInset: true,
      navigatorKeys: _navigators,
      backBehavior: layout.backBehavior,
      hideBarOnPush: layout.hideBarOnPush,
      destinations: [
        for (final item in items)
          RawNavigationDestination(
            label:
                item.semanticLabel ??
                [item.label, ?antBadgeWords(context, item.badge)].join(', '),
            icon: item.icon ?? const SizedBox.shrink(),
            enabled: item.enabled,
          ),
      ],
      selectedIndex: layout.selectedIndex!,
      onDestinationSelected: layout.onChanged,
      mouseCursor: AntPart.cursor(bar, enabled: layout.onChanged != null),
      destinationBuilder: (context, _, details) => AntTabBarPlace(
        item: items[details.index],
        layers: bar,
        states: details.states,
      ),
      navigationBuilder: (context, details) => !phone
          ? const SizedBox.shrink()
          // It stays as high as it is while the keyboard comes up over it.
          : MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(
                  bottom: media.viewPadding.bottom,
                ),
              ),
              child: AntTabBarGround(
                layers: bar,
                child: details.group(
                  Row(
                    children: [
                      for (final place in details.destinations)
                        Expanded(child: place),
                    ],
                  ),
                ),
              ),
            ),
      branches: [
        // The first pages have no way back, and theirs is not the header's.
        for (final page in layout.branches!)
          (context) => AntWayBack(child: Builder(builder: page)),
      ],
    );
    final narrow = media.size.width < 992;
    return layout._frame(
      context,
      AntPlacesScope(showBack: layout.showBack, ways: _ways, child: pages),
      ways: _ways,
      side:
          layout.sider ??
          AntSider(
            collapsed: narrow,
            child: AntMenu<int>(
              collapsed: narrow,
              value: layout.selectedIndex,
              onChanged: layout.onChanged == null ? null : _choose,
              items: [
                for (final (i, item) in items.indexed)
                  AntMenuItem(
                    value: i,
                    label: item.label,
                    icon: item.icon,
                    extra: item.badge,
                    enabled: item.enabled,
                  ),
              ],
            ),
          ),
    );
  }
}

// The foot of a phone's page: the bar, or the keyboard over it where that is
// higher, so that the page ends above both.
class _OverKeyboard extends StatelessWidget {
  const _OverKeyboard({required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: media.viewInsets.bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        // It stays as high as it is while the keyboard comes up over it.
        child: MediaQuery(
          data: media
              .removeViewInsets(removeBottom: true)
              .copyWith(
                padding: media.padding.copyWith(
                  bottom: media.viewPadding.bottom,
                ),
              ),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// The side of an [AntLayout]: a column with the app's sign and its menu, dark
/// or light, that can be drawn in to its icons.
///
/// An [AntMenu] in it is dark or light with it, and what stands in its [header]
/// and its [footer] has the colour of the menu's words.
///
/// ```dart
/// AntSider(
///   collapsed: narrow,
///   onCollapsed: (next) => setState(() => narrow = next),
///   child: AntMenu(
///     collapsed: narrow,
///     items: places,
///     value: place,
///     onChanged: (next) => setState(() => place = next),
///   ),
/// )
/// ```
///
/// {@category Layout}
class AntSider extends StatelessWidget {
  /// A side that holds [child].
  const AntSider({
    super.key,
    this.collapsed = false,
    this.onCollapsed,
    this.width = 200,
    this.collapsedWidth = 80,
    this.dark,
    this.header,
    this.footer,
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// Whether it is drawn in.
  final bool collapsed;

  /// Called with whether it is to be drawn in: a bar at its foot when given.
  final ValueChanged<bool>? onCollapsed;

  /// How wide it is.
  final double width;

  /// How wide it is drawn in.
  final double collapsedWidth;

  /// Whether it has white words on [AntColors.sider], in a light app too, or
  /// dark ones on [AntColors.container]. When null, its ground says it, the
  /// theme's [AntColors.sider] or the one of [style]: white words on a dark
  /// ground, dark ones on a light one.
  final bool? dark;

  /// What stands over the menu and does not scroll: the app's sign.
  final Widget? header;

  /// What stands under the menu and does not scroll.
  final Widget? footer;

  /// What a screen reader says of the bar that draws it in.
  final String? semanticLabel;

  /// Its look over [AntThemeData.siderStyle]: the ground, and the words in the
  /// [header] and the [footer].
  final AntStyle? style;

  /// The menu.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final layers = [style, theme.siderStyle];
    final part = AntPart(context, layers, const {});
    final c = part.colors;
    final fill =
        part.look.backgroundColor ??
        (this.dark ?? true ? c.sider : c.container);
    final dark =
        this.dark ??
        Color.alphaBlend(fill, c.container).computeLuminance() < 0.5;
    final change = onCollapsed;
    // The words over and under the menu have the colour of those in it.
    final ink = part.ink(dark ? const Color(0xFFFFFFFF) : c.text);
    Widget? inked(Widget? child) => child == null
        ? null
        : IconTheme.merge(
            data: IconThemeData(color: ink),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: ink),
              child: child,
            ),
          );
    final top = inked(header), foot = inked(footer);
    // Drawn out, it uncovers the menu as wide as it will be: its rows need that
    // room from the first frame on.
    final inside = collapsed ? null : width - (dark ? 0 : 1);
    return AnimatedContainer(
      duration: rawReduceMotionOf(context) ? Duration.zero : antMid,
      curve: Curves.ease,
      width: collapsed ? collapsedWidth : width,
      decoration: BoxDecoration(
        color: fill,
        border: dark
            ? null
            : BorderDirectional(end: BorderSide(color: c.split)),
      ),
      child: ClipRect(
        child: OverflowBox(
          alignment: AlignmentDirectional.centerStart,
          minWidth: inside,
          maxWidth: inside,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?top,
              Expanded(
                child: AntSideScope(
                  ground: fill,
                  dark: dark,
                  child: SingleChildScrollView(child: child),
                ),
              ),
              ?foot,
              if (change != null)
                RawButton(
                  onPressed: () => change(!collapsed),
                  expanded: !collapsed,
                  semanticLabel:
                      semanticLabel ??
                      (collapsed
                          ? RawWidgetsLocalizations.of(context)
                                .showSidebarTooltip
                          : RawWidgetsLocalizations.of(context)
                                .hideSidebarTooltip),
                  mouseCursor: SystemMouseCursors.click,
                  builder: (context, states, _) {
                    final part = AntPart(context, layers, states);
                    final ltr = part.direction == TextDirection.ltr;
                    return AntSurface(
                      face: AntFace(
                        fill: Color.alphaBlend(
                          part.isHovered || part.isPressed
                              ? c.fillQuaternary
                              : c.fillQuaternary.withValues(alpha: 0),
                          !dark
                              ? fill
                              : fill == const Color(0xFF001529)
                              ? const Color(0xFF002140)
                              : Color.alphaBlend(const Color(0x14FFFFFF), fill),
                        ),
                        radius: 0,
                        focus: part.isFocused,
                        focusGap: -4,
                      ),
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          child: AntIcon(
                            collapsed == ltr
                                ? AntIcons.rightOutlined
                                : AntIcons.leftOutlined,
                            size: 14,
                            color: ink,
                          ),
                        ),
                      ),
                    );
                  },
                ),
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
      ..add(FlagProperty('collapsed', value: collapsed, ifTrue: 'drawn in'))
      ..add(DoubleProperty('width', width))
      ..add(FlagProperty('dark', value: dark, ifTrue: 'dark', ifFalse: 'light'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
