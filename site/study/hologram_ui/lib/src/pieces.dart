part of '../stint_hologram.dart';

extension _Room on BuildContext {
  HologramThemeData get holo => HologramTheme.of(this);
}

extension on HologramThemeData {
  /// The radius of a corner that is [drawn] in Hologram's own shapes: smaller or
  /// rounder by as much as the theme's corners are.
  double corner(double drawn) => controlRadius < 10
      ? drawn * controlRadius / 10
      : drawn + controlRadius - 10;

  /// Whether a style's cards stand without an outline.
  bool get openCards => RawStyleOf([cardStyle], const {}).sideColor?.a == 0;
}

/// How much of a task is done, 1 for the whole: of an agent's as many as it
/// has gone through, of anybody else's the time on it of its estimate.
double _doneOf(BuildContext context, Task task) {
  if (task.done) return 1;
  final crew = context.crew, c = crew.c;
  var spent = c.data.tracked[task.id] ?? 0;
  for (final now in crew.atWork.where((now) => now.task == task.id)) {
    if ((now.done, now.of) case (final done?, final of?)) return done / of;
    spent += math.max(0, c.repository.now().difference(now.since).inMinutes);
  }
  return task.estimate == 0 ? 0 : spent / task.estimate;
}

/// The light in a pane, risen from its foot as far as [done] goes.
class _Light extends StatelessWidget {
  const _Light(this.done, {this.tone, required this.radius});

  final double done;
  final HologramTone? tone;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = context.holo;
    final light = HologramLight.of(
      HologramSurfaceKind.plane,
      const {WidgetState.selected},
      colors: theme.colors,
      // An app that keeps its panes to their outlines still has its work lit.
      effects: theme.effects.copyWith(fill: math.max(1, theme.effects.fill)),
      tone: tone,
      radius: radius,
    ).copyWith(edge: 0, base: 0, bloom: 0);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: done.clamp(0, 1)),
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          // It ends level, and with no line at its top: words stand over it.
          builder: (context, risen, light) =>
              ClipRect(clipper: _Risen(risen), child: light),
          child: HologramSurface(light: light, child: const SizedBox.expand()),
        ),
      ),
    );
  }
}

/// The line over a pane without an outline: thin for what was planned, strong
/// from its start as far as [done] goes, and in two parts past the plan.
class _Course extends StatelessWidget {
  const _Course(this.done, {required this.states});

  final double done;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final line = context.holo.colors.light;
    final touched =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused);
    Widget stroke(double height, Color color) => SizedBox(
      width: double.infinity,
      height: height,
      child: ColoredBox(color: color),
    );
    return ExcludeSemantics(
      child: Stack(
        children: [
          stroke(1, line.withValues(alpha: touched ? 1 : .45)),
          if (done > 1)
            // Past the plan it breaks, and goes on heavier.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Expanded(flex: 1000, child: stroke(3, line)),
                Expanded(
                  flex: ((done - 1) * 1000).ceil(),
                  child: stroke(8, line),
                ),
              ],
            )
          else
            AnimatedFractionallySizedBox(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 420),
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional.centerStart,
              widthFactor: done.clamp(0, 1),
              child: stroke(3, line),
            ),
        ],
      ),
    );
  }
}

/// The lowest [share] of a box.
class _Risen extends CustomClipper<Rect> {
  const _Risen(this.share);

  final double share;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, size.height * (1 - share), size.width, size.height);

  @override
  bool shouldReclip(_Risen old) => share != old.share;
}

/// A pane. Its outline is what was planned; the light in it, risen from its
/// foot, is how much of that is [done].
class _Pane extends StatelessWidget {
  const _Pane({
    this.done = 0,
    this.tone,
    this.floats = false,
    this.padding = const EdgeInsets.all(20),
    this.states = const {},
    required this.child,
  });

  /// 1 is the whole of the plan. Past that the light fills the pane.
  final double done;
  final HologramTone? tone;

  /// It is in the hand, over the page.
  final bool floats;
  final EdgeInsetsGeometry padding;
  final Set<WidgetState> states;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.holo, radius = theme.panelRadius;
    if (theme.openCards && !floats) {
      final room = padding.resolve(Directionality.of(context));
      return Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: _Course(done, states: states),
          ),
          // Its words begin where its line does.
          StintRoom(
            padding: EdgeInsets.only(top: room.top, bottom: room.bottom),
            child: child,
          ),
        ],
      );
    }
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: _Light(done, tone: tone, radius: radius),
        ),
        Positioned.fill(
          child: HologramSurface(
            kind: floats
                ? HologramSurfaceKind.float
                : HologramSurfaceKind.plane,
            states: states,
            tone: tone,
            effects: theme.effects.copyWith(fill: 0),
            radius: radius,
            child: const SizedBox.expand(),
          ),
        ),
        StintRoom(padding: padding, child: child),
      ],
    );
  }
}

/// Panes side by side, as many as have room, each as high as its neighbours. In
/// more than one row, the rows are as even as they can be: none is left alone
/// where the row over it could give one up.
class _Grid extends StatelessWidget {
  const _Grid({required this.minWidth, required this.children});

  final double minWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const spacing = 12.0;
      final least = MediaQuery.textScalerOf(context).scale(minWidth);
      final most = math.max(
        1,
        ((box.maxWidth + spacing) / (least + spacing)).floor(),
      );
      final rows = (children.length / most).ceil();
      final across = rows < 2 ? most : (children.length / rows).ceil();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: [
          for (var from = 0; from < children.length; from += across)
            StintColumns(
              minWidth: 0,
              spacing: spacing,
              children: [
                for (var i = from; i < from + across; i++)
                  i < children.length ? children[i] : const SizedBox.shrink(),
              ],
            ),
        ],
      );
    },
  );
}

