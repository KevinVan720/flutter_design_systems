part of '../stint_pixel_art.dart';

extension _Today on _WorkspaceState {
  /// The day: the companions who wait for an answer, and beside them the quest
  /// log, which is the day's plan, and who is at what. The timer stands in the
  /// status bar, here as everywhere.
  Widget today() => _Page(
    title: w.today,
    facts: [if (!context.isPhone) w.greeting],
    acts: [
      if (!context.isPhone && context.readersSize < 1.4)
        _set(
          [w.weekday(studyToday), w.shortDate(studyToday)].join(' '),
          context.px.textTheme.title,
        ),
      if (searchAct case final search?)
        KeyedSubtree(key: commandSpot, child: search),
      // A phone's bar has no place for New and for Settings.
      if (context.isPhone) ...[
        Builder(
          builder: (anchor) => _IconAct(
            icon: PixelIcons.add,
            label: w.startNew,
            act: () => startNew(anchor),
          ),
        ),
        _IconAct(
          icon: PixelIcons.settings,
          label: w.settings,
          act: () => go(Place.settings),
        ),
      ],
    ],
    body: WhenReady(
      this,
      builder: (context) => LayoutBuilder(
        builder: (context, box) {
          final grid = context.grid, phone = context.isPhone;
          final wide = box.maxWidth / StintTextSize.of(context) >= 860;
          // A phone's tour points at the first question: all of them together
          // are higher than the screen.
          final needs = _On.bare(
            child: phone
                ? NeedsYou(spot: needsSpot)
                : KeyedSubtree(key: needsSpot, child: const NeedsYou()),
          );
          final plan = KeyedSubtree(key: planSpot, child: const _Log());
          const working = _On(_Ground.well, child: AtWorkNow());
          Widget column(List<Widget> children) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: grid.art(11),
            children: children,
          );
          if (!wide) {
            return column([
              if (phone)
                KitText(w.greeting, style: context.kit.text(context).quiet),
              needs,
              plan,
              working,
            ]);
          }
          // Whole pixels for both columns.
          final gap = context.kit.gutter + grid.art(2);
          final second = grid.art(grid.floor(box.maxWidth) * 5 ~/ 12);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: PagePart(child: needs)),
              SizedBox(width: gap),
              SizedBox(
                width: second,
                child: PagePart(child: column([plan, working])),
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// The quest log: the day's plan in Maya's order. A press checks a task off, its
/// grip moves it, or a long press, or Alt and an arrow.
class _Log extends StatelessWidget {
  const _Log();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    final done = tasks.where((t) => t.done).length;
    return _On.bare(
      child: _Section(
        w.todaysPlan,
        end: tasks.isEmpty ? null : KitText(w.progress(done, tasks.length)),
        child: tasks.isEmpty
            ? _Well(padding: 6, child: KitText(w.noTasksToday))
            : _Well(
                // Tab walks the whole list before what is under it.
                child: FocusTraversalGroup(
                  child: StintGripList(
                    builder: (row) => PixelReorderableList<Task>(
                      items: tasks,
                      labelOf: (task) => w.text(task.title),
                      onReorder: c.movePlan,
                      itemBuilder: (_, task) =>
                          row((beside) => _LogRow(task, beside: beside)),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow(this.task, {required this.beside});

  final Task task;

  /// The width the list keeps beside the row: its margins and its grip.
  final double beside;

  @override
  Widget build(BuildContext context) {
    final t = context.px, c = context.crew.c, w = c.words, grid = context.grid;
    final text = context.kit.text(context);
    final running = c.data.timer?.taskId == task.id;
    // The list's own room: three pixels round the row, and its grip after it.
    // The press is as large as all of it.
    final edge = grid.art(3);
    final reach = EdgeInsetsDirectional.fromSTEB(
      edge,
      edge,
      beside - edge,
      edge,
    );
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
          padding: reach.add(
            EdgeInsetsDirectional.fromSTEB(
              grid.art(2),
              grid.art(1),
              0,
              grid.art(1),
            ),
          ),
          child: Row(
            children: [
              // On the line of the faces in the list under it.
              SizedBox(
                width: grid.art(20),
                child: Center(child: _Tick(task.done)),
              ),
              const PixelGapX(5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _set(
                      w.text(task.title),
                      text.row.copyWith(
                        color: task.done ? t.colors.textMuted : null,
                        decoration: task.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const PixelGapY(1),
                    _set(
                      [
                        c.projectName(task.project),
                        if (running) w.runningTimer,
                      ].join(w.dot),
                      text.quiet,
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

/// A task's box, checked once it is done: the look's own, which the row presses.
class _Tick extends StatelessWidget {
  const _Tick(this.done);

  final bool done;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ExcludeFocus(
      child: IgnorePointer(
        child: PixelCheckbox(value: done, onChanged: (_) {}),
      ),
    ),
  );
}
