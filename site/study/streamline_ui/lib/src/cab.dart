part of '../stint_streamline.dart';

/// Maya's timer: the speedometer, what runs, and the two keys under it.
class _Cab extends StatelessWidget {
  const _Cab({required this.dial});

  /// How wide the speedometer is.
  final double dial;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _Speedometer(size: dial),
      const SizedBox(height: 14),
      const _TimerTask(),
      const SizedBox(height: 16),
      const _TimerKeys(wide: true),
    ],
  );
}

/// The task's hours on a round dial: the needle at what is spent, red where the
/// estimate ends, and this run's time in the window under the hub.
class _Speedometer extends StatelessWidget {
  const _Speedometer({required this.size});

  final double size;

  /// The minutes from one figure to the next, for no more than nine figures.
  static int _step(int most) => const [
    15,
    30,
    60,
    120,
    240,
    480,
    960,
  ].firstWhere((step) => most / step <= 8, orElse: () => (most / 8).ceil());

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final (:task, choices: _, :next) = context.host.timer;
    return StreamBuilder<DateTime>(
      stream: c.ticks(const Duration(minutes: 1)),
      initialData: c.repository.now(),
      builder: (context, now) {
        final run = task == null ? null : c.estimateAt(now.data!);
        final estimate = math.max(
          15,
          run?.estimate ?? (task ?? next)?.estimate ?? 120,
        );
        final spent = run?.spent ?? 0;
        // Some red after the estimate, and all of what is spent.
        final step = _step((math.max(estimate * 1.2, spent * 1.08)).ceil());
        final full =
            step * (math.max(estimate * 1.2, spent * 1.08) / step).ceil();
        final style = context.look.textTheme.label.copyWith(
          color: context.colors.ink,
          fontSize: size * .062,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        );
        return SizedBox.square(
          dimension: size,
          child: Stack(
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: StreamlineMedia(
                    porthole: true,
                    clipBehavior: Clip.none,
                    child: StreamlinePaint(
                      painter: _DialPainter(
                        estimate: estimate / full,
                        marks: full ~/ step,
                        figures: [
                          for (var i = 0; i <= full ~/ step; i++)
                            step >= 60
                                ? w.number(i * step ~/ 60)
                                : w.number(i * step),
                        ],
                        legend: step >= 60
                            ? w.durationParts(60).last.text.trim()
                            : w.minutes,
                        style: style,
                        scaler: TextScaler.noScaling,
                        colors: context.colors,
                        dark: context.isDark,
                      ),
                      child: RepaintBoundary(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: spent / full),
                          duration: rawReduceMotionOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 900),
                          curve: Curves.easeOutCubic,
                          builder: (context, at, _) => StreamlinePaint(
                            painter: _NeedlePainter(at, context.colors),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: const Alignment(0, .72),
                  child: SizedBox(
                    width: size * .56,
                    height: size * .2,
                    child: const FittedBox(child: _Elapsed()),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The dial's face: its scale and what it counts.
class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.estimate,
    required this.marks,
    required this.figures,
    required this.legend,
    required this.style,
    required this.scaler,
    required this.colors,
    required this.dark,
  });

  /// Where the red begins, of the whole scale.
  final double estimate;
  final int marks;
  final List<String> figures;

  /// What the figures count.
  final String legend;
  final TextStyle style;
  final TextScaler scaler;
  final StreamlineColors colors;
  final bool dark;

  static const double _start = math.pi * 5 / 6, _sweep = math.pi * 4 / 3;

  static Offset _at(double angle, double r) =>
      Offset(math.cos(angle) * r, math.sin(angle) * r);

  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero), r = size.shortestSide / 2;
    canvas
      ..save()
      ..translate(o.dx, o.dy);
    final dial = StreamlineCanvas(canvas)
      ..circle(
        Offset.zero,
        r,
        gradient: RadialGradient(
          colors: [
            Color.lerp(colors.dial, const Color(0xFFFFFFFF), dark ? .06 : .35)!,
            colors.dial,
            Color.lerp(colors.dial, colors.ink, dark ? .02 : .1)!,
          ],
          stops: const [0, .62, 1],
        ),
      );
    final ring = r * .9;
    final red = Paint()
      ..color = colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .07;
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: ring - r * .035),
      _start + _sweep * estimate,
      _sweep * (1 - estimate),
      false,
      red,
    );
    // Five strokes to a figure's.
    for (var i = 0; i <= marks * 5; i++) {
      final angle = _start + _sweep * i / (marks * 5), long = i % 5 == 0;
      dial.line(
        _at(angle, ring),
        _at(angle, ring - r * (long ? .12 : .07)),
        color: colors.ink.withValues(alpha: long ? 1 : .6),
        width: r * (long ? .02 : .011),
        cap: StrokeCap.round,
      );
    }
    for (final (i, figure) in figures.indexed) {
      final words = TextPainter(
        text: TextSpan(text: figure, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      final middle = _at(_start + _sweep * i / marks, ring - r * .24);
      words.paint(canvas, middle - words.size.center(Offset.zero));
      words.dispose();
    }
    final counts = TextPainter(
      text: TextSpan(
        text: legend,
        style: style.copyWith(
          color: colors.inkSoft,
          fontSize: style.fontSize! * .82,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    counts.paint(canvas, Offset(-counts.width / 2, -r * .36));
    counts.dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      estimate != old.estimate ||
      marks != old.marks ||
      !listEquals(figures, old.figures) ||
      legend != old.legend ||
      style != old.style ||
      colors != old.colors;
}

/// The needle over its shadow, a tail behind the hub it turns on.
class _NeedlePainter extends CustomPainter {
  const _NeedlePainter(this.at, this.colors);

  /// Where it stands, of the whole scale.
  final double at;
  final StreamlineColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final angle =
        _DialPainter._start + _DialPainter._sweep * at.clamp(0.0, 1.0);
    // The needle as it lies along the scale's start, from its tail to its tip.
    final needle = Rect.fromLTRB(-r * .2, -r * .035, r * .8, r * .035);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2 + r * .025)
      ..rotate(angle);
    paintSoftShadow(
      canvas,
      RRect.fromRectAndRadius(needle, Radius.zero),
      shape: const _Needle(),
      color: const Color(0x55000000),
      sigma: r * .015,
    );
    canvas
      ..restore()
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..save()
      ..rotate(angle)
      ..drawPath(
        const _Needle().getOuterPath(needle),
        Paint()..color = colors.accent,
      )
      ..restore();
    final hub = RRect.fromRectAndRadius(
      Rect.fromCircle(center: Offset.zero, radius: r * .1),
      Radius.circular(r * .1),
    );
    StreamlineCanvas(canvas)
      ..shadow(
        hub,
        BoxShadow(
          color: const Color(0x59000000),
          offset: Offset(0, r * .02),
          spreadRadius: r * .01,
          blurRadius: r * .027,
        ),
      )
      ..box(
        hub,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFDFEFF),
            Color(0xFFAEB9C4),
            Color(0xFF4A5560),
            Color(0xFFC9D2DA),
          ],
          stops: [0, .45, .55, 1],
        ),
      )
      ..circle(Offset.zero, r * .035, color: colors.well);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NeedlePainter old) =>
      at != old.at || colors != old.colors;
}

/// The needle's outline: widest where the hub is, a fifth of the way along.
class _Needle extends ShapeBorder {
  const _Needle();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final Rect(:left, :right, :top, :bottom, :width) = rect;
    final middle = rect.center.dy, tail = rect.height * 2 / 7;
    return Path()
      ..moveTo(right, middle)
      ..lineTo(left + width * .2, bottom)
      ..lineTo(left, middle + tail)
      ..lineTo(left, middle - tail)
      ..lineTo(left + width * .2, top)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}

/// How long this run has lasted, behind glass and lit while it runs.
class _Elapsed extends StatelessWidget {
  const _Elapsed();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, timer = c.data.timer;
    final active = timer != null && context.host.timer.task != null;
    return _Ticks(
      builder: (now) {
        final value = w.elapsed(
          active ? now.difference(timer.start) : Duration.zero,
        );
        return Semantics(
          container: true,
          identifier: 'stint-elapsed',
          label: w.elapsedLabel(value),
          excludeSemantics: true,
          child: StreamlineReadout(
            lit: active,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            // Its digits read left to right in every language.
            child: Text(value, textDirection: TextDirection.ltr, maxLines: 1),
          ),
        );
      },
    );
  }
}

/// What the timer runs on and how that stands against the estimate; stopped,
/// the task it would start.
class _TimerTask extends StatelessWidget {
  const _TimerTask();

