part of '../stint_backlit.dart';

extension _Today on _WorkspaceState {
  Widget today() => screen(
    w.greeting,
    over: '${w.weekday(studyToday)}${w.dot}${w.shortDate(studyToday)}',
    actions: [
      // A phone's bar has no place for Settings.
      if (phone)
        BacklitTooltip(
          message: w.settings,
          child: BacklitIconButton.plain(
            icon: const BacklitIcon(BacklitIcons.settings),
            semanticLabel: w.settings,
            onPressed: () => go(Place.settings),
          ),
        ),
      KeyedSubtree(key: commandSpot, child: command),
      if (phone)
        BacklitIconButton(
          icon: const BacklitIcon(BacklitIcons.add),
          semanticLabel: w.newTask,
          onPressed: create,
        )
      else
        BacklitButton(
          icon: const BacklitIcon(BacklitIcons.add),
          onPressed: create,
          child: Text(w.newTask),
        ),
    ],
    (width) => dataBody(() => _todayBody(width)),
  );

  Widget _todayBody(double width) {
    final timer = KeyedSubtree(key: timerSpot, child: _timerCard(width));
    final plan = KeyedSubtree(key: planSpot, child: _plan());
    final people = _people();
    Widget week({bool fills = false}) => KeyedSubtree(
      key: weekSpot,
      child: _week(fills: fills),
    );
    final blocks = _blocks(), later = _later(), feed = _feed();
    Widget stack(List<Widget> sections) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: sections,
    );
    if (width < 700 * em) {
      return stack([timer, week(), plan, people, blocks, later, feed]);
    }
    // The sections under the card and the bars begin on one line.
    final gutter = width >= 940 ? _gutter : 44.0;
    Widget pair(Widget first, Widget second) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: gutter,
      children: [
        Expanded(flex: 124, child: first),
        Expanded(flex: 100, child: second),
      ],
    );
    return stack([
      _Beside(
        first: timer,
        second: week(fills: true),
        share: 1.24 / 2.24,
        gap: gutter,
      ),
      pair(plan, people),
      pair(blocks, later),
      feed,
    ]);
  }

  Widget _timerCard(double width) {
    final timer = c.data.timer, task = c.currentTask('maya');
    final active = timer != null && task != null;
    final choices = c.openTasks.where((t) => t.id != timer?.taskId).toList();
    final colors = theme.colors, type = theme.textTheme;
    final wide = width >= 700 * em;
    final clockStyle = type.display.copyWith(
      fontSize: wide ? 72 : 64,
      height: 1,
      color: active ? colors.ink : colors.inkMuted,
    );

    Widget clock(DateTime now) {
      final value = w.elapsed(
        timer == null ? Duration.zero : now.difference(timer.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            // The digits read left to right in every language.
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Transform.translate(
                // The first digit's own room, so that it stands in line with
                // the words above it.
                offset: Offset(
                  Directionality.of(context) == TextDirection.ltr
                      ? -clockStyle.fontSize! * 0.055
                      : clockStyle.fontSize! * 0.055,
                  0,
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      for (final (i, digits) in value.split(':').indexed) ...[
                        if (i > 0)
                          TextSpan(
                            text: ':',
                            style: TextStyle(color: colors.inkFaint),
                          ),
                        TextSpan(text: digits),
                      ],
                    ],
                  ),
                  key: const ValueKey('today-timer-digits'),
                  maxLines: 1,
                  style: clockStyle,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Another task, from a menu of the open ones.
    Widget pick({required bool main}) => BacklitMenu(
      semanticLabel: active ? w.switchTask : w.startTimer,
      entries: [
        for (final item in choices.take(8))
          BacklitMenuEntry(
            label: w.text(item.title),
            onPressed: () => c.track(item.id),
          ),
      ],
      builder: (context, anchor) => main
          ? BacklitButton.primary(
              key: const ValueKey('today-action-first'),
              icon: const BacklitIcon(BacklitIcons.play),
              onPressed: choices.isEmpty ? null : anchor.toggle,
              child: Text(w.startTimer),
            )
          : BacklitButton(
              key: const ValueKey('today-action-last'),
              icon: const BacklitIcon(BacklitIcons.swap),
              onPressed: choices.isEmpty ? null : anchor.toggle,
              child: Text(w.switchTask),
            ),
    );

    final buttons = active
        ? [
            BacklitButton.primary(
              key: const ValueKey('today-action-first'),
              icon: const BacklitIcon(BacklitIcons.stop),
              onPressed: c.stopTimer,
              child: Text(w.stopTimer),
            ),
            pick(main: false),
          ]
        : [pick(main: true)];

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 9,
          children: [
            // A small opening, full of light while the timer runs.
            BacklitSurface(
              face: BacklitFace.opening(
                fill: colors.open,
                radius: 6,
                touch: 0,
                level: active ? 1 : 0,
              ),
              child: const SizedBox.square(dimension: 12),
            ),
            Flexible(
              child: Text(
                active ? w.runningTimer : w.stoppedTimer,
                key: const ValueKey('today-timer-label'),
                style: type.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          active ? w.text(task.title) : w.chooseTask,
          key: const ValueKey('today-timer-title'),
          style: type.title,
        ),
        // The card keeps its lines when the timer stops, so that the page
        // below stays where it is.
        Text(
          active
              ? '${c.projectName(task.project)}${w.dot}${w.since(timer.start)}'
              : '',
          style: type.secondary,
        ),
      ],
    );

    return BacklitCard(
      key: const ValueKey('today-timer-card'),
      running: active,
      style: phone
          ? const BacklitStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.all(20)),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          words,
          const SizedBox(height: 22),
          if (timer == null)
            clock(c.repository.now())
          else
            StreamBuilder<DateTime>(
              stream: c.ticks(const Duration(seconds: 1)),
              initialData: c.repository.now(),
              builder: (_, time) => clock(time.data!),
            ),
          const SizedBox(height: 10),
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (_, time) => Text(switch (active
                ? c.estimateAt(time.data!)
                : null) {
              final spent? => w.spentOfEstimate(spent.spent, spent.estimate),
              null => '',
            }, style: type.secondary.copyWith(color: colors.ink)),
          ),
          const SizedBox(height: 26),
          if (wide)
            Wrap(spacing: 12, runSpacing: 12, children: buttons)
          else
            buttons.length == 1
                ? buttons.single
                : StintPair(
                    first: buttons.first,
                    second: buttons.last,
                    spacing: 12,
                    runSpacing: 12,
                  ),
        ],
      ),
    );
  }

  Widget _plan() {
    final tasks = c.todayTasks;
    return _Section(
      key: const ValueKey('today-plan-face'),
      title: w.todaysPlan,
      aside: tasks.isEmpty
          ? null
          : w.progress(tasks.where((t) => t.done).length, tasks.length),
      rows: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tasks.isEmpty) BacklitListTile(title: Text(w.noTasksToday)),
          for (final task in tasks) _planRow(task),
          BacklitListTile(
            // As large as the boxes over it, at any text size.
            leading: const _Lead(
              child: BacklitIcon(BacklitIcons.forward, applyTextScaling: false),
            ),
            title: Text(w.viewTasks),
            trailing: Text(w.number(c.openTasks.length)),
            onTap: () => go(Place.tasks),
          ),
        ],
      ),
    );
  }

  Widget _planRow(Task task) => MergeSemantics(
    key: ValueKey('plan-${task.id}'),
    child: Semantics(
      checked: task.done,
      child: BacklitListTile(
        leading: _Lead(
          key: ValueKey('today-plan-lead-${task.id}'),
          child: _RowBox(on: task.done),
        ),
        title: Text(
          w.text(task.title),
          style: task.done
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colors.inkFaint,
                )
              : null,
        ),
        subtitle: Text.rich(
          TextSpan(
            text: c.projectName(task.project),
            children: [
              if (c.data.timer?.taskId == task.id)
                TextSpan(
                  text: '${w.dot}${w.runningTimer}',
                  style: TextStyle(color: theme.colors.ink),
                ),
            ],
          ),
        ),
        trailing: Text(w.duration(task.estimate)),
        onTap: () => c.changeTasks([task.id], done: !task.done),
      ),
    ),
  );

  Widget _week({bool fills = false}) {
    final monday = mondayOf(studyToday);
    return _Section(
      key: const ValueKey('today-chart'),
      title: w.hoursThisWeek,
      aside: w.duration(c.totalMinutes(monday)),
      fills: fills,
      child: _WeekChart(
        words: w,
        daily: c.dailyMinutes(monday),
        week: monday,
        height: fills ? null : 180,
      ),
    );
  }

  Widget _people() => _Section(
    key: const ValueKey('today-team'),
    title: w.teamActivity,
    rows: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in team)
          BacklitListTile(
            leading: BacklitAvatar(
              key: ValueKey('today-team-lead-${p.id}'),
              initials: _initials(w.text(p.name)),
              // Only the timer that runs here is lit: everybody has a task.
              active: p.id == 'maya' && c.data.timer != null,
            ),
            title: Text(w.text(p.name)),
            subtitle: Text(switch (c.currentTask(p.id)) {
              final task? => w.text(task.title),
              null => w.notTracking,
            }),
          ),
      ],
    ),
  );

  Widget _blocks() {
    final entries = c.todayBlocks;
    return _Section(
      key: const ValueKey('today-blocks'),
      title: w.timeBlocks,
      rows: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (entries.isEmpty) BacklitListTile(title: Text(w.noBlocks)),
          for (final entry in entries)
            BacklitListTile(
              title: Text(w.text(entry.note)),
              subtitle: Text(c.projectName(entry.project)),
              trailing: Text(w.timeRange(entry)),
            ),
        ],
      ),
    );
  }

  Widget _later() {
    final upcoming = c.laterThisWeek;
    return _Section(
      key: const ValueKey('today-later'),
      title: w.laterThisWeek,
      rows: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (upcoming.isEmpty) BacklitListTile(title: Text(w.allClear)),
          for (final t in upcoming)
            BacklitListTile(
              title: Text(w.text(t.title)),
              subtitle: Text(c.projectName(t.project)),
              trailing: Text(w.weekday(t.due)),
              onTap: () => open(t),
            ),
        ],
      ),
    );
  }

  Widget _feed() => StreamBuilder<DateTime>(
    stream: c.ticks(const Duration(minutes: 1)),
    initialData: c.repository.now(),
    builder: (_, time) => _Section(
      key: const ValueKey('today-feed'),
      title: w.recentActivity,
      rows: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (c.data.activity.isEmpty)
            BacklitListTile(title: Text(w.noActivity)),
          for (final event in c.data.activity.take(5))
            BacklitListTile(
              title: Text(w.eventAction(event, c.personName(event.person))),
              subtitle: Text(w.text(event.subject)),
              trailing: Text(w.timeAgo(event.at, time.data!)),
            ),
        ],
      ),
    ),
  );
}

