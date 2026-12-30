part of '../stint_clay.dart';

/// A piece of clay on the table. What is still to do stands up, plump enough to
/// take in the hand; what is [done] is pressed flat into the table.
class _Piece extends StatelessWidget {
  const _Piece({
    required this.child,
    this.done = false,
    this.radius,
    this.states = const {},
  });

  final Widget child;
  final bool done;

  /// Its corner, the large one where null.
  final double? radius;

  /// What a pointer, a finger or the keyboard does with it.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = context.clayTheme, c = theme.colors;
    final corner = radius ?? theme.shapeScheme.corners.large;
    final face = done
        ? _pressedFlat(c, corner)
        : ClaySurfaceDecoration.raised(c, radius: corner);
    return AnimatedClaySurface(
      decoration: face.copyWith(
        press: states.contains(WidgetState.pressed) ? .6 : 0,
        lift: !done && states.contains(WidgetState.hovered) ? .6 : 0,
        focus: states.contains(WidgetState.focused) ? 1 : 0,
        focusColor: c.focus,
      ),
      // What lies in it keeps its room above the foot of a stitched one.
      child: Padding(
        padding: EdgeInsets.only(bottom: done ? 0 : claySeamUnder(context)),
        child: ClaySlabCorner(radius: corner, child: child),
      ),
    );
  }
}

/// Clay pressed into the table: a shallow place that keeps its outline.
ClaySurfaceDecoration _pressedFlat(ClayColors c, double radius) {
  final well = ClaySurfaceDecoration.well(
    c,
    color: Color.lerp(c.background, c.well, .55),
    radius: radius,
  );
  return well.copyWith(shadeOpacity: well.shadeOpacity * .7);
}

/// What the lists and rows under it are about is done.
class _Done extends InheritedWidget {
  const _Done({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Done>() != null;

  @override
  bool updateShouldNotify(_Done oldWidget) => false;
}

/// Where a row stands: on the clay of a list or of a card, or, on the table
/// itself, on a piece of its own.
enum _Ground { list, card, table }

class _On extends InheritedWidget {
  const _On(this.ground, {required super.child});

  final _Ground ground;

  static _Ground of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_On>()?.ground ??
      _Ground.table;

  @override
  bool updateShouldNotify(_On oldWidget) => ground != oldWidget.ground;
}

/// Parts of a page that are pieces of their own, so that no card is put under
/// them.
class _Loose extends StatelessWidget {
  const _Loose({required this.child});

  final Widget child;

  static bool of(BuildContext context) =>
      context.findAncestorWidgetOfExactType<_Loose>() != null;

  @override
  Widget build(BuildContext context) => _On(_Ground.table, child: child);
}

/// The room between two pieces on the table.
const _apart = ClaySpacing.medium;

/// A title over a part of a page, and what stands at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) => Row(
    spacing: ClaySpacing.small,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: context.kit.text(context).title),
        ),
      ),
      if (end case final end?)
        DefaultTextStyle.merge(
          style: context.kit.text(context).quiet,
          child: end,
        ),
    ],
  );
}

/// The board: four trays, a piece in them for each task. In the last they are
/// pressed flat.
class _Board extends StatelessWidget {
  const _Board({
    required this.label,
    required this.columns,
    required this.canMove,
    required this.onMove,
    required this.onOpen,
    required this.card,
  });

  final String label;
  final List<RawBoardColumn<Task>> columns;
  final bool Function(RawBoardMove<Task> move) canMove;
  final ValueChanged<RawBoardMove<Task>> onMove;
  final ValueChanged<Task> onOpen;
  final Widget Function(Task task) card;

  static const _side = ClaySpacing.small;

