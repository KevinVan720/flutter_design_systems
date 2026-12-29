part of '../stint_sketch.dart';

extension _Today on _WorkspaceState {
  /// The day's page: what the timer is at, what the agents have pencilled in, and
  /// on a loose sheet the plan and who is at what.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      title: w.today,
      acts: [
        if (searchAct case final search?)
          KeyedSubtree(key: commandSpot, child: search),
        // A phone's bar has no place for New and for Settings.
        if (phone) ...[
          Builder(
            builder: (anchor) => _IconAct(
              icon: LucideIcons.plus,
              label: w.startNew,
              act: () => startNew(anchor),
            ),
          ),
          _IconAct(
            icon: LucideIcons.settings2,
            label: w.settings,
            act: () => go(Place.settings),
          ),
        ] else
          const _When(),
      ],
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 820;
            // A phone's tour points at the first question: all of them together
            // are higher than the screen.
            final needs = phone
                ? NeedsYou(spot: needsSpot)
                : KeyedSubtree(key: needsSpot, child: const NeedsYou());
            final loose = _Torn(
              children: [
                KeyedSubtree(key: planSpot, child: const _Plan()),
                const AtWorkNow(),
              ],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (phone) ...[
                  const _When(),
                  const SizedBox(height: SketchSpacing.small),
                ],
                KeyedSubtree(key: timerSpot, child: const _Timer()),
                SizedBox(height: phone ? 24 : 28),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 28,
                    children: [
                      Expanded(flex: 7, child: PagePart(child: needs)),
                      Expanded(flex: 5, child: PagePart(child: loose)),
                    ],
                  )
                else ...[
                  needs,
                  const SizedBox(height: 28),
                  loose,
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The day, and a word to the reader, as one heads a page.
class _When extends StatelessWidget {
  const _When();

  @override
  Widget build(BuildContext context) {
    final w = context.words, t = context.sketchTheme.textTheme;
    return Text(
      [w.greeting, w.dayHeading(studyToday)].join(w.dot),
      style: t.bodySmall,
    );
  }
}

/// What Maya is at, on a dial she fills in as the time goes, and the clock.
/// Stopped, it stays, with the task it would start.
class _Timer extends StatelessWidget {
  const _Timer();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final t = context.sketchTheme, colors = t.colors;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showSketchCommandPalette(
      context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          SketchCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    final figures = t.textTheme.figure.copyWith(
      fontSize: 40,
      height: 1.2,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget reading(DateTime now) {
      final value = w.elapsed(
        running == null ? Duration.zero : now.difference(running.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            textDirection: TextDirection.ltr,
            maxLines: 1,
            style: figures.copyWith(
              color: active ? colors.text : colors.textMuted,
            ),
          ),
        ),
      );
    }

    final clock = running == null
        ? reading(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => reading(now.data!),
          );

    Widget minutely(Widget Function(DateTime now) builder) =>
        StreamBuilder<DateTime>(
          stream: c.ticks(const Duration(minutes: 1)),
          initialData: c.repository.now(),
          builder: (context, time) => builder(time.data!),
        );
    final dial = minutely((now) {
      final spent = active ? c.estimateAt(now) : null;
      return _Dial(
        share: spent == null ? 0 : spent.spent / math.max(1, spent.estimate),
      );
    });
    final title = shown == null ? w.noTimerTasks : w.text(shown.title);
    final heading = context.isPhone ? t.textTheme.title : t.textTheme.headline;
    String facts(DateTime now) => [
      if (active) ...[
        c.projectName(task.project),
        if (c.estimateAt(now) case final spent?)
          w.spentOfEstimate(spent.spent, spent.estimate)
        else
          w.since(running.start),
      ] else
        w.stoppedTimer,
    ].join(w.dot);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: heading),
        minutely((now) => Text(facts(now), style: t.textTheme.bodySmall)),
      ],
    );
    Widget start({required bool wide}) => SketchButton.primary(
      icon: SketchIcon(active ? LucideIcons.square : LucideIcons.play),
      expand: wide,
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      child: Text(active ? w.stopTimer : w.startTimer),
    );
    Widget turn({required bool wide}) => SketchButton(
      expand: wide,
      onPressed: choices.isEmpty ? null : pick,
      child: Text(w.switchTask),
    );

    return LayoutBuilder(
      builder: (context, box) {
        double line(String words, TextStyle style) =>
            widthOfAll(context, [TextSpan(text: words)], style);
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final said = math.max(
          line(title, heading),
          line(facts(c.repository.now()), t.textTheme.bodySmall),
        );
        final figure = widthOfTimer(context, figures);
        // The dial, what is between them, and the two keys.
        final rest = 72 + 3 * 20 + 250 * scale;
        final one = box.maxWidth >= rest + said + figure;
        // The figures stand under the words where a line has no room for both.
        if (one ||
            box.maxWidth >= rest + math.max(said, figure) ||
            box.maxWidth >= 700 * scale) {
          return Row(
            spacing: 20,
            children: [
              SizedBox.square(dimension: 72, child: dial),
              Expanded(
                child: one
                    ? words
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [words, clock],
                      ),
              ),
              if (one) clock,
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [start(wide: false), turn(wide: false)],
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SketchSpacing.medium,
          children: [
            Row(
              spacing: SketchSpacing.regular,
              children: [
                SizedBox.square(dimension: 64, child: dial),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [words, clock],
                  ),
                ),
              ],
            ),
            StintPair(first: start(wide: true), second: turn(wide: true)),
          ],
        );
      },
    );
  }
}

/// A dial with [share] of its round hatched: how much of a task's time is gone.
/// Past all of it the hatching is red.
class _Dial extends StatelessWidget {
  const _Dial({required this.share});

