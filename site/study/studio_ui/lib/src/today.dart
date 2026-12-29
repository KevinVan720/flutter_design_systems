part of '../stint_studio.dart';

extension _Today on _WorkspaceState {
  /// The session at a glance: what waits for Maya, her tracks for today, and
  /// everybody who is at work. A phone, which has no transport over its pages,
  /// has it here.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      title: w.greeting,
      facts: [
        if (!phone) w.today,
        w.weekday(studyToday),
        w.shortDate(studyToday),
      ].join(w.dot),
      acts: [
        if (searchAct case final search?)
          KeyedSubtree(key: commandSpot, child: search),
        // A phone's bar has no place for New and for Settings.
        if (phone) ...[
          Builder(
            builder: (anchor) => kit.signButton(
              context,
              StudioSign.add,
              w.startNew,
              () => startNew(anchor),
            ),
          ),
          kit.signButton(
            context,
            StudioSign.settings,
            w.settings,
            () => go(Place.settings),
          ),
        ],
      ],
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final facing =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 820;
            // A phone's tour points at the first question: all of them together
            // are higher than the screen.
            final needs = _OnMetal(
              child: phone
                  ? NeedsYou(spot: needsSpot)
                  : KeyedSubtree(key: needsSpot, child: const NeedsYou()),
            );
            final plan = KeyedSubtree(key: planSpot, child: const _Tracks());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: StudioSpacing.regular,
              children: children,
            );
            return facing
                ? kit.beside(
                    needs,
                    column([plan, const _AtWork()]),
                    shares: (5, 7),
                  )
                : column([
                    if (phone)
                      KeyedSubtree(
                        key: timerSpot,
                        child: const _Transport(tall: true),
                      ),
                    needs,
                    plan,
                    const _AtWork(),
                  ]);
          },
        ),
      ),
    );
  }
}

