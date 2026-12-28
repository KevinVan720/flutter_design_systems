import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The frame of an app: a side with its menu, a header, the page and a footer.
/// On a phone a bar at the top and one at the foot take the places of the header
/// and the side.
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
    required this.child,
  });

  /// What stands over the page on a computer, 64 high or as high as it needs.
  final Widget? header;

  /// What stands beside it on a computer: an [AntSider].
  final Widget? sider;

  /// What stands under it on a computer.
  final Widget? footer;

  /// What stands over the page on a phone: an [AntNavBar].
  final Widget? navBar;

  /// What stands under it on a phone: an [AntTabBar].
  final Widget? tabBar;

  /// Its look over [AntThemeData.layoutStyle]: the grey behind the page.
  final AntStyle? style;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).layoutStyle,
    ], const {});
    final phone = part.isMobile;
    final side = phone ? null : sider;
    final foot = footer;
    final top = phone ? navBar : header;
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
            child: child,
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
      child: phone
          ? column
          : side == null
          ? RawAboveKeyboard(child: column)
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // A message stands in the middle of the page beside it.
                RawToasterKeepClear(edge: RawKeepClearEdge.start, child: side),
                Expanded(child: RawAboveKeyboard(child: column)),
              ],
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<AntStyle>('style', style, defaultValue: null),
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
/// or white, that can be drawn in to its icons.
///
/// ```dart
/// AntSider(
///   collapsed: narrow,
///   onCollapsed: (next) => setState(() => narrow = next),
///   child: AntMenu(dark: true, collapsed: narrow, items: places, ...),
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
    this.dark = true,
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

  /// Whether it is dark, in a light app too.
  final bool dark;

  /// What stands over the menu and does not scroll: the app's sign.
  final Widget? header;

  /// What stands under the menu and does not scroll.
  final Widget? footer;

  /// What a screen reader says of the bar that draws it in.
  final String? semanticLabel;

  /// Its look over [AntThemeData.siderStyle]: the ground.
  final AntStyle? style;

  /// The menu.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final layers = [style, theme.siderStyle];
    final part = AntPart(context, layers, const {});
    final c = part.colors;
    final fill = part.look.backgroundColor ?? (dark ? c.sider : c.container);
    final change = onCollapsed;
    final top = header, foot = footer;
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
              Expanded(child: SingleChildScrollView(child: child)),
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
                    final ink = dark ? const Color(0xFFFFFFFF) : c.text;
                    final ltr = part.direction == TextDirection.ltr;
                    return AntSurface(
                      face: AntFace(
                        fill: Color.alphaBlend(
                          part.isHovered || part.isPressed
                              ? c.fillQuaternary
                              : c.fillQuaternary.withValues(alpha: 0),
                          dark ? const Color(0xFF002140) : fill,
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
      ..add(FlagProperty('dark', value: dark, ifTrue: 'dark'))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
