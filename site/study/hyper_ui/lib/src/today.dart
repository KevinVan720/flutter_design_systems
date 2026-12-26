part of '../stint_hyper.dart';

extension _Today on _WorkspaceState {
  Widget today() => screen(
    title: wide ? w.greeting : w.today,
    largeTitle: w.greeting,
    subtitle: '${w.weekday(studyToday)}${w.dot}${w.shortDate(studyToday)}',
    actions: [
      KeyedSubtree(key: commandSpot, child: command),
      if (!wide)
        HyperTooltip(
          message: w.settings,
          child: HyperIconButton.plain(
            icon: const HyperIcon(HyperIcons.settingsOutline),
            semanticLabel: w.settings,
            onPressed: () => go(Place.settings),
          ),
        ),
      if (wide)
        HyperIconButton.plain(
          icon: const HyperIcon(HyperIcons.add),
          semanticLabel: w.newTask,
          onPressed: create,
        ),
    ],
    slivers: (width) => [
      SliverToBoxAdapter(child: dataBody(() => _todayBody(width))),
    ],
  );

  Widget _todayBody(double width) {
    final timer = KeyedSubtree(key: timerSpot, child: _timerCard());
    final pair = _pair();
    final plan = KeyedSubtree(key: planSpot, child: _plan());
    final week = KeyedSubtree(key: weekSpot, child: _week());
    final feed = _feed(), people = _people();
    final blocks = _blocks(), later = _later();
    Widget stack(List<Widget> cards) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: cards,
    );
    Widget columns(List<List<Widget>> all) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gap,
      children: [for (final cards in all) Expanded(child: stack(cards))],
    );
    if (width >= 940 * em) {
      return columns([
        [timer, pair, blocks],
        [plan, feed],
        [week, people, later],
      ]);
    }
    if (width >= 620 * em) {
      return columns([
        [timer, pair, week, blocks],
        [plan, people, later, feed],
      ]);
    }
    return stack([timer, pair, plan, week, people, blocks, later, feed]);
  }

  Widget _timerCard() {
    final timer = c.data.timer, task = c.currentTask('maya');
    final active = timer != null && task != null;
    final choices = c.openTasks.where((t) => t.id != timer?.taskId).toList();
    final colors = theme.colors, type = theme.textTheme;

    Widget clock(DateTime now) {
      final value = w.elapsed(
        timer == null ? Duration.zero : now.difference(timer.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            // The digits read left to right in every language.
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                value,
                key: const ValueKey('today-timer-digits'),
                maxLines: 1,
                style: type.display.copyWith(
                  color: active ? colors.ink : colors.inkFaint,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Another task, from a menu of the open ones.
    Widget pick({required bool main}) => HyperMenu(
      align: RawPopoverAlign.start,
      semanticLabel: active ? w.switchTask : w.startTimer,
      entries: [
        for (final item in choices.take(8))
          HyperMenuEntry(
            label: w.text(item.title),
            onPressed: () => c.track(item.id),
          ),
      ],
      builder: (context, anchor) => main
          ? HyperButton.primary(
              onPressed: choices.isEmpty ? null : anchor.toggle,
              child: Text(w.startTimer),
            )
          : HyperButton(
              onPressed: choices.isEmpty ? null : anchor.toggle,
              child: Text(w.switchTask),
            ),
    );

    return HyperCard(
      key: const ValueKey('today-timer-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            active ? w.since(timer.start) : w.stoppedTimer,
            textAlign: TextAlign.center,
            style: type.secondary,
          ),
          const SizedBox(height: 2),
          if (timer == null)
            clock(c.repository.now())
          else
            StreamBuilder<DateTime>(
              stream: c.ticks(const Duration(seconds: 1)),
              initialData: c.repository.now(),
              builder: (_, time) => clock(time.data!),
            ),
          const SizedBox(height: 2),
          Text(
            active ? w.text(task.title) : w.chooseTask,
            textAlign: TextAlign.center,
            style: type.title,
          ),
          Text(
            active ? c.projectName(task.project) : '',
            textAlign: TextAlign.center,
            style: type.secondary,
          ),
          const SizedBox(height: 16),
          active
              ? StintPair(
                  first: pick(main: false),
                  second: HyperButton.primary(
                    onPressed: c.stopTimer,
                    child: Text(w.stopTimer),
                  ),
                  spacing: 12,
                  runSpacing: 10,
                )
              : pick(main: true),
        ],
      ),
    );
  }

  // The week and the next task, as two cards to press.
  Widget _pair() {
    final minutes = c.totalMinutes(mondayOf(studyToday));
    final target = c.settings.weekTarget;
    final next = c.todayTasks
        .where((t) => !t.done && t.id != c.data.timer?.taskId)
        .firstOrNull;
    final type = theme.textTheme;
    final week = HyperCard(
      onTap: () => go(Place.time),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const HyperTile(
                icon: HyperIcon(HyperIcons.clockFilled),
                color: Color(0xFF7667F8),
              ),
              _Ring(minutes / target),
            ],
          ),
          const SizedBox(height: 12),
          Text(w.duration(minutes), style: type.headline),
          Text(w.ofTarget(minutes, target), style: type.secondary),
        ],
      ),
    );
    final after = HyperCard(
      onTap: next == null ? null : () => open(next),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HyperTile(
            icon: HyperIcon(HyperIcons.flag),
            color: Color(0xFFFF6700),
          ),
          const SizedBox(height: 14),
          Text(
            next == null ? w.allClear : w.text(next.title),
            style: type.bodyStrong,
          ),
          Text(
            next == null
                ? w.upNext
                : '${w.upNext}${w.dot}${w.duration(next.estimate)}',
            style: type.secondary,
          ),
        ],
      ),
    );
    // Side by side, both as high as the higher one; one over the other where
    // half the width is too little for their words.
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < 320 * em
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: _gap,
              children: [week, after],
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [
                  Expanded(child: week),
                  Expanded(child: after),
                ],
              ),
            ),
    );
  }

  Widget _rows(String title, List<Widget> rows, {String? end, Key? key}) =>
      HyperCard(
        key: key,
        style: const HyperStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CardHead(title, end: end),
            ...rows,
          ],
        ),
      );

  Widget _plan() {
    final tasks = c.todayTasks;
    return _rows(
      key: const ValueKey('today-plan-face'),
      w.todaysPlan,
      end: tasks.isEmpty
          ? null
          : w.progress(tasks.where((t) => t.done).length, tasks.length),
      [
        if (tasks.isEmpty) HyperListTile(title: Text(w.noTasksToday)),
        for (final task in tasks)
          _taskRow(task, end: w.duration(task.estimate), plain: true),
        HyperListTile(
          title: Text(w.viewTasks),
          trailing: Text(w.number(c.openTasks.length)),
          showArrow: true,
          onTap: () => go(Place.tasks),
        ),
      ],
    );
  }

  Widget _week() {
    final monday = mondayOf(studyToday);
    return HyperCard(
      key: const ValueKey('today-chart'),
      style: const HyperStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHead(w.hoursThisWeek, end: w.duration(c.totalMinutes(monday))),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: _weekBars(monday),
          ),
        ],
      ),
    );
  }

  /// The days of the week from [monday], today's in the accent.
  Widget _weekBars(DateTime monday) => _Bars([
    for (final (i, minutes) in c.dailyMinutes(monday).indexed)
      (
        value: minutes.toDouble(),
        now: addDays(monday, i) == studyToday,
        name: w.weekdayShort(addDays(monday, i)),
        letter: w.weekdayNarrow(addDays(monday, i)),
        spoken: '${w.weekday(addDays(monday, i))}, ${w.duration(minutes)}',
      ),
  ]);

  Widget _people() => _rows(key: const ValueKey('today-team'), w.teamActivity, [
    for (final p in team)
      HyperListTile(
        leading: face(p.id),
        title: Text(w.text(p.name)),
        subtitle: Text(switch (c.currentTask(p.id)) {
          final task? => w.text(task.title),
          null => w.notTracking,
        }),
      ),
  ]);

  Widget _blocks() {
    final entries = c.todayBlocks;
    return _rows(key: const ValueKey('today-blocks'), w.timeBlocks, [
      if (entries.isEmpty) HyperListTile(title: Text(w.noBlocks)),
      for (final entry in entries)
        HyperListTile(
          title: Text(w.text(entry.note)),
          subtitle: Text(c.projectName(entry.project)),
          trailing: Text(w.timeRange(entry)),
        ),
    ]);
  }

  Widget _later() {
    final upcoming = c.laterThisWeek;
    return _rows(key: const ValueKey('today-later'), w.laterThisWeek, [
      if (upcoming.isEmpty) HyperListTile(title: Text(w.allClear)),
      for (final t in upcoming)
        HyperListTile(
          title: Text(w.text(t.title)),
          subtitle: Text(c.projectName(t.project)),
          trailing: Text(w.weekdayShort(t.due)),
          showArrow: true,
          onTap: () => open(t),
        ),
    ]);
  }

  Widget _feed() => StreamBuilder<DateTime>(
    stream: c.ticks(const Duration(minutes: 1)),
    initialData: c.repository.now(),
    builder: (_, time) =>
        _rows(key: const ValueKey('today-feed'), w.recentActivity, [
          if (c.data.activity.isEmpty) HyperListTile(title: Text(w.noActivity)),
          for (final event in c.data.activity.take(5))
            HyperListTile(
              leading: face(event.person),
              title: Text(w.eventAction(event, c.personName(event.person))),
              subtitle: Text(w.text(event.subject)),
              trailing: Text(w.timeAgo(event.at, time.data!)),
            ),
        ]),
  );
}