  @override
  Widget build(BuildContext context) {
    final type = context.look.textTheme, c = context.crew.c, w = c.words;
    final colors = context.colors;
    final (:task, choices: _, :next) = context.host.timer;
    final active = c.data.timer != null && task != null;
    final shown = active ? task : next;
    final quiet = type.small.copyWith(color: colors.inkSoft);
    return Column(
      spacing: 2,
      children: [
        Text(
          shown == null ? w.noTimerTasks : w.text(shown.title),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: type.heading.copyWith(color: colors.ink),
        ),
        if (active)
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (context, now) => switch (c.estimateAt(now.data!)) {
              (:final spent, :final estimate)? => Text(
                w.spentOfEstimate(spent, estimate),
                textAlign: TextAlign.center,
                style: quiet.copyWith(
                  color: spent > estimate ? colors.error : null,
                ),
              ),
              null => const SizedBox.shrink(),
            },
          )
        else if (shown != null)
          Text(c.projectName(shown.project), style: quiet),
      ],
    );
  }
}

/// The train's two keys: go on to another stop, and stop or start.
class _TimerKeys extends StatelessWidget {
  const _TimerKeys({required this.wide});

  /// Whether they share the whole line.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final (:task, :choices, :next) = host.timer;
    final active = c.data.timer != null && task != null;

