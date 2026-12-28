part of '../stint_backlit.dart';

extension _Lit on BuildContext {
  BacklitThemeData get lit => BacklitTheme.of(this);

  /// For a part whose light says that it is on, or how far something is: less than
  /// a lamp's.
  BacklitStyle get faint =>
      BacklitEffects(light: (lit.effects.light ?? 1) * .4).asStyle();

  /// For a part the look would light because it is chosen: nothing runs there and
  /// nothing waits. In a style without light its line stays.
  BacklitStyle get unlit => lit.effects.light == 0
      ? BacklitEffects.plain.asStyle()
      : const BacklitEffects(light: .001).asStyle();
}

/// A panel in front of the wall. A lamp burns behind it only while what is on it
/// runs, or is what waits for Maya next.
class _Panel extends StatelessWidget {
  const _Panel({
    this.lit = false,
    this.dim = false,
    this.floats = false,
    this.padding = const EdgeInsets.all(24),
    this.radius = 24,
    this.states = const {},
    required this.child,
  });

  final bool lit;

  /// Half as bright, for one of several.
  final bool dim;

  /// It is in the hand, over the page: it throws its light there by itself.
  final bool floats;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Set<WidgetState> states;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.lit, c = theme.colors;
    final plain = theme.effects.light == 0;
    final over =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused);
    return BacklitSurface(
      isWall: true,
      over: floats ? c.wall : null,
      states: states,
      effects: dim
          ? theme.effects.merge(
              BacklitEffects(light: (theme.effects.light ?? 1) * .75),
            )
          : theme.effects,
      face: BacklitFace(
        fill: over ? Color.lerp(c.panel, c.ink, .05)! : c.panel,
        radius: radius,
        gap: 14,
        touch: states.isEmpty ? 0 : 1,
        // As the look lights what runs: the largest thing on a page doesn't
        // shine the most.
        lamp: lit && !plain
            ? BacklitLamp(power: c.isDark ? .16 : .24, gap: 15)
            : null,
        edge: lit && plain ? c.ink : null,
      ),
      child: _Lamp(
        lit: lit,
        child: StintRoom(padding: padding, child: child),
      ),
    );
  }
}

/// Whether the lamp burns behind the panel all this stands on; on the wall itself
/// a main button has its own.
class _Lamp extends InheritedWidget {
  const _Lamp({required this.lit, required super.child});

  final bool lit;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Lamp>()?.lit ?? true;

  @override
  bool updateShouldNotify(_Lamp oldWidget) => lit != oldWidget.lit;
}

