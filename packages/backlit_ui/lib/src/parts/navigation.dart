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
/// The place that is open lies on a raised panel with a lamp behind it, which
/// glides to the next.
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
      child: BacklitSurface(
        isWall: true,
        // It hangs over the strip of wall that the page goes out into.
        over: c.wall,
        face: BacklitFace(
          fill: c.panel,
          radius: 33,
          touch: 0,
          // Away, it leaves no light at the foot of the page.
          lamp: showNavigation && !part.isPlain
              ? const BacklitLamp(power: 0.1, gap: 16)
              : null,
          edge: part.isPlain ? backlitPlainEdge(part) : null,
        ),
        effects: part.effects,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: details.group(
            BacklitLampRow(
              index: selectedIndex,
              expand: true,
              lamp: backlitChosenPanel(
                context,
                layers,
                radius: 28,
                lamp: const BacklitLamp(power: 0.24, gap: 7),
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
        width: wide ? 240 : 92,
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
                  child: details.group(
                    BacklitLampRow(
                      index: selectedIndex,
                      direction: Axis.vertical,
                      expand: true,
                      gap: 4,
                      lamp: backlitChosenPanel(
                        context,
                        layers,
                        radius: wide ? 22 : 24,
                      ),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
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

  final BacklitDestination destination;
  final bool open, wide;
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
    final shown = !open && (part.isOver || part.isFocused);
    return BacklitPressable(
      child: BacklitSurface(
        states: part.states,
        effects: part.effects,
        face: BacklitFace(
          fill: (part.isPlain && part.isPressed ? part.raised : c.panel)
              .withValues(alpha: shown ? 1 : 0),
          radius: wide ? 22 : 28,
          touch: open ? 0 : 1,
          line: part.isFocused ? 1 : 0,
        ),
        child: wide ? _row(part, type.label, ink) : _stack(part, ink),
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

  Widget _stack(BacklitPart part, Color ink) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 56),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
      child: BacklitWords(
        style: part.text(part.theme.textTheme.caption, ink),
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