    void pick() => showStreamlineCommandPalette(
      context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          StreamlineCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            icon: _ProjectTile(task.project, size: 24),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    final other = StreamlineButton(
      onPressed: choices.isEmpty ? null : pick,
      child: Text(w.switchTask),
    );
    final main = StreamlineButton.primary(
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      child: Text(active ? w.stopTimer : w.startTimer),
    );
    return wide
        ? StintPair(spacing: 10, runSpacing: 10, first: other, second: main)
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [other, main],
          );
  }
}

/// A question is a signal: its red lamp stands at stop until Maya has answered
/// all of them, then the green one is clear.
class _Signal extends StatelessWidget {
  const _Signal({required this.title, this.count, required this.child});

  final String title;
  final Widget? count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, type = context.look.textTheme;
    final stop = context.crew.needs.isNotEmpty;
    final words = context.capitals(title);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 12,
            children: [
              // Its two lamps in their black housing.
              StreamlinePaint(
                painter: const _HousingPainter(),
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      _Lamp(
                        size: 16,
                        color: const Color(0xFFFF4A33),
                        lit: stop,
                      ),
                      _Lamp(
                        size: 16,
                        color: const Color(0xFF3FD07F),
                        lit: !stop,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  label: title,
                  excludeSemantics: true,
                  child: Text(
                    words,
                    style: streamlineScriptStyle(
                      type.overline.copyWith(color: c.ink),
                      words,
                    ),
                  ),
                ),
              ),
              ?count,
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

/// The black housing of two lamps, a bright line round it.
class _HousingPainter extends CustomPainter {
  const _HousingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final housing = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(20),
    );
    StreamlineCanvas(canvas)
      ..box(housing.deflate(.5), color: const Color(0xFF14181E))
      ..box(housing.deflate(.5), color: const Color(0xFF59636E), stroke: 1);
  }

  @override
  bool shouldRepaint(_HousingPainter old) => false;
}

/// Who is at work now, on a station's black board: the task, who has it and
/// since when.
class _Board extends StatelessWidget {
  const _Board();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final now = [
      for (final at in crew.atWork)
        if (c.data.tasks.where((t) => t.id == at.task).firstOrNull
            case final task?)
          (at, task),
    ];
    return _Section(
      title: w.atWorkNow,
      end: ExcludeSemantics(child: Text(w.number(now.length))),
      // Black by day too, its letters lit.
      child: StreamlineTheme(
        data: siteThemeOn(
          context,
          c.settings.preset,
          c.settings.accent,
          Brightness.dark,
        ),
        child: Builder(
          builder: (context) => DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF11151B),
              borderRadius: BorderRadius.circular(
                context.look.shapes.card.toDouble(),
              ),
              border: Border.all(color: const Color(0xFF59636E), width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (at, task)) in now.indexed) ...[
                    if (i > 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: ColoredBox(
                          color: Color(0xFF2C343E),
                          child: SizedBox(height: 1),
                        ),
                      ),
                    _BoardRow(at, task),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BoardRow extends StatelessWidget {
  const _BoardRow(this.at, this.task);

  final AtWork at;
  final Task task;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final type = context.look.textTheme;
    return StreamlineListTile(
      leading: _Face(at.who),
      title: Text(
        w.text(task.title),
        style: type.body.copyWith(
          color: const Color(0xFFFFE9BF),
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        [crew.shortName(at.who), c.projectName(task.project)].join(w.dot),
        style: type.small.copyWith(color: const Color(0xFFAEB8C4)),
      ),
      trailing: SaysHowFar(
        at.task,
        builder: (context) => _Ticks(
          builder: (now) => Text(
            at.of == null
                ? w.duration(math.max(1, now.difference(at.since).inMinutes))
                : w.countOf(at.done!, at.of!),
            style: type.body.copyWith(
              color: const Color(0xFFFFC163),
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
      onTap: () => context.host.open(task),
    );
  }
}