  final double share;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors;
    final gone = share.clamp(0.0, 1.0);
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          SketchFrame(
            seed: 0xd1a1,
            decoration: SketchDecoration(
              round: true,
              fill: c.surface,
              edge: c.pencil,
              stroke: t.stroke,
            ),
          ),
          if (gone > 0)
            ClipPath(
              clipper: _Wedge(gone),
              clipBehavior: gone < 1 ? Clip.antiAlias : Clip.none,
              child: SketchFrame(
                seed: 0xd1a1,
                decoration: SketchDecoration(
                  round: true,
                  hatch: share > 1 ? c.danger : c.accent,
                ),
              ),
            ),
          CustomPaint(painter: _DialPainter(c.text, gone)),
        ],
      ),
    );
  }
}

/// The part of a round between twelve and where its hand is.
class _Wedge extends CustomClipper<Path> {
  const _Wedge(this.share);

  final double share;

  @override
  Path getClip(Size size) => share >= 1
      ? (Path()..addRect(Offset.zero & size))
      : (Path()
          ..moveTo(size.width / 2, size.height / 2)
          ..arcTo(Offset.zero & size, -math.pi / 2, 2 * math.pi * share, false)
          ..close());

  @override
  bool shouldReclip(_Wedge old) => share != old.share;
}

/// A dial's four marks and its hand.
class _DialPainter extends CustomPainter {
  const _DialPainter(this.ink, this.share);

  final Color ink;
  final double share;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero), r = size.shortestSide / 2;
    final line = Paint()
      ..color = ink
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.4;
    Offset at(double turn, double far) =>
        middle +
        Offset.fromDirection(2 * math.pi * turn - math.pi / 2, r * far);
    for (var i = 0; i < 4; i++) {
      canvas.drawLine(at(i / 4, .78), at(i / 4, .9), line);
    }
    canvas
      ..drawLine(middle, at(share, .66), line..strokeWidth = 2.2)
      ..drawCircle(middle, 2.6, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_DialPainter old) => ink != old.ink || share != old.share;
}

/// A loose sheet, torn out along its holes.
class _Torn extends StatelessWidget {
  const _Torn({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.inks;
    return CustomPaint(
      foregroundPainter: _HolesPainter(ink: c.pencil, hole: c.paper),
      child: _Sheet(
        seed: 0x70a4,
        padding: const EdgeInsets.fromLTRB(16, 30, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: children,
        ),
      ),
    );
  }
}

/// The holes the binding's rings went through.
class _HolesPainter extends CustomPainter {
  const _HolesPainter({required this.ink, required this.hole});

  final Color ink, hole;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 30.0;
    final holes = ((size.width - 32) / gap).floor();
    final first = (size.width - (holes - 1) * gap) / 2;
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (var i = 0; i < holes; i++) {
      final at = Offset(first + i * gap, 14);
      canvas
        ..drawCircle(at, 3.6, Paint()..color = hole)
        ..drawCircle(at, 3.6, line);
    }
  }

  @override
  bool shouldRepaint(_HolesPainter old) => ink != old.ink || hole != old.hole;
}

/// The day's plan in Maya's order: a press ticks a task off, its grip moves it, or
/// a long press anywhere on it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return _Section(
      w.todaysPlan,
      end: tasks.isEmpty
          ? null
          : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
      child: tasks.isEmpty
          ? Text(w.noTasksToday, style: context.sketchTheme.textTheme.body)
          : // Tab walks the whole list before what is under it.
            FocusTraversalGroup(
              child: StintGripList(
                builder: (row) => SketchReorderableList<Task>(
                  items: tasks,
                  labelOf: (task) => w.text(task.title),
                  onReorder: c.movePlan,
                  itemBuilder: (_, task) =>
                      row((beside) => _PlanRow(task, beside: beside)),
                ),
              ),
            ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  /// How wide a grip and a box are: who is at work stands under them, their words
  /// under the plan's.
  static const lead = 48.0 + _Tick.side;

  const _PlanRow(this.task, {required this.beside});

  final Task task;

  /// The width the list keeps beside the row for its grip.
  final double beside;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    final reach = EdgeInsetsDirectional.only(start: beside);
    return StintRow(
      reach: reach,
      row: _Press(
        key: ValueKey('plan-${task.id}'),
        onPressed: () => c.changeTasks([task.id], done: !task.done),
        checked: task.done,
        role: RawButtonRole.checkbox,
        label: [
          w.text(task.title),
          c.projectName(task.project),
          if (running) w.runningTimer,
        ].join(w.listSeparator),
        child: Padding(
          padding: reach.add(const EdgeInsets.symmetric(vertical: 8)),
          child: Row(
            spacing: SketchSpacing.medium,
            children: [
              _Tick(task.done),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      w.text(task.title),
                      style: t.textTheme.body.copyWith(
                        color: task.done ? t.colors.textMuted : null,
                        decoration: task.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Text(
                      [
                        c.projectName(task.project),
                        if (running) w.runningTimer,
                      ].join(w.dot),
                      style: t.textTheme.bodySmall,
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

/// A task's box, drawn by hand; what is done is ticked in pen.
class _Tick extends StatelessWidget {
  const _Tick(this.done, {this.size = side});

  final bool done;
  final double size;

  static const side = 24.0;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme, c = t.colors;
    return SizedBox.square(
      dimension: size,
      child: SketchFrame(
        seed: 0x71c,
        decoration: SketchDecoration(
          fill: c.surface,
          edge: done ? c.accent : c.pencil,
          stroke: 1.7,
        ),
        child: SketchSwap<bool>(
          value: done,
          alignment: Alignment.center,
          builder: (_, done) => SizedBox.square(
            dimension: size - 2,
            child: done
                ? CustomPaint(
                    painter: SketchTickPainter(
                      c.accent,
                      roughness: t.effects.line,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
