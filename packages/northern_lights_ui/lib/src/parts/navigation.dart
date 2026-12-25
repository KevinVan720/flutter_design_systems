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
    required this.body,
    this.header,
    this.footer,
    this.showNavigation = true,
    this.modeForWidth = modeFor,
    this.style,
  });

  /// The places, in order.
  final List<AuroraDestination> destinations;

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
    return LayoutBuilder(
      builder: (context, box) => RawAdaptiveShell(
        modeForWidth: modeForWidth,
        showNavigation: showNavigation,
        extendBody: modeForWidth(box.maxWidth) == RawNavigationMode.bar,
        destinations: [
          for (final d in destinations)
            RawNavigationDestination(label: d.label, icon: d.icon),
        ],
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        mouseCursor: AuroraPart.cursor(layers),
        destinationBuilder: (context, _, details) => _Place(
          destination: destinations[details.index],
          open: details.index == selectedIndex,
          wide: details.mode == RawNavigationMode.sidebar,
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
      child: AuroraSurface(
        face: AuroraFace(
          fill: c.float,
          hairline: 0.09,
          radius: 22,
          reach: 0,
          // Away, it leaves no shadow at the foot of the page.
          lift: showNavigation ? 16 : 0,
        ),
        effects: part.effects,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: details.group(
            AuroraLampRow(
              index: selectedIndex,
              expand: true,
              lamp: auroraLamp(
                context,
                layers,
                radius: 17,
                // In the light look the bar is white, and a white piece would not show.
                fill: c.isDark ? null : c.tray,
                flare: const AuroraFlare(
                  strength: 0.62,
                  width: 0.5,
                  height: 20,
                ),
              ),
              children: details.destinations,
            ),
          ),
        ),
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
                  colors: [c.ground.withValues(alpha: 0), c.ground],
                  stops: const [0, 0.55],
                ),
              ),
            ),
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
                    AuroraLampRow(
                      index: selectedIndex,
                      direction: Axis.vertical,
                      expand: true,
                      gap: 2,
                      lamp: auroraLamp(context, layers, radius: wide ? 11 : 17),
                      children: details.destinations,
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

class _Place extends StatelessWidget {
  const _Place({
    required this.destination,
    required this.open,
    required this.wide,
    required this.states,
    required this.layers,
  });

  final AuroraDestination destination;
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
    final shown = !open && (part.isOver || part.isFocused);
    return AuroraPressable(
      child: AuroraSurface(
        states: part.states,
        effects: part.effects,
        face: AuroraFace(
          fill: c.piece.withValues(alpha: shown ? 1 : 0),
          hairline: 0.05,
          radius: wide ? 11 : 17,
          reach: open ? 0 : 1,
          line: part.isFocused ? 1 : 0,
        ),
        child: wide ? _row(part, type.label, ink) : _stack(part, ink),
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

  Widget _stack(AuroraPart part, Color ink) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 52),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
      child: AuroraWords(
        style: part.text(part.theme.textTheme.caption, ink),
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
            // One line: a long name steps down rather than breaking.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(destination.label, maxLines: 1),
            ),
          ],
        ),
      ),
    ),
  );
}
