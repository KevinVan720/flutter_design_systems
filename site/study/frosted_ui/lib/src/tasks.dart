part of '../stint_frosted.dart';

extension _TaskPages on _WorkspaceState {
  Widget tasks() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => taskNavigator.currentState?.maybePop(),
    // The routes keep nodes of their own, as the app's navigator's do. Under
    // a container that merges, a route's node comes only when a list opens
    // over it, and on the web the field's input moves into it and loses the
    // focus the tap just gave it.
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: taskNavigator,
        onGenerateRoute: (settings) => PageRouteBuilder<void>(
          settings: settings,
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => ListenableBuilder(
            listenable: c.crew,
            builder: (_, _) => LayoutBuilder(
              builder: (_, panes) {
                // The board takes the whole width, and a task opens over it.
                final wide = PaneNotices.sideBySideAt(panes.maxWidth);
                final board = c.arrangement == Arrangement.board;
                return RawListDetail<String>(
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) leaveTask();
                  },
                  listWidth: 478,
                  sideBySide: wide && !board && !context.isPhone,
                  listBuilder: (_) => StintPane.list(
                    child: context.isPhone
                        ? _stages()
                        : board
                        ? _board(wide: wide)
                        : _taskList(wide: wide),
                  ),
                  detailRouteBuilder: (builder) =>
                      FrostedPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => StintPane.detail(
                    child: LayoutBuilder(
                      builder: (_, b) => b.maxWidth < 96
                          ? const SizedBox.shrink()
                          : _Editor(key: ValueKey(id), host: this, id: id),
                    ),
                  ),
                  emptyDetailBuilder: (_) => _Page(
                    topBar: FrostedAppBar.none,
                    scroll: false,
                    // The empty state is a pane of glass of its own: no card round it.
                    body: _centred(
                      SizedBox(
                        width: double.infinity,
                        child: Visibility(
                          visible: c.hasRowToOpen,
                          child: FrostedEmptyState(
                            title: Text(w.chooseTask),
                            body: Text(w.chooseTaskHelp),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
  void resetFilters() {
    search.clear();
    c.filter((f) => f.clear());
  }

  /// Opens a new task, once the open one may be left.
  Future<void> create({String? project}) async {
    if (!await mayLeave() || !mounted) return;
    cameFrom = project;
    c.newTask(project: project);
  }

  /// The board has no room beside it: an open task closes first.
  Future<void> show(Arrangement arrangement) async {
    if (c.draft != null) {
      if (!await mayLeave() || !mounted) return;
      c.openTask(null);
    }
    if (c.selecting) c.toggleSelection();
    c.arrange(arrangement);
  }

  /// What stands over the tasks in both views: the views at the start, and
  /// what narrows them down. A pane and a phone have the search on a line of
  /// its own.
  Widget _taskControls({required bool wide, required bool board}) {
    final views = KeyedSubtree(
      key: taskViews,
      child: FrostedSegmentedButton<Arrangement>(
        label: w.view,
        fill: !wide,
        segments: [
          for (final a in Arrangement.values)
            FrostedButtonSegment(a, Text(w.arrangementName(a))),
        ],
        value: c.arrangement,
        onChanged: show,
      ),
    );
    final field = FrostedSearchField(
      hintText: w.findATask,
      labelText: w.search,
      clearLabel: w.clear,
      controller: search,
      // The field's own clear empties it (and says so through onChanged): a
      // button, where an onClear made it a link.
      onChanged: (v) => c.filter((f) => f.search = v),
    );
    final Widget controls;
    if (context.isPhone) {
      controls = Row(
        spacing: 10,
        children: [
          Expanded(child: field),
          _filtersKey(wide: false, board: true),
        ],
      );
    } else if (wide && board) {
      controls = Row(
        spacing: 10,
        children: [
          views,
          const Spacer(),
          SizedBox(width: 280, child: field),
          _filtersKey(wide: true, board: true),
        ],
      );
    } else {
      controls = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (wide) Row(children: [views]) else views,
          Row(
            spacing: 10,
            children: [
              Expanded(child: field),
              _filtersKey(wide: wide, board: board),
            ],
          ),
        ],
      );
    }
    // One place in the tree with and without the chips, so the first filter
    // leaves the open panel open.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        controls,
        // The filters that are on, each a chip that turns it off.
        if (c.filters.chosen > 0)
          RawChipGroup(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in c.chosenFilters)
                FrostedChip(
                  Text(a.label),
                  onDeleted: a.clear,
                  deleteLabel: w.remove(a.label),
                ),
            ],
          ),
      ],
    );
  }

  List<Widget> get _taskActs => [
    if (context.isPhone)
      _IconAct(icon: LucideIcons.plus, label: w.newTask, act: create)
    else
      FrostedButton.glass(
        icon: const Icon(LucideIcons.plus),
        onPressed: create,
        child: Text(w.newTask),
      ),
  ];

  /// A phone shows one stage at a time.
  Widget _stages() => _Page(
    topBar: FrostedAppBar(title: Text(w.tasks), actions: _taskActs),
    scroll: false,
    body: data(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          _taskControls(wide: false, board: true),
          if (c.selecting) _selectionBar(c.selected),
          const Expanded(child: _Stages()),
        ],
      ),
    ),
  );