// Two sections side by side, the second as tall as the first.
class _Beside extends MultiChildRenderObjectWidget {
  _Beside({
    required Widget first,
    required Widget second,
    required this.share,
    required this.gap,
  }) : super(children: [first, second]);

  /// How much of the width is the first one's.
  final double share;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBeside(share, gap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderBeside box) =>
      box.arrange(share, gap, Directionality.of(context));
}

class _BesideData extends ContainerBoxParentData<RenderBox> {}

class _RenderBeside extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BesideData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BesideData> {
  _RenderBeside(this._share, this._gap, this._direction);
  double _share, _gap;
  TextDirection _direction;

  void arrange(double share, double gap, TextDirection direction) {
    if (share == _share && gap == _gap && direction == _direction) return;
    _share = share;
    _gap = gap;
    _direction = direction;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BesideData) child.parentData = _BesideData();
  }

  @override
  void performLayout() {
    final first = firstChild!, second = lastChild!;
    final width = constraints.maxWidth;
    final wide = (width - _gap) * _share;
    first.layout(BoxConstraints.tightFor(width: wide), parentUsesSize: true);
    final height = first.size.height;
    second.layout(
      BoxConstraints.tightFor(width: width - _gap - wide, height: height),
    );
    final ltr = _direction == TextDirection.ltr;
    (first.parentData! as _BesideData).offset = Offset(
      ltr ? 0 : width - wide,
      0,
    );
    (second.parentData! as _BesideData).offset = Offset(
      ltr ? wide + _gap : 0,
      0,
    );
    size = constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

// What leads a row, in one width so that the titles share an edge.
class _Lead extends StatelessWidget {
  const _Lead({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 24,
    child: Center(widthFactor: 1, heightFactor: 1, child: child),
  );
}

// A row's box: it shows what the row's own press sets.
class _RowBox extends StatelessWidget {
  const _RowBox({required this.on});
  final bool on;
  @override
  Widget build(BuildContext context) => _Shown(
    child: BacklitCheckbox(value: on, onChanged: (_) {}),
  );
}

// A control that only shows a state its row sets: no press, no focus, no room
// of its own round it.
class _Shown extends StatelessWidget {
  const _Shown({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ExcludeFocus(
      child: IgnorePointer(
        child: RawTapTargetScope(
          targets: const RawTapTargets(touch: Size.zero, pointer: Size.zero),
          child: child,
        ),
      ),
    ),
  );
}

// A week as seven openings in the wall, full of light up to what was worked.
class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.words,
    required this.daily,
    required this.week,
    this.height,
  });
  final StintWords words;

  /// Its Monday.
  final DateTime week;

  /// How tall the openings are; none is as tall as what stands beside it.
  final double? height;

  final List<int> daily;

  @override
  Widget build(BuildContext context) {
    final most = daily.fold(1, math.max) * 1.1;
    return _Levels(
      nameKey: 'today-day-label',
      height: height,
      levels: [
        for (final (i, minutes) in daily.indexed)
          (
            share: minutes / most,
            now: addDays(week, i) == studyToday,
            name: words.weekdayShort(addDays(week, i)),
            short: words.weekdayNarrow(addDays(week, i)),
            spoken:
                '${words.weekday(addDays(week, i))}, ${words.duration(minutes)}',
          ),
      ],
    );
  }
}

