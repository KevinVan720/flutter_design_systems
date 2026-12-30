part of '../stint_streamline.dart';

extension _Today on _WorkspaceState {
  /// The cab: the speedometer with the line of stops, and the signals; the
  /// station's board and the week under them.
  Widget today() {
    final acts = [
      if (searchAct case final search?)
        KeyedSubtree(key: commandSpot, child: search),
      if (!wide) ...[
        if (phone)
          Builder(
            builder: (anchor) => _Tool(
              StreamlineIcons.plus,
              label: w.startNew,
              onPressed: () => startNew(anchor),
            ),
          ),
        // The bar has no place for Settings.
        _Tool(
          StreamlineIcons.settings,
          label: w.settings,
          onPressed: () => go(Place.settings),
        ),
      ],
    ];
    // The signals stand beside the cab where the page has room for both.
    final both = _width >= 1180 && !largeText(context);
    return Builder(
      builder: (context) => _Page(
        title: w.greeting,
        acts: acts,
        body: WhenReady(
          this,
          builder: (_) {
            // A signal at stop is heard first, wherever it stands.
            final needs = Semantics(
              container: true,
              explicitChildNodes: true,
              sortKey: const OrdinalSortKey(1),
              child: NeedsYou(spot: needsSpot),
            );
            final line = KeyedSubtree(
              key: planSpot,
              child: _Route(stop: phone ? 58 : 76),
            );
            final cab = _Card(
              child: LayoutBuilder(
                builder: (context, box) {
                  final beside = box.maxWidth >= 600 && !largeText(context);
                  final cab = KeyedSubtree(
                    key: timerSpot,
                    child: _Cab(dial: beside ? 268 : 244),
                  );
                  final plan = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Head(w.todaysPlan, end: const _Stops()),
                      line,
                    ],
                  );
                  if (phone) return cab;
                  return beside
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 24,
                          children: [
                            SizedBox(width: 320, child: cab),
                            Expanded(child: plan),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 24,
                          children: [cab, plan],
                        );
                },
              ),
            );
            Widget after(int place, Widget child) => Semantics(
              container: true,
              explicitChildNodes: true,
              sortKey: OrdinalSortKey(place.toDouble()),
              child: child,
            );
            const board = _Board(), week = _Week();
            Widget column(List<Widget> parts) => StintGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: parts,
              ),
            );
            const gap = SizedBox(height: 18);
            if (!both) {
              return column([
                after(2, cab),
                gap,
                needs,
                gap,
                if (phone) ...[
                  after(
                    3,
                    _Section(
                      title: w.todaysPlan,
                      end: const _Stops(),
                      child: _Card(child: line),
                    ),
                  ),
                  gap,
                ],
                after(4, week),
                gap,
                after(5, board),
              ]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 20,
              children: [
                Expanded(
                  flex: 8,
                  child: column([after(2, cab), gap, after(5, board)]),
                ),
                Expanded(flex: 5, child: column([needs, gap, after(4, week)])),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Builds with the studio's clock, each second while Maya's timer runs.
class _Ticks extends StatelessWidget {
  const _Ticks({required this.builder});

  final Widget Function(DateTime now) builder;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c;
    if (c.data.timer == null) return builder(c.repository.now());
    return StreamBuilder<DateTime>(
      stream: c.ticks(const Duration(seconds: 1)),
      initialData: c.repository.now(),
      builder: (_, now) => builder(now.data!),
    );
  }
}

/// How many of the day's stops are behind.
class _Stops extends StatelessWidget {
  const _Stops();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return tasks.isEmpty
        ? const SizedBox.shrink()
        : Text(w.progress(tasks.where((t) => t.done).length, tasks.length));
  }
}

/// The day's plan as a line of stops in Maya's order, the train at the one that
/// runs or that is next. A press checks a stop off; its grip moves it, or a long
/// press anywhere on it, or Alt and an arrow.
class _Route extends StatefulWidget {
  const _Route({required this.stop});

  /// How high a stop is at least.
  final double stop;

  @override
  State<_Route> createState() => _RouteState();
}

class _RouteState extends State<_Route> with SingleTickerProviderStateMixin {
  late final _ride = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..addStatusListener((_) => setState(() {}));
  final _stops = <String, GlobalKey>{};
  final _whole = GlobalKey();

  /// Where the train stands, by task, and the way of its last ride.
  String? _at;
  Offset _from = Offset.zero, _to = Offset.zero;

  @override
  void dispose() {
    _ride.dispose();
    super.dispose();
  }

  /// The middle of a stop's mark, from the line's top at its start.
  Offset? _middleOf(String? task) {
    final whole = _whole.currentContext?.findRenderObject() as RenderBox?;
    final stop = _stops[task]?.currentContext?.findRenderObject() as RenderBox?;
    if (whole == null || stop == null || !stop.attached || !stop.hasSize) {
      return null;
    }
    return stop.localToGlobal(stop.size.center(Offset.zero), ancestor: whole);
  }

  /// The train goes along the line to the stop it now stands at.
  void _go(String? task) {
    final before = _at, from = _middleOf(before);
    _at = task;
    if (before == null || from == null || rawReduceMotionOf(context)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final to = mounted ? _middleOf(task) : null;
      if (to == null || to == from) return;
      _from = from;
      _to = to;
      unawaited(_ride.forward(from: 0));
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    final (task: running, choices: _, :next) = context.host.timer;
    final active = c.data.timer != null && running != null;
    final at = (active ? running : next)?.id;
    if (at != _at) _go(at);
    if (tasks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Text(w.noTasksToday, style: context.kit.text(context).quiet),
      );
    }
    return Stack(
      key: _whole,
      clipBehavior: Clip.none,
      children: [
        // Tab walks the whole list before what is under it.
        StintGroup(
          child: StintGripList(
            builder: (row) => StreamlineReorderableList<Task>(
              items: tasks,
              keyOf: (task) => task.id,
              labelOf: (task) => w.text(task.title),
              onReorder: c.movePlan,
              itemBuilder: (_, task) => row(
                (beside) => _Stop(
                  task,
                  mark: _stops[task.id] ??= GlobalKey(),
                  beside: beside,
                  height: widget.stop,
                  first: task == tasks.first,
                  last: task == tasks.last,
                  train: task.id == at && !_ride.isAnimating,
                  runs: active && task.id == at,
                ),
              ),
            ),
          ),
        ),
        if (_ride.isAnimating)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ride,
                builder: (context, _) {
                  final at = Offset.lerp(
                    _from,
                    _to,
                    Curves.easeInOutCubic.transform(_ride.value),
                  )!;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: at.dx - _Train.size / 2,
                        top: at.dy - _Train.size / 2,
                        child: _Train(lit: active),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

/// The train itself, from the front: its lamps are lit while the timer runs.
class _Train extends StatelessWidget {
  const _Train({required this.lit});

  final bool lit;

  static const double size = 32;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox.square(
      dimension: size,
      child: StreamlinePaint(
        painter: _TrainPainter(
          lit ? c.accent : c.slot,
          BoxShadow(
            color: lit ? c.lamp.withValues(alpha: .6) : const Color(0x33000000),
            blurRadius: lit ? 10 : 3,
          ),
        ),
        child: Center(
          child: StreamlineIcon(
            _Glyphs.train,
            size: 18,
            color: lit ? c.onAccent : const Color(0xFFFFF4DC),
          ),
        ),
      ),
    );
  }
}

class _TrainPainter extends CustomPainter {
  const _TrainPainter(this.color, this.light);

  final Color color;

  /// What falls on the line round it.
  final BoxShadow light;

  @override
  void paint(Canvas canvas, Size size) {
    final front = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width / 2),
    );
    StreamlineCanvas(canvas)
      ..shadow(front, light)
      ..box(front.deflate(1), color: color)
      ..box(front.deflate(1), color: const Color(0xFFC3CCD5), stroke: 2);
  }

  @override
  bool shouldRepaint(_TrainPainter old) =>
      color != old.color || light != old.light;
}

/// A stop on the line: its mark on the rail, the task beside it.
class _Stop extends StatelessWidget {
  const _Stop(
    this.task, {
    required this.mark,
    required this.beside,
    required this.height,
    required this.first,
    required this.last,
    required this.train,
    required this.runs,
  });

  final Task task;
  final GlobalKey mark;

  /// What the list keeps beside the row: its grip and its own padding.
  final double beside, height;
  final bool first, last, train, runs;

  static const double _rail = 36;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, text = context.kit.text(context);
    final colors = context.colors;
    // The row lights under its grip too, and over the list's own padding.
    return StintRow(
      reach: EdgeInsetsDirectional.only(start: 16, end: beside - 20),
      row: MergeSemantics(
        key: ValueKey('plan-${task.id}'),
        child: Semantics(
          checked: task.done,
          child: RawButton(
            onPressed: () => c.changeTasks([task.id], done: !task.done),
            builder: (context, states, _) => _Lit(
              states,
              child: CustomPaint(
                painter: _RailPainter(
                  color: colors.ink.withValues(alpha: .34),
                  at: _rail / 2,
                  first: first,
                  last: last,
                  direction: Directionality.of(context),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height),
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      0,
                      8,
                      beside - 12,
                      8,
                    ),
                    child: Row(
                      spacing: 14,
                      children: [
                        ExcludeSemantics(
                          child: SizedBox(
                            width: _rail,
                            child: Center(
                              child: KeyedSubtree(
                                key: mark,
                                child: train
                                    ? _Train(lit: runs)
                                    : _StopMark(done: task.done),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                w.text(task.title),
                                style: text.row.copyWith(
                                  color: task.done ? text.faint : null,
                                  fontWeight: runs
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  decoration: task.done
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              Text(
                                [
                                  c.projectName(task.project),
                                  if (runs) w.runningTimer,
                                ].join(w.dot),
                                style: text.small.copyWith(
                                  color: colors.inkSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A stop's mark: a chrome ring, filled and checked once the train has left it.
class _StopMark extends StatelessWidget {
  const _StopMark({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? context.good : c.dial,
        border: Border.all(
          color: done ? context.good : c.ink.withValues(alpha: .7),
          width: 3,
        ),
      ),
      child: done
          ? Center(
              child: StreamlineIcon(
                StreamlineIcons.check,
                size: 13,
                color: c.enamel,
              ),
            )
          : null,
    );
  }
}

/// The rail through a stop, from the one before it to the one after.
class _RailPainter extends CustomPainter {
  const _RailPainter({
    required this.color,
    required this.at,
    required this.first,
    required this.last,
    required this.direction,
  });

  final Color color;
  final double at;
  final bool first, last;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final x = direction == TextDirection.rtl ? size.width - at : at;
    final middle = size.height / 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4;
    if (!first) {
      canvas.drawLine(Offset(x, -1), Offset(x, middle - 15), paint);
    }
    if (!last) {
      canvas.drawLine(
        Offset(x, middle + 15),
        Offset(x, size.height + 1),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      color != old.color ||
      at != old.at ||
      first != old.first ||
      last != old.last ||
      direction != old.direction;
}

/// The week so far: what it comes to of what it should.
class _Week extends StatelessWidget {
  const _Week();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, host = context.host;
    final text = context.kit.text(context);
    final week = mondayOf(studyToday), total = c.totalMinutes(week);
    final target = c.settings.weekTarget;
    return _Section(
      title: w.hoursThisWeek,
      child: RawButton(
        onPressed: () => host.showThisWeek(),
        semanticLabel: [
          w.ofTarget(total, target),
          w.hoursThisWeek,
        ].join(w.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) => _Card(
          states: states,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                children: [
                  Text(
                    w.duration(total),
                    style: context.look.textTheme.display,
                  ),
                  Text(w.toTarget(total, target), style: text.quiet),
                ],
              ),
              StreamlineProgressBar(
                value: math.min(1, total / math.max(1, target)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