/// In here a face only says who: that somebody is at work is said some other way,
/// or it isn't on this.
class _Quiet extends InheritedWidget {
  const _Quiet({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Quiet>() != null;

  @override
  bool updateShouldNotify(_Quiet oldWidget) => false;
}

/// The rows under it tell who is at work: a lamp burns behind each of them.
class _Runs extends InheritedWidget {
  const _Runs({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Runs>() != null;

  @override
  bool updateShouldNotify(_Runs oldWidget) => false;
}

/// A title over a part of a page, and what stands at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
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

/// A row on the wall. A panel comes under it with a pointer, and stays while it
/// is chosen.
class _Line extends StatelessWidget {
  const _Line({
    super.key,
    this.leading,
    required this.title,
    this.titleLines = 2,
    this.facts,
    this.factLines,
    this.trailing,
    this.act,
    this.selected = false,
    this.onPressed,
    this.onHold,
  });

  final Widget? leading;
  final String title;
  final int titleLines;
  final String? facts;
  final int? factLines;
  final Widget? trailing;

  /// What stands on the row's end and is pressed by itself.
  final Widget? act;
  final bool selected;
  final VoidCallback? onPressed, onHold;

  @override
  Widget build(BuildContext context) {
    final words = Text(
      title,
      maxLines: titleLines,
      overflow: TextOverflow.ellipsis,
    );
    return StintRow(
      // Its words begin where the page's do.
      reach: const EdgeInsets.symmetric(horizontal: 14),
      control: act,
      // A row's dots end where the words over the list do.
      past: act is Row ? _Key.inset : 0,
      // What stands at its end is heard with it.
      row: MergeSemantics(
        child: BacklitListTile(
          // The row that is open is a panel; no lamp burns behind it.
          style: const BacklitStyle(
            minimumSize: WidgetStatePropertyAll(Size(0, 60)),
          ).merge(context.unlit),
          leading: leading,
          title: onHold == null
              ? words
              : Semantics(onLongPress: onHold, child: words),
          subtitle: facts == null
              ? null
              : Text(
                  facts!,
                  maxLines: factLines ?? 3,
                  overflow: TextOverflow.ellipsis,
                ),
          trailing: trailing == null && act == null
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    if (trailing case final trailing?) _Quiet(child: trailing),
                    if (act != null) const StintRowSpace(),
                  ],
                ),
          selected: selected,
          onTap: onPressed,
        ),
      ),
    );
  }
}

/// The board on the wall. A lamp burns behind each task that waits for Maya and
/// behind each agent at work; what is done has no panel any more.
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

  static const _least = 260.0, _side = 16.0, _foot = 24.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.lit, c = theme.colors;
    final text = context.kit.text(context), crew = context.crew;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth + 2 * _side;
        final fits = wide >= 4 * _least;
        // Where the stages don't all fit, they go on past the window's edges, for
        // light ends softly at the edge of what scrolls.
        final over = fits ? _side : _Page.marginOf(context) + 24;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -over,
              right: -over,
              top: 0,
              // On to the window's edge: no column ends over it.
              bottom: -_foot,
              child: RawBoard<Task>(
                padding: EdgeInsets.symmetric(horizontal: over - _side),
                semanticLabel: label,
                columns: columns,
                columnSpacing: 0,
                columnWidth: math.max(_least, (wide / 4).floorToDouble()),
                itemSpacing: 12,
                keyOf: (task) => task.id,
                labelOf: (task) => context.words.text(task.title),
                canMove: canMove,
                onMove: onMove,
                onActivate: onOpen,
                itemsPadding: const EdgeInsets.fromLTRB(
                  _side,
                  14,
                  _side,
                  32 + _foot,
                ),
                slotBuilder: (_) => BacklitSurface(
                  effects: theme.effects,
                  face: BacklitFace.opening(fill: c.open, radius: 18, touch: 0),
                  child: const SizedBox.expand(),
                ),
                columnBuilder: (context, column, cards) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _side,
                        vertical: 4,
                      ),
                      child: Row(
                        spacing: 8,
                        children: [
                          Flexible(
                            child: Semantics(
                              header: true,
                              child: Text(
                                column.column.label,
                                style: text.name,
                              ),
                            ),
                          ),
                          Text(
                            context.words.number(column.count),
                            style: text.quiet,
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: cards),
                  ],
                ),
                itemBuilder: (context, task, details) {
                  final stage = crew.stageOf(task);
                  final inside = Padding(
                    padding: const EdgeInsets.all(14),
                    child: SizedBox(
                      width: double.infinity,
                      child: _Quiet(child: card(task)),
                    ),
                  );
                  final touched =
                      details.isDragged ||
                      details.states.contains(WidgetState.hovered) ||
                      details.states.contains(WidgetState.focused);
                  if (stage == Stage.done && !touched) {
                    return Opacity(opacity: .72, child: inside);
                  }
                  return _Panel(
                    lit: stage == Stage.needsYou || details.isDragged,
                    dim: !details.isDragged,
                    floats: details.isDragged,
                    radius: 18,
                    padding: EdgeInsets.zero,
                    states: details.states,
                    child: inside,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The hours of a few days, each an opening in the wall with light in it as high
/// as its hours. Today's is bright.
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

  @override
  Widget build(BuildContext context) {
    final theme = context.lit, c = theme.colors, w = context.words;
    final text = context.kit.text(context);
    final scale = weekScale(minutes);
    return Semantics(
      container: true,
      label: [
        label,
        for (final (i, name) in names.indexed)
          '$name ${w.duration(minutes[i])}',
      ].join(w.listSeparator),
      excludeSemantics: true,
      child: SizedBox(
        height:
            height * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, name) in names.indexed)
              Expanded(
                child: Column(
                  spacing: 8,
                  children: [
                    if (figures)
                      Text(
                        minutes[i] == 0 ? '' : w.chartHours(minutes[i] / 60),
                        maxLines: 1,
                        softWrap: false,
                        style: text.small,
                      ),
                    Expanded(
                      child: BacklitSurface(
                        effects: i == today
                            ? theme.effects
                            : theme.effects.merge(
                                BacklitEffects(
                                  light: (theme.effects.light ?? 1) * .3,
                                ),
                              ),
                        face: BacklitFace.opening(
                          fill: c.open,
                          radius: 11,
                          touch: 0,
                          isUpward: true,
                          level: minutes[i] / scale,
                        ),
                        child: const SizedBox(
                          width: 28,
                          height: double.infinity,
                        ),
                      ),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      softWrap: false,
                      style: i == today
                          ? text.small.copyWith(color: c.ink)
                          : text.small,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
