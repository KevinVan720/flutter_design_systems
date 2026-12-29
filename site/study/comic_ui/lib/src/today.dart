part of '../stint_comic.dart';

extension _Today on _WorkspaceState {
  /// The day as one page of the issue: the timer is its splash, then a panel for
  /// each question that waits, and beside them the plan and who is at what.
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
        ],
      ],
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 840;
            // A phone's tour points at the first question: all of them together
            // are higher than the screen.
            final needs = _Loose(
              panels: true,
              child: phone
                  ? NeedsYou(spot: needsSpot)
                  : KeyedSubtree(key: needsSpot, child: const NeedsYou()),
            );
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            const working = _Loose(child: AtWorkNow());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: phone ? ComicSpace.gap : ComicSpace.wide,
              children: children,
            );
            return column([
              KeyedSubtree(key: timerSpot, child: const _Splash()),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ComicSpace.wide,
                  children: [
                    Expanded(flex: 7, child: PagePart(child: needs)),
                    Expanded(
                      flex: 5,
                      child: PagePart(child: column([plan, working])),
                    ),
                  ],
                )
              else ...[
                needs,
                plan,
                working,
              ],
            ]);
          },
        ),
      ),
    );
  }
}

/// The page's splash: the narrator says when, Maya says what she is at, and the
/// clock is lettered as large as a cover's title. Stopped, it stays, with the
/// task it would start.
class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final t = context.comicTheme, col = t.colors;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showComicCommand(
      context,
      label: w.switchTask,
      hintText: w.search,
      commands: [
        for (final task in choices)
          RawCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    Widget reading(DateTime now, double size) {
      final value = w.elapsed(
        running == null ? Duration.zero : now.difference(running.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Each sign on a cell of its own, so that the clock stands still
              // as its figures change.
              for (final sign in value.characters)
                SizedBox(
                  width: size * (sign == ':' ? .3 : .56),
                  child: Center(
                    child: ComicLettering(
                      sign,
                      size: size,
                      lineHeight: 1,
                      tracking: 0,
                      fill: active ? col.caption : col.card,
                      style: ComicLetteringStyle.logo,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    Widget clock(double size) => running == null
        ? reading(c.repository.now(), size)
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => reading(now.data!, size),
          );

    // Two boxes of the narrator's: when it is, and a word to the reader.
    final when = Wrap(
      children: [
        ComicCaption(
          Text([w.weekday(studyToday), w.shortDate(studyToday)].join(w.dot)),
        ),
        ComicCaption(Text(w.greeting), tone: ComicSpeaker.plain),
      ],
    );
    final about = shown == null ? w.noTimerTasks : w.text(shown.title);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ComicSpace.tight,
      children: [
        Text(
          about,
          style: _lettered(
            context,
            about,
            context.isPhone ? 20 : 24,
          ).copyWith(color: col.onPaper, height: 1.1),
        ),
        StreamBuilder<DateTime>(
          stream: c.ticks(const Duration(minutes: 1)),
          initialData: c.repository.now(),
          builder: (context, time) => Text(
            [
              if (active) ...[
                c.projectName(task.project),
                if (c.estimateAt(time.data!) case final spent?)
                  w.spentOfEstimate(spent.spent, spent.estimate)
                else
                  w.since(running.start),
              ] else
                w.stoppedTimer,
            ].join(w.dot),
            style: t.type.small.copyWith(color: col.onPaperSecondary),
          ),
        ),
      ],
    );
    // What she isn't at yet she only thinks of.
    Widget said(ComicTail tail) => active
        ? ComicBalloon(null, tail: tail, child: words)
        : _Cloud(child: words);
    final face = _Face('maya', size: context.isPhone ? 48 : 64);
    // Large words need the whole width: they stand under her then.
    final says = context.isPhone && largeText(context)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [face, said(ComicTail.top)],
          )
        : Row(
            spacing: ComicSpace.close,
            children: [
              face,
              Expanded(child: said(ComicTail.side)),
            ],
          );
    Widget start({required bool wide}) => ComicButton.filled(
      icon: active ? const _StopSign() : const Icon(LucideIcons.play),
      expand: wide,
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      child: Text(active ? w.stopTimer : w.startTimer),
    );
    Widget turn({required bool wide}) => ComicButton(
      expand: wide,
      onPressed: choices.isEmpty ? null : pick,
      child: Text(w.switchTask),
    );

    return ComicPanel(
      bleed: true,
      child: _Print(
        ruled: false,
        color: active ? col.shade : col.track,
        child: LayoutBuilder(
          builder: (context, box) {
            final width =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
            if (width >= 640) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(alignment: AlignmentDirectional.topStart, child: when),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    child: Row(
                      spacing: ComicSpace.tier,
                      children: [
                        Expanded(flex: 6, child: says),
                        Expanded(
                          flex: 5,
                          child: Column(
                            spacing: ComicSpace.gap,
                            children: [
                              clock(104),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: ComicSpace.near,
                                runSpacing: ComicSpace.near,
                                children: [
                                  start(wide: false),
                                  turn(wide: false),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(alignment: AlignmentDirectional.topStart, child: when),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ComicSpace.gap,
                    children: [
                      Center(child: clock(84)),
                      says,
                      StintPair(
                        first: start(wide: true),
                        second: turn(wide: true),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Stop, as solid as the sign on a recorder.
class _StopSign extends StatelessWidget {
  const _StopSign();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 12,
    child: ColoredBox(color: context.comicTheme.colors.onPrimary),
  );
}

/// The day's plan in Maya's order: a press checks a task off, its grip moves it,
/// or a long press anywhere on it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return _Loose(
      child: _Section(
        w.todaysPlan,
        end: tasks.isEmpty
            ? null
            : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
        child: tasks.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: ComicSpace.close),
                child: Text(
                  w.noTasksToday,
                  style: context.comicTheme.type.body,
                ),
              )
            : // Tab walks the whole list before what is under it.
              FocusTraversalGroup(
                child: StintGripList(
                  builder: (row) => ComicReorderableListView<Task>(
                    shrinkWrap: true,
                    items: tasks,
                    labelOf: (task) => w.text(task.title),
                    onReorder: c.movePlan,
                    itemBuilder: (_, task) =>
                        row((beside) => _PlanRow(task, beside: beside)),
                  ),
                ),
              ),
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.task, {required this.beside});

  final Task task;

  /// The width the list keeps beside the row for its grip.
  final double beside;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    // The list's own room: its grip before the row, 12 after it, and 8 above
    // and under. The row's fill runs over all of it.
    final reach = EdgeInsetsDirectional.fromSTEB(beside - 12, 8, 12, 8);
    return StintRow(
      reach: reach,
      row: ComicPressable(
        key: ValueKey('plan-${task.id}'),
        onPressed: () => c.changeTasks([task.id], done: !task.done),
        checked: task.done,
        button: false,
        semanticLabel: [
          w.text(task.title),
          c.projectName(task.project),
          if (running) w.runningTimer,
        ].join(w.listSeparator),
        child: ExcludeSemantics(
          child: Padding(
            padding: reach.add(const EdgeInsets.symmetric(vertical: 6)),
            child: Row(
              children: [
                _Tick(task.done),
                // Its words stand over those of who is at work.
                const SizedBox(width: 19.5),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: ComicSpace.fine,
                    children: [
                      Text(
                        w.text(task.title),
                        style: t.type.title.copyWith(
                          color: task.done ? t.colors.textSecondary : null,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                          decorationThickness: 2,
                        ),
                      ),
                      Text(
                        [
                          c.projectName(task.project),
                          if (running) w.runningTimer,
                        ].join(w.dot),
                        style: t.type.meta,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A task's box: what is done is stamped into it.
class _Tick extends StatelessWidget {
  const _Tick(this.done);

  final bool done;

  @override
  Widget build(BuildContext context) {
    final c = context.comicTheme.colors;
    return SizedBox.square(
      dimension: 26,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: done ? c.caption : _fieldFill(context),
          border: Border.fromBorderSide(_ink(context, 2.5)),
          borderRadius: _cornersOf(context, 20),
        ),
        child: ComicSwap<bool>(
          value: done,
          alignment: Alignment.center,
          builder: (_, done) => done
              ? Icon(LucideIcons.check, size: 18, color: c.onCaption)
              : const SizedBox.square(dimension: 18),
        ),
      ),
    );
  }
}