// How far the week has come, as a ring.
class _Ring extends StatelessWidget {
  const _Ring(this.value);
  final double value;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0, 1)),
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
        builder: (_, value, _) => CustomPaint(
          size: const Size.square(30),
          painter: _RingPainter(
            value,
            theme.colors.fill,
            theme.feel.accent ?? theme.colors.accent,
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.value, this.track, this.color);
  final double value;
  final Color track, color;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(2);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(ring, pen..color = track);
    if (value > 0) {
      canvas.drawArc(
        ring,
        -math.pi / 2,
        value * 2 * math.pi,
        false,
        pen..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      value != old.value || track != old.track || color != old.color;
}

/// One of a row of bars: how long it is, whether it is the one of now, its
/// name, a letter for it where the names would touch, and what is spoken.
typedef _Bar = ({
  double value,
  bool now,
  String name,
  String letter,
  String spoken,
});

// Bars over their names: grey, and the one of now in the accent.
class _Bars extends StatelessWidget {
  const _Bars(this.bars, {this.height = 168, this.grows = false});
  final List<_Bar> bars;
  final double height;

  /// Whether they grow from the ground as they come.
  final bool grows;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final c = theme.colors;
    final most = bars.fold<double>(1, (most, bar) => math.max(most, bar.value));
    final style = theme.textTheme.caption;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          final letters = bars.any(
            (bar) =>
                textWidth(context, bar.name, style) >
                box.maxWidth / bars.length - 6,
          );
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final bar in bars)
                Expanded(
                  child: Semantics(
                    label: bar.spoken,
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, box) => Align(
                              alignment: Alignment.bottomCenter,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(
                                  begin: grows ? 0 : null,
                                  end: bar.value / most,
                                ),
                                duration: rawReduceMotionOf(context)
                                    ? Duration.zero
                                    : const Duration(milliseconds: 500),
                                curve: Curves.easeOutCubic,
                                builder: (_, share, face) => SizedBox(
                                  width: 18,
                                  // A day without work is a dash.
                                  height: 6 + (box.maxHeight - 6) * share,
                                  child: face,
                                ),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: bar.now
                                        ? theme.feel.accent ?? c.accent
                                        : c.bars,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          letters ? bar.letter : bar.name,
                          maxLines: 1,
                          softWrap: false,
                          style: style.copyWith(
                            color: bar.now
                                ? theme.feel.accent ?? c.accent
                                : c.inkFaint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