  /// Moves [task] to [stage], with a notice that takes it back.
  void moveTo(Task task, Stage stage) {
    final crew = c.crew, was = crew.stageOf(task);
    if (was == stage) return;
    crew.move(task, stage, 0, shown: crew.inStage(stage));
    FrostedToast.show(
      context,
      Text(w.movedTo(w.text(task.title), stage)),
      actionLabel: Text(w.undo),
      onAction: () => crew.move(
        c.data.tasks.firstWhere((t) => t.id == task.id),
        was,
        0,
        shown: crew.inStage(was),
      ),
    );
  }

  /// Every task by its stage; a card moves to the next with the pointer, a
  /// finger or the keyboard.
  Widget _board({required bool wide}) {
    final crew = c.crew;
    return _Page(
      topBar: FrostedAppBar(
        title: Text(w.tasks),
        actions: [if (!beside) command, ..._taskActs],
      ),
      scroll: false,
      body: data(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            _taskControls(wide: wide, board: true),
            Expanded(
              child: LayoutBuilder(
                builder: (_, box) => Padding(
                  padding: EdgeInsets.only(
                    bottom: math.max(
                      MediaQuery.paddingOf(context).bottom,
                      wide ? 24 : 8,
                    ),
                  ),
                  child: FrostedBoard<Task>(
                    semanticLabel: w.tasks,
                    onActivate: open,
                    columnWidth: math.max(
                      256,
                      ((box.maxWidth - 36) / 4).floorToDouble(),
                    ),
                    columns: [
                      for (final stage in Stage.values)
                        RawBoardColumn(
                          id: stage,
                          label: w.taskStage(stage),
                          items: crew.inStage(stage),
                        ),
                    ],
                    keyOf: (task) => task.id,
                    labelOf: (task) => w.text(task.title),
                    // Only an agent's question puts a task under Needs you.
                    canMove: (move) =>
                        move.to.column != Stage.needsYou ||
                        crew.stageOf(move.item) == Stage.needsYou,
                    onMove: (move) {
                      final stage = move.to.column as Stage;
                      crew.move(
                        move.item,
                        stage,
                        move.to.index,
                        shown: crew.inStage(stage),
                      );
                    },
                    itemBuilder: (_, task) => _TaskCard(task),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The open tasks by when they are due.
  Widget _taskList({required bool wide}) {
    final rows = c.visible, ids = c.selected;
    final narrowed = c.filters.narrows && c.data.tasks.isNotEmpty;
    // Sorted another way, or done, they are one list.
    final byDue =
        c.filters.sort == TaskSort.due && c.filters.status == TaskStatus.open;
    final groups = <String?, List<Task>>{};
    for (final task in rows) {
      (groups[byDue ? _dueIn(task) : null] ??= []).add(task);
    }
    return page(
      w.tasks,
      data(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            _taskControls(wide: wide, board: false),
            if (c.selecting) _selectionBar(ids),
            // FrostedEmptyState is a glass face of its own: one face, not
            // one set in a card.
            if (rows.isEmpty)
              FrostedEmptyState(
                title: Text(narrowed ? w.noMatches : w.noTasks),
                body: Text(narrowed ? w.searchHelp : w.allClear),
                // Clearing filters can't help an empty workspace.
                actionLabel: stintText(narrowed ? w.reset : null),
                onAction: narrowed ? resetFilters : null,
              )
            else
              for (final MapEntry(key: due, value: tasks) in groups.entries)
                FrostedListSection(
                  title: stintText(due),
                  aside: due == null ? null : Text(w.number(tasks.length)),
                  hairlines: true,
                  rows: [for (final task in tasks) _record(task, ids)],
                ),
          ],
        ),
      ),
      actions: [if (!beside) command, ..._taskActs],
    );
  }

  String _dueIn(Task task) {
    final days = task.due.difference(studyToday).inDays;
    final monday = addDays(mondayOf(studyToday), 7);
    return days < 0
        ? _dueNames[0]
        : days == 0
        ? _dueNames[1]
        : task.due.isBefore(monday)
        ? _dueNames[2]
        : task.due.isBefore(addDays(monday, 7))
        ? _dueNames[3]
        : _dueNames[4];
  }

  List<String> get _dueNames => [
    w.overdue,
    w.today,
    w.thisWeek,
    w.dueNextWeek,
    w.later,
  ];

  Widget _record(Task task, Set<String> ids, {VoidCallback? onHold}) =>
      _RecordRow(
        key: ValueKey('row-${task.id}'),
        title: w.text(task.title),
        meta: [
          c.projectName(task.project),
          if (c.crew.doingOf(task.id) case final doing?)
            doing
          // Under "Today" its date is said.
          else if (task.due != studyToday || c.filters.sort != TaskSort.due)
            w.shortDate(task.due).replaceAll(' ', '\u00a0'),
        ].join(w.dot),
        leading: c.selecting
            ? Icon(
                ids.contains(task.id)
                    ? LucideIcons.squareCheck
                    : LucideIcons.square,
              )
            : projectMark(task.project),
        selected: ids.contains(task.id) || c.draft?.task.id == task.id,
        onPressed: () => c.selecting ? c.toggleSelection(task.id) : open(task),
        onHold: onHold,
        action: c.selecting
            ? null
            : context.isPhone
            ? _GiveTo(task)
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: [
                  _GiveTo(task),
                  rowMenu({task.id}, '${w.actions}${w.dot}${task.id}'),
                ],
              ),
      );

  /// The key that opens the filters: under it on a wide window, changing the
  /// tasks as it goes; elsewhere in a sheet, changed on Apply.
  Widget _filtersKey({required bool wide, required bool board}) {
    final set = c.filters.chosen;
    if (!wide) {
      return FrostedBadge(
        set,
        isLabelVisible: set > 0,
        label: w.filtersKey(set),
        child: _IconAct(
          icon: LucideIcons.slidersHorizontal,
          label: w.filters,
          act: () => filters(board: board),
        ),
      );
    }
    return FrostedPopover(
      semanticLabel: w.filters,
      width: 520,
      builder: (_, controller, _) => FrostedButton.glass(
        icon: const Icon(LucideIcons.slidersHorizontal),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        child: Text(set == 0 ? w.filters : w.filtersKey(set)),
      ),
      content: Builder(
        builder: (ctx) => ConstrainedBox(
          constraints: BoxConstraints(
            // The panel opens under a key near the top of the window: it may
            // take all but the head and a margin before it scrolls.
            maxHeight: (MediaQuery.sizeOf(ctx).height - 240).clamp(
              240.0,
              double.infinity,
            ),
          ),
          child: ListenableBuilder(
            listenable: c,
            builder: (_, _) => SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  filterFields(c.filters, c.filter, live: true, board: board),
                  if (set > 0)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FrostedButton.glass(
                        onPressed: resetFilters,
                        child: Text(w.reset),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// How many rows are picked, the commands on them, and the way out.
  Widget _selectionBar(Set<String> ids) => FrostedCard(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            w.selected(ids.length),
            style: glass.textTheme.titleSmall,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            for (final act in _acts(ids))
              _IconAct(
                icon: act.glyph,
                label: act.name,
                size: FrostedIconButtonSize.small,
                act: ids.isEmpty ? null : act.run,
              ),
            _IconAct(
              icon: LucideIcons.x,
              label: w.stopSelecting,
              size: FrostedIconButtonSize.small,
              act: c.toggleSelection,
            ),
          ],
        ),
      ],
    ),
  );

  /// What can be done to these tasks, in a row's menu and over the picked
  /// rows alike.
  List<({String name, IconData glyph, VoidCallback run})> _acts(
    Set<String> selection,
  ) {
    final ids = Set.of(selection);
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    Future<void> act(VoidCallback perform) async {
      if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
      if (mounted) perform();
    }

    return [
      (
        name: done ? w.reopen : w.complete,
        glyph: LucideIcons.circleCheck,
        run: () => act(() => c.changeTasks(ids, done: !done)),
      ),
      (
        name: w.move,
        glyph: LucideIcons.folderInput,
        run: () => act(() async {
          final project = await FrostedSheet.show<String>(
            context,
            title: w.move,
            builder: (ctx) => [
              for (final p in c.projects)
                FrostedListTile(
                  title: Text(w.text(p.name)),
                  leading: projectMark(p.id),
                  onPressed: () => Navigator.pop(ctx, p.id),
                ),
            ],
          );
          if (mounted && project != null) {
            c.changeTasks(ids, project: project);
          }
        }),
      ),
      (
        name: w.delete,
        glyph: LucideIcons.trash2,
        run: () => act(() {
          final removed = c.deleteTasks(ids);
          FrostedToast.show(
            context,
            Text(w.deleted(removed.length)),
            actionLabel: Text(w.undo),
            onAction: () => c.undoDelete(removed),
          );
        }),
      ),
    ];
  }

  Widget rowMenu(Set<String> ids, String name) => Builder(
    builder: (anchor) => _IconAct(
      icon: LucideIcons.ellipsis,
      label: name,
      act: () => _openRowMenu(anchor, ids, name),
    ),
  );

  Future<void> _openRowMenu(
    BuildContext anchor,
    Set<String> ids,
    String name,
  ) async {
    final task = c.data.tasks.where((t) => t.id == ids.single).firstOrNull;
    final own = task == null ? null : c.crew.stageOf(task);
    // A phone has no board beside: its menu moves a task from stage to stage.
    final stages = [
      if (context.isPhone)
        for (final stage in Stage.values)
          if (stage != own && stage != Stage.needsYou) stage,
    ];
    final acts = _acts(ids).skip(context.isPhone ? 1 : 0).toList();
    final chosen = await FrostedMenu.show<int>(
      anchor,
      semanticLabel: name,
      items: [
        for (final stage in stages)
          FrostedMenuItem(
            -1 - stage.index,
            Text(w.moveToStage(stage)),
            leading: FrostedWorkMark(state: _workOf(stage), size: 16),
          ),
        for (final (i, act) in acts.indexed)
          FrostedMenuItem(
            i,
            Text(act.name),
            leading: Icon(act.glyph),
            isDestructiveAction: act.name == w.delete,
          ),
        FrostedMenuItem(
          acts.length,
          Text(w.selectSeveral),
          leading: const Icon(LucideIcons.listChecks),
        ),
      ],
    );
    if (chosen == null || !mounted) return;
    if (chosen < 0) {
      moveTo(task!, Stage.values[-1 - chosen]);
    } else if (chosen < acts.length) {
      acts[chosen].run();
    } else {
      c.toggleSelection();
      for (final id in ids) {
        c.toggleSelection(id);
      }
    }
  }

  /// The fields of the filters [f], in two columns where they fit; [change]
  /// edits them, a sheet's copy or the list's own ([live]). People and labels
  /// each take several at once.
  Widget filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change, {
    bool live = false,
    bool board = false,
  }) => LayoutBuilder(
    builder: (ctx, box) {
      final paired =
          MediaQuery.sizeOf(ctx).width >= 600 &&
          box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 350;
      const gap = 16.0;
      // A select's menu would close the popover round it, so a popover offers
      // the same choices as radios.
      final status = live
          ? FrostedRadioGroup<TaskStatus>(
              labelText: w.status,
              value: f.status,
              options: [
                for (final s in TaskStatus.values)
                  FrostedRadio(s, Text(w.statusName(s))),
              ],
              onChanged: (v) => change((f) => f.status = v),
            )
          : FrostedSelect(
              labelText: w.status,
              value: f.status,
              options: [
                for (final s in TaskStatus.values)
                  FrostedSelectOption(s, Text(w.statusName(s))),
              ],
              onChanged: (v) => change((f) => f.status = v),
            );
      final sort = live
          ? FrostedRadioGroup<TaskSort>(
              labelText: w.sort,
              value: f.sort,
              options: [
                for (final s in TaskSort.values)
                  FrostedRadio(s, Text(w.sortName(s))),
              ],
              onChanged: (v) => change((f) => f.sort = v),
            )
          : FrostedSelect(
              labelText: w.sort,
              value: f.sort,
              options: [
                for (final s in TaskSort.values)
                  FrostedSelectOption(s, Text(w.sortName(s))),
              ],
              onChanged: (v) => change((f) => f.sort = v),
            );
      final project = FrostedCheckboxGroup<String>(
        labelText: w.project,
        options: [for (final p in c.projects) p.id],
        labelOf: c.projectName,
        value: f.projects,
        onChanged: (v) => change((f) => f.projects = v),
      );
      final assignee = live
          ? FrostedCheckboxGroup<String>(
              labelText: w.assignee,
              options: _everybody,
              labelOf: c.personName,
              value: f.assignees,
              onChanged: (v) => change((f) => f.assignees = v),
            )
          : FrostedMultiSelect<String>(
              labelText: w.assignee,
              hintText: w.anyone,
              options: _everybody,
              displayStringForOption: c.personName,
              values: [
                for (final id in _everybody)
                  if (f.assignees.contains(id)) id,
              ],
              onChanged: (v) => change((f) => f.assignees = v.toSet()),
            );
      final labels = live
          ? FrostedCheckboxGroup<Label>(
              labelText: w.labels,
              options: Label.values,
              labelOf: w.labelName,
              value: f.labels,
              onChanged: (v) => change((f) => f.labels = v),
            )
          : FrostedMultiSelect<Label>(
              labelText: w.labels,
              hintText: w.anyLabel,
              options: Label.values,
              displayStringForOption: w.labelName,
              values: [
                for (final l in Label.values)
                  if (f.labels.contains(l)) l,
              ],
              onChanged: (v) => change((f) => f.labels = v.toSet()),
            );
      Widget column(List<Widget> fields) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: fields,
      );
      // The board has a column for each stage, in an order of its own.
      if (!paired) {
        return column([
          if (!board) ...[status, sort],
          project,
          assignee,
          labels,
        ]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: gap,
        children: [
          Expanded(child: column([if (!board) status, project, labels])),
          Expanded(child: column([if (!board) sort, assignee])),
        ],
      );
    },
  );

  Future<void> filters({required bool board}) async {
    final draft = c.filters.copy();
    await FrostedSheet.show<void>(
      context,
      title: w.filters,
      builder: (sheet) => [
        StatefulBuilder(
          builder: (_, set) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              filterFields(
                draft,
                (edit) => set(() => edit(draft)),
                board: board,
              ),
              _Actions([
                (
                  w.reset,
                  () {
                    resetFilters();
                    Navigator.pop(sheet);
                  },
                ),
                (
                  w.apply,
                  () {
                    c.filter((f) => f.take(draft));
                    Navigator.pop(sheet);
                  },
                ),
              ], primaryLast: true),
            ],
          ),
        ),
      ],
    );
  }
}

/// People and agents, by ID.
final _everybody = [
  for (final person in team) person.id,
  for (final agent in agents) agent.id,
];

/// A task on the board: what it is, where it belongs, what goes on, when it is
/// due and who does it.
class _TaskCard extends StatelessWidget {
  const _TaskCard(this.task, {this.still = false});
  final Task task;

  /// Whether it is only a picture of the card, on its way under a finger.
  final bool still;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final stage = crew.stageOf(task);
    final late = !task.done && task.due.isBefore(studyToday);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(w.text(task.title), style: context.rowStyle),
        const SizedBox(height: 2),
        _Facts([c.projectName(task.project)]),
        if (crew.doingOf(task.id) case final doing?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              spacing: 8,
              children: [
                FrostedWorkMark(
                  state: stage == Stage.needsYou
                      ? RawWorkState.needsYou
                      : RawWorkState.working,
                  size: 16,
                ),
                Expanded(child: Text(doing, style: context.type.bodySmall)),
              ],
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                task.due == studyToday && !task.done
                    ? w.today
                    : w.shortDate(task.due),
                style: context.type.labelSmall.copyWith(
                  color: late ? context.ink.danger : null,
                ),
              ),
            ),
            still ? _Face(task.assignee, size: 28) : _GiveTo(task),
          ],
        ),
      ],
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: ColoredBox(color: context.frostedTheme.colorScheme.border),
  );
}

/// Stands the empty detail pane's placeholder in the middle of the pane, both
/// ways, and scrolls it when the pane is shorter than it.
Widget _centred(Widget child) => LayoutBuilder(
  builder: (_, box) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: box.maxHeight),
      child: Center(child: child),
    ),
  ),
);