/// Somebody at work: the task, and in its pane how much of it is done.
class _AtWork extends StatelessWidget {
  const _AtWork({
    required this.who,
    required this.title,
    required this.facts,
    required this.time,
    required this.onPressed,
  });

  final String who, title, facts;
  final Widget time;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), crew = context.crew;
    final now = crew.atWork.where((now) => now.who == who).firstOrNull;
    final task = crew.c.data.tasks
        .where((task) => task.id == now?.task)
        .firstOrNull;
    return MergeSemantics(
      child: RawButton(
        onPressed: onPressed,
        builder: (context, states, _) => _Pressed(
          states,
          child: SaysHowFar(
            task?.id ?? '',
            builder: (context) => _Pane(
              done: task == null ? 0 : _doneOf(context, task),
              states: states,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 20,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 2,
                    children: [
                      Text(
                        title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: text.name,
                      ),
                      Text(facts, style: text.quiet),
                    ],
                  ),
                  Row(
                    spacing: 8,
                    children: [
                      _Quiet(child: _Face(who, size: 28)),
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: time,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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

/// A row on the page. A pane comes under it with a pointer, and stays while it is
/// chosen.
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

  /// How far a row runs into the page's margins, and the room at the sides of
  /// what is in it: the same in every density, so its words stay on the page's
  /// edges.
  static const side = 12.0;

  static EdgeInsets paddingOf(BuildContext context) =>
      context.holo.density.padding(const EdgeInsets.symmetric(vertical: 8)) +
      const EdgeInsets.symmetric(horizontal: side);

  @override
  Widget build(BuildContext context) {
    final words = Text(
      title,
      style: context.kit.text(context).row,
      maxLines: titleLines,
      overflow: TextOverflow.ellipsis,
    );
    return StintRow(
      // Its words begin where the page's do.
      reach: const EdgeInsets.symmetric(horizontal: side),
      control: act,
      // A row's dots end where the words over the list do.
      past: act is Row ? _Key.inset : 0,
      // What stands at its end is heard with it.
      row: MergeSemantics(
        child: HologramListRow(
          padding: paddingOf(context),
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

/// The board. A task's outline fills with light as its work is done; what is done
/// is whole, and quiet.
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

  static const _side = 16.0, _foot = 24.0;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), crew = context.crew;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth + 2 * _side;
        final least = leastStage(context) + 2 * _side;
        final fits = wide >= 4 * least;
        // Where the stages don't all fit, they go on to the window's edges.
        final over = fits ? _side : _Page.marginOf(context);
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
                columnWidth: math.max(least, (wide / 4).floorToDouble()),
                itemSpacing: 12,
                keyOf: (task) => task.id,
                labelOf: (task) => context.words.text(task.title),
                canMove: canMove,
                onMove: onMove,
                onActivate: onOpen,
                itemsPadding: const EdgeInsets.fromLTRB(
                  _side,
                  20,
                  _side,
                  32 + _foot,
                ),
                slotBuilder: (context) => HologramSurface(
                  kind: HologramSurfaceKind.control,
                  radius: context.holo.corner(14),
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
                    // The light round a card goes out under the name.
                    Expanded(child: _Fades(child: cards)),
                  ],
                ),
                itemBuilder: (context, task, details) {
                  final stage = crew.stageOf(task);
                  final inside = Padding(
                    // Under a line alone the words begin where it does.
                    padding: EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: context.holo.openCards && !details.isDragged
                          ? 0
                          : 14,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: _Quiet(child: card(task)),
                    ),
                  );
                  final pane = SaysHowFar(
                    task.id,
                    builder: (context) => _Pane(
                      done: _doneOf(context, task),
                      floats: details.isDragged,
                      padding: EdgeInsets.zero,
                      states: details.states,
                      child: inside,
                    ),
                  );
                  final touched =
                      details.isDragged ||
                      details.states.contains(WidgetState.hovered) ||
                      details.states.contains(WidgetState.focused);
                  return stage == Stage.done && !touched
                      ? Opacity(opacity: .6, child: pane)
                      : pane;
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The hours of a few days: light as high as each day's hours, in an outline as
/// high as its [plan].
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
    this.plan = const [],
    this.height = 132,
    this.figures = false,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;

  /// What each day was to have; empty where there is no plan.
  final List<int> plan;
  final double height;

  /// Whether each day's hours are written over it.
  final bool figures;

  @override
  Widget build(BuildContext context) {
    final theme = context.holo, w = context.words;
    final text = context.kit.text(context);
    final scale = weekScale([...minutes, ...plan]);
    Widget day(int i, double room) {
      final done = room * minutes[i] / scale;
      final planned = plan.isEmpty ? 0.0 : room * plan[i] / scale;
      return Stack(
        alignment: Alignment.bottomCenter,
        children: [
          if (planned > 0)
            SizedBox(
              width: 36,
              height: planned,
              child: HologramSurface(
                effects: theme.effects.copyWith(fill: 0),
                radius: theme.corner(6),
                child: const SizedBox.expand(),
              ),
            ),
          SizedBox(
            width: 36,
            height: math.max(3, done),
            child: HologramSurface(
              kind: done < 3
                  ? HologramSurfaceKind.track
                  : HologramSurfaceKind.plane,
              states: {if (i == today) WidgetState.selected},
              radius: theme.corner(done < 3 ? 1.5 : 6),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      );
    }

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
                    spacing: 8,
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
                          builder: (context, box) => Align(
                            alignment: Alignment.bottomCenter,
                            child: day(i, box.maxHeight),
                          ),
                        ),
                      ),
                      Text(
                        name,
                        maxLines: 1,
                        softWrap: false,
                        style: i == today
                            ? text.small.copyWith(color: theme.colors.ink)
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