/// Today's tasks as tracks, in Maya's order: each as long as it was reckoned at,
/// with what is recorded on it. A press checks a task off; its grip moves it, or
/// a long press anywhere on it, or Alt and an arrow.
class _Tracks extends StatelessWidget {
  const _Tracks();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = context.crew.c, w = c.words;
    final tasks = c.todayTasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudioSectionHeader(
          Text(w.todaysPlan),
          trailing: tasks.isEmpty
              ? null
              : Text(
                  w.progress(tasks.where((t) => t.done).length, tasks.length),
                  style: kit.text(context).small,
                ),
        ),
        if (tasks.isEmpty)
          _Glass(
            vertical: 16,
            child: Text(w.noTasksToday, style: kit.text(context).body),
          )
        else
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (context, now) {
              final recorded = {
                for (final task in tasks)
                  task.id: c.trackedOn(task.id, now.data!),
              };
              final most = tasks.fold(
                30,
                (most, task) =>
                    math.max(most, math.max(task.estimate, recorded[task.id]!)),
              );
              // Tab walks the whole list before what is under it.
              return FocusTraversalGroup(
                child: _Glass(
                  child: RawReorderableList<Task>(
                    items: tasks,
                    shrinkWrap: true,
                    labelOf: (task) => w.text(task.title),
                    onReorder: c.movePlan,
                    proxyDecorator: (track, _, lift) =>
                        _LiftedTrack(lift: lift, child: track),
                    itemBuilder: (_, task, place) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (place.index > 0) const _Rule(),
                        _TaskTrack(
                          task,
                          recorded: recorded[task.id]!,
                          most: most,
                          grip: _Grip(place),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _TaskTrack extends StatelessWidget {
  const _TaskTrack(
    this.task, {
    required this.recorded,
    required this.most,
    required this.grip,
  });

  final Task task;
  final int recorded, most;

  /// What it is carried by, at its end.
  final Widget grip;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme, c = context.crew.c, w = c.words;
    final text = context.kit.text(context);
    final running = c.data.timer?.taskId == task.id;
    final title = w.text(task.title), project = c.projectName(task.project);
    final clip = _Clip(
      task: task,
      recorded: recorded,
      most: most,
      running: running,
      height: context.isPhone ? 18 : 28,
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 1,
      children: [
        Text(
          title,
          style: text.row.copyWith(
            color: task.done
                ? t.colors.onDisplayMuted
                : running
                ? t.colors.litLegend
                : t.colors.onDisplay,
            decoration: task.done ? TextDecoration.lineThrough : null,
          ),
        ),
        Text(
          [project, if (running) w.runningTimer].join(w.dot),
          style: text.quiet,
        ),
      ],
    );
    return StintRow(
      reach: const EdgeInsets.symmetric(horizontal: _Track.reach),
      control: grip,
      row: RawButton(
        key: ValueKey('plan-${task.id}'),
        onPressed: () => c.changeTasks([task.id], done: !task.done),
        role: RawButtonRole.checkbox,
        checked: task.done,
        excludeSemantics: true,
        semanticLabel: [
          title,
          project,
          if (running) w.runningTimer,
          w.duration(task.estimate),
        ].join(w.listSeparator),
        builder: (context, states, _) => AnimatedStudioSurface(
          states: states,
          decoration: _slot(t, states),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _Track.reach,
              vertical: 10,
            ),
            child: Row(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final wide =
                          box.maxWidth /
                              MediaQuery.textScalerOf(context).scale(1) >=
                          420;
                      return Row(
                        spacing: StudioSpacing.medium,
                        children: [
                          SizedBox(
                            width: _markWidth,
                            child: Center(
                              child: _CheckKey(done: task.done, states: states),
                            ),
                          ),
                          Expanded(
                            flex: 6,
                            child: wide
                                ? words
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: 6,
                                    children: [words, clip],
                                  ),
                          ),
                          if (wide) Expanded(flex: 5, child: clip),
                          SizedBox(
                            width: widestOf(
                              context,
                              [
                                for (final task in c.todayTasks)
                                  w.duration(task.estimate),
                              ],
                              text.small,
                              least: 34,
                            ),
                            child: Text(
                              w.duration(task.estimate),
                              textAlign: TextAlign.end,
                              style: text.small,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const StintRowSpace(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What a track is carried by: a knurled grip, its edge lit with the keyboard's
/// focus.
class _Grip extends StatelessWidget {
  const _Grip(this.place);

  final RawReorderItemDetails place;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    return place.buildHandle(
      (context, states, lines) => SizedBox(
        width: 36,
        height: 44,
        child: AnimatedStudioSurface(
          states: states,
          decoration: _slot(t, states, radius: t.radiusSmall),
          child: lines!,
        ),
      ),
      child: Icon(
        LucideIcons.gripHorizontal,
        size: 18,
        color: t.colors.onDisplayMuted,
      ),
    );
  }
}

/// A track in the hand: a pane of its own, over the others.
class _LiftedTrack extends StatelessWidget {
  const _LiftedTrack({required this.lift, required this.child});

  final Animation<double> lift;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -_Track.reach,
          right: -_Track.reach,
          top: 0,
          bottom: 0,
          child: FadeTransition(
            opacity: lift,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(t.radiusKey),
                boxShadow: [
                  BoxShadow(
                    color: t.colors.shadow.withValues(alpha: .35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: StudioSurface(
                decoration: t.colors.displayDecoration.copyWith(
                  radius: t.radiusKey,
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// The key that checks a task off, lit when it is done.
class _CheckKey extends StatelessWidget {
  const _CheckKey({required this.done, required this.states});

  final bool done;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    return SizedBox.square(
      dimension: 24,
      child: AnimatedStudioSurface(
        decoration: _keyFace(
          t,
          states,
          lit: done,
        ).copyWith(radius: t.radiusSmall),
        child: done
            ? Icon(LucideIcons.check, size: 16, color: t.colors.litLegend)
            : null,
      ),
    );
  }
}

/// Everybody at work, people and agents on one desk, each with four bars that
/// move; a press opens what they are at.
class _AtWork extends StatelessWidget {
  const _AtWork();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    final text = kit.text(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudioSectionHeader(Text(w.atWorkNow)),
        _Glass(
          child: LayoutBuilder(
            builder: (context, box) {
              final wide =
                  box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
                  460;
              // The longest there is of them, in the reader's own language.
              final lengths = widestOf(
                context,
                [w.duration(628)],
                DefaultTextStyle.of(context).style.merge(text.small),
                least: 52,
              );
              return kit.rows<AtWork>(
                crew.atWork,
                keyOf: (now) => now.who,
                builder: (context, now) {
                  final task = c.data.tasks
                      .where((t) => t.id == now.task)
                      .firstOrNull;
                  // Deleted, it has no row to leave with.
                  if (task == null) return const SizedBox.shrink();
                  return SaysHowFar(
                    task.id,
                    builder: (context) {
                      // Counted work has its share in a long bar: an agent's items,
                      // and Maya's timer over its estimate.
                      final share = switch (now) {
                        AtWork(:final done?, :final of?) => (done, of),
                        AtWork(who: 'maya') => switch (c.estimateAt(crew.now)) {
                          final spent? => (spent.spent, spent.estimate),
                          null => null,
                        },
                        _ => null,
                      };
                      final bar = share == null
                          ? null
                          : _Share(
                              share.$1,
                              share.$2,
                              thickness: wide ? 10 : 8,
                            );
                      final active = _Bars(who: now.who, size: 18);
                      final since = ValueListenableBuilder(
                        valueListenable: crew.seconds,
                        builder: (context, _, _) => Text(
                          w.duration(
                            math.max(
                              1,
                              crew.now.difference(now.since).inMinutes,
                            ),
                          ),
                          textAlign: TextAlign.end,
                          style: text.small,
                        ),
                      );
                      return _Track(
                        leading: kit.face(context, now.who, size: _markWidth),
                        words: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 1,
                          children: [
                            Text(w.text(task.title), style: text.row),
                            Text(
                              [
                                crew.shortName(now.who),
                                c.projectName(task.project),
                                if (now.of case final of?)
                                  w.countOf(now.done!, of),
                              ].join(w.dot),
                              style: text.quiet,
                            ),
                            if (!wide && bar != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: bar,
                              ),
                          ],
                        ),
                        trailing: Row(
                          spacing: StudioSpacing.medium,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (wide && bar != null)
                              SizedBox(width: 132, child: bar),
                            active,
                            SizedBox(width: lengths, child: since),
                          ],
                        ),
                        onPressed: () => context.host.open(task),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