  @override
  Widget build(BuildContext context) {
    final theme = context.clayTheme, c = theme.colors;
    final tray = ClaySurfaceDecoration.well(
      c,
      radius: theme.shapeScheme.corners.large,
    );
    final corner = math.max(0.0, tray.radius - _side);
    // Where the trays don't all fit, they go on to the window's edges.
    return LayoutBuilder(
      builder: (context, box) {
        const least = 4 * 248.0 + 36;
        final over = box.maxWidth < least ? _Page.marginOf(context) : 0.0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -over,
              right: -over,
              top: 0,
              bottom: 0,
              child: _board(context, box, over, tray: tray, corner: corner),
            ),
          ],
        );
      },
    );
  }

  Widget _board(
    BuildContext context,
    BoxConstraints box,
    double over, {
    required ClaySurfaceDecoration tray,
    required double corner,
  }) {
    final theme = context.clayTheme, c = theme.colors;
    final text = context.kit.text(context);
    return RawBoard<Task>(
      padding: EdgeInsets.symmetric(horizontal: over),
      semanticLabel: label,
      columns: columns,
      columnWidth: math.max(
        leastStage(context),
        ((box.maxWidth - 36) / 4).floorToDouble(),
      ),
      keyOf: (task) => task.id,
      labelOf: (task) => context.words.text(task.title),
      canMove: canMove,
      onMove: onMove,
      onActivate: onOpen,
      motion: theme.motion.lift,
      itemsPadding: const EdgeInsets.fromLTRB(
        _side,
        ClaySpacing.hairline,
        _side,
        ClaySpacing.medium,
      ),
      slotBuilder: (_) => ClaySurface(
        decoration: ClaySurfaceDecoration.well(
          c,
          color: Color.lerp(c.well, c.accent, .12),
          radius: corner,
        ),
      ),
      columnBuilder: (context, column, cards) => AnimatedClaySurface(
        // The tray a piece would drop in takes a little of the accent.
        decoration: column.isTarget
            ? tray.copyWith(color: Color.lerp(c.well, c.accent, .1))
            : tray,
        child: ClayCornerClip(
          radius: tray.radius,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 10),
                child: Row(
                  spacing: ClaySpacing.small,
                  children: [
                    Flexible(
                      child: Semantics(
                        header: true,
                        child: Text(column.column.label, style: text.name),
                      ),
                    ),
                    Text(context.words.number(column.count), style: text.quiet),
                  ],
                ),
              ),
              Expanded(child: cards),
            ],
          ),
        ),
      ),
      itemBuilder: (context, task, details) => AnimatedBuilder(
        animation: details.lift,
        builder: (context, child) {
          final up = rawReduceMotionOf(context)
              ? (details.isDragged ? 1.0 : 0.0)
              : details.lift.value.clamp(0.0, 1.0);
          final states = details.states;
          final lying = task.done
              ? _pressedFlat(c, corner)
              : ClaySurfaceDecoration.raised(c, radius: corner);
          // Taken in the hand, a flat one is a whole piece again.
          final held = ClaySurfaceDecoration.raised(
            c,
            radius: corner,
          ).copyWith(elevation: 2.2);
          return Transform.scale(
            scale: 1 + .03 * up,
            child: AnimatedClaySurface(
              decoration: ClaySurfaceDecoration.lerp(lying, held, up).copyWith(
                press:
                    states.contains(WidgetState.pressed) && !details.isDragged
                    ? .6
                    : 0,
                lift: states.contains(WidgetState.hovered) ? .6 : 0,
                focus: states.contains(WidgetState.focused) ? 1 : 0,
                focusColor: c.focus,
              ),
              child: Padding(
                padding: const EdgeInsets.all(ClaySpacing.medium),
                child: SizedBox(width: double.infinity, child: child),
              ),
            ),
          );
        },
        child: card(task),
      ),
    );
  }
}

/// The hours of a few days: each a hollow, its hours standing in it. Today's
/// are in the accent.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
    this.height = 132,
    this.figures = false,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;
  final double height;

  /// Whether each day's hours are written over it.
  final bool figures;

  static const _wide = 18.0;

  @override
  Widget build(BuildContext context) {
    final c = context.clayTheme.colors, w = context.words;
    final text = context.kit.text(context);
    final scale = weekScale(minutes);
    final others = RawPalette.readableTone(c.accent, on: [c.well], ratio: 3.1);
    return Semantics(
      container: true,
      label: [
        label,
        for (final (i, name) in names.indexed)
          '$name ${w.duration(minutes[i])}',
      ].join(w.listSeparator),
      excludeSemantics: true,
      child: BarWords(
        words: w,
        names: names,
        minutes: minutes,
        style: text.small,
        figures: figures,
        builder: (hours) => SizedBox(
          height:
              height * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, name) in names.indexed)
                Expanded(
                  child: Column(
                    spacing: 6,
                    children: [
                      if (figures)
                        Text(
                          hours[i],
                          maxLines: 1,
                          softWrap: false,
                          style: text.small,
                        ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (_, box) => SizedBox(
                            width: _wide,
                            child: ClaySurface(
                              decoration: ClaySurfaceDecoration.well(
                                c,
                                radius: _wide / 2,
                              ),
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: minutes[i] == 0
                                    ? null
                                    : SizedBox(
                                        width: _wide,
                                        height:
                                            (box.maxHeight * minutes[i] / scale)
                                                .clamp(_wide, box.maxHeight),
                                        child: ClaySurface(
                                          decoration:
                                              ClaySurfaceDecoration.raised(
                                                c,
                                                color: i == today
                                                    ? c.accentText
                                                    : others,
                                                radius: _wide / 2,
                                              ).copyWith(shadowOpacity: 0),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        name,
                        maxLines: 1,
                        softWrap: false,
                        style: i == today
                            ? text.small.copyWith(color: c.text)
                            : text.small,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