/// Openings side by side, each full of light up to its share, over its name.
class _Levels extends StatelessWidget {
  const _Levels({required this.levels, this.nameKey, this.height});

  /// Each has a [name], or a short one where those have no room side by side.
  final List<
    ({double share, bool now, String name, String short, String spoken})
  >
  levels;

  /// What the keys of the names begin with, before their number.
  final String? nameKey;

  /// How tall the openings are; null: as tall as there is room.
  final double? height;

  static const double _width = 28;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    final c = theme.colors;
    final slots = Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final level in levels)
          Expanded(
            child: Center(
              child: BacklitSurface(
                // What lies behind is dimmer than what goes on now.
                effects: level.now
                    ? null
                    : BacklitEffects(light: theme.effects.light! * 0.3),
                face: BacklitFace.opening(
                  fill: c.open,
                  radius: 11,
                  touch: 0,
                  isUpward: true,
                  level: level.share,
                ),
                child: const SizedBox(width: _width, height: double.infinity),
              ),
            ),
          ),
      ],
    );
    final type = theme.textTheme.secondary;
    final names = LayoutBuilder(
      builder: (context, box) {
        final widest = [
          for (final level in levels)
            TextPainter.computeWidth(
              text: TextSpan(text: level.name, style: type),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
            ),
        ].fold<double>(0, math.max);
        final isNarrow = widest + 6 > box.maxWidth / levels.length;
        return Row(
          children: [
            for (final (i, level) in levels.indexed)
              Expanded(
                child: Semantics(
                  label: level.spoken,
                  excludeSemantics: true,
                  child: Text(
                    isNarrow ? level.short : level.name,
                    key: nameKey == null ? null : ValueKey('$nameKey-$i'),
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: type.copyWith(color: level.now ? c.ink : null),
                  ),
                ),
              ),
          ],
        );
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (height case final tall?)
          SizedBox(height: tall, child: slots)
        else
          Expanded(child: slots),
        const SizedBox(height: 10),
        names,
      ],
    );
  }
}
