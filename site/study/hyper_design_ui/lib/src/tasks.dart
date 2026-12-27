part of '../stint_hyper_design.dart';

extension _Tasks on _WorkspaceState {
  Widget tasks() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => taskNavigator.currentState?.maybePop(),
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: taskNavigator,
        onGenerateRoute: (_) => PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (ctx, _, _) => ListenableBuilder(
            listenable: c,
            builder: (ctx, _) => LayoutBuilder(
              builder: (_, panes) {
                final room = PaneNotices.sideBySideAt(panes.maxWidth);
                // A table takes the whole width, and a task opens over it.
                final table = room && c.taskLayout == TaskLayout.table;
                final sideBySide = room && !table;
                return RawListDetail<String>(
                  sideBySide: sideBySide,
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: math.min(_listWidth, panes.maxWidth * 0.42),
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: _under != null
                        ? today()
                        : _taskList(room: room, table: table),
                  ),
                  detailRouteBuilder: (builder) =>
                      HyperPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => notices.detail(
                    sideBySide: sideBySide,
                    child: LayoutBuilder(
                      builder: (ctx, box) => box.maxWidth < 96
                          ? const SizedBox.shrink()
                          : _Editor(
                              key: ValueKey(id),
                              studio: this,
                              id: id,
                              pushed: !sideBySide,
                            ),
                    ),
                  ),
                  emptyDetailBuilder: (_) => Center(
                    child: SingleChildScrollView(
                      child: HyperStatusView(
                        icon: HyperIcons.sheet,
                        title: Text(w.chooseTask),
                        message: Text(w.chooseTaskHelp),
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

  void reset() {
    search.clear();
    c.filter((f) => f.reset());
  }

  /// A table opens tasks over it: an open one closes first.
  Future<void> show(TaskLayout layout) async {
    if (layout == TaskLayout.table && c.draft != null) {
      if (!await mayLeave() || !mounted) return;
      c.openTask(null);
    }
    c.showLayout(layout);
  }

  /// [room]: a window that takes a table or an open task beside the list;
  /// [table]: the tasks show as one. A long press on a row starts to choose
  /// tasks: the page's name counts them then, and what to do with them floats
  /// at the foot.
  Widget _taskList({required bool room, required bool table}) {
    final f = c.filters, result = c.visible;
    final ready = c.state == DataState.ready;
    final noMatches = c.data.tasks.isNotEmpty && f.active;
    final selecting = c.selecting;
    // The status has its own chips; the button counts the others.
    final filters = f.count - (f.status == TaskStatus.all ? 0 : 1);
    final list = screen(
      title: selecting ? w.selected(c.selected.length) : w.tasks,
      pane: room && !selecting,
      // A table is a page by itself, and no wider than one.
      whole: !table,
      pageKey: const PageStorageKey('tasks'),
      searchField: HyperSearchField(
        controller: search,
        hintText: w.titleOrId,
        semanticLabel: w.search,
        showCancel: !room,
        onChanged: (v) => c.filter((f) => f.search = v),
      ),
      leading: selecting
          ? HyperIconButton.plain(
              icon: const HyperIcon(HyperIcons.close),
              semanticLabel: w.stopSelecting,
              onPressed: c.toggleSelection,
            )
          : null,
      actions: selecting
          ? [
              HyperTooltip(
                message: w.selectAll,
                child: HyperIconButton.plain(
                  icon: const HyperIcon(HyperIcons.checklistOutline),
                  semanticLabel: w.selectAll,
                  onPressed: c.selectResults,
                ),
              ),
            ]
          : [
              if (room)
                HyperIconButton.plain(
                  icon: const HyperIcon(HyperIcons.add),
                  semanticLabel: w.newTask,
                  onPressed: create,
                ),
              HyperIconButton.plain(
                icon: filters == 0
                    ? const HyperIcon(HyperIcons.filter)
                    : HyperBadge(
                        label: w.number(filters),
                        child: const HyperIcon(HyperIcons.filter),
                      ),
                semanticLabel: filters == 0 ? w.filters : w.filtersKey(filters),
                onPressed: _filterTasks,
              ),
              _listMenu(room: room),
            ],
      slivers: (width) => [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              RawChipGroup(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in TaskStatus.values)
                    HyperChip(
                      label: Text(w.statusName(status)),
                      selected: f.status == status,
                      onSelected: (_) => c.filter((f) => f.status = status),
                    ),
                  for (final p in projects)
                    if (f.projects.contains(p.id))
                      HyperChip(
                        label: Text(c.projectName(p.id)),
                        selected: true,
                        onSelected: (_) => c.filter(
                          (f) => f.projects = {...f.projects}..remove(p.id),
                        ),
                      ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
        if (!ready || result.isEmpty)
          SliverToBoxAdapter(
            child: dataBody(
              () => HyperStatusView(
                icon: noMatches ? HyperIcons.search : HyperIcons.sheet,
                title: Text(noMatches ? w.noMatches : w.noTasks),
                message: Text(noMatches ? w.searchHelp : w.allClear),
                actions: [
                  if (noMatches)
                    HyperButton(
                      size: HyperButtonSize.medium,
                      onPressed: reset,
                      child: Text(w.reset),
                    ),
                ],
              ),
            ),
          )
        else if (table)
          SliverToBoxAdapter(child: _taskTable())
        else if (f.sort == TaskSort.due)
          for (final (i, (day, tasks)) in _byDay(result).indexed) ...[
            SliverToBoxAdapter(
              child: HyperSectionHeader(
                title: Text(day == studyToday ? w.today : w.shortDate(day)),
                // The chips above leave room enough over the first.
                style: i > 0
                    ? null
                    : const HyperStyle(
                        padding: WidgetStatePropertyAll(
                          EdgeInsets.fromLTRB(16, 4, 16, 11.5),
                        ),
                      ),
              ),
            ),
            _taskGroup(tasks, (t) => w.duration(t.estimate)),
          ]
        else
          _taskGroup(result, (t) => w.shortDate(t.due)),
        // The bar at the foot covers no row.
        if (selecting) const SliverToBoxAdapter(child: SizedBox(height: 76)),
      ],
    );
    return PopScope<Object?>(
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && c.selecting) c.toggleSelection();
      },
      child: Actions(
        actions: {
          if (selecting)
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (_) => c.toggleSelection(),
            ),
        },
        child: Stack(
          fit: StackFit.expand,
          children: [list, if (selecting) _selection()],
        ),
      ),
    );
  }

  // [tasks], which stand in the order of their days, as one list for each day.
  List<(DateTime, List<Task>)> _byDay(List<Task> tasks) {
    final days = <(DateTime, List<Task>)>[];
    for (final task in tasks) {
      if (days.isEmpty || days.last.$1 != task.due) days.add((task.due, []));
      days.last.$2.add(task);
    }
    return days;
  }

  // One card of tasks, with what [end] says at the end of each row.
  Widget _taskGroup(List<Task> tasks, String Function(Task) end) =>
      HyperSliverListGroup(
        itemCount: tasks.length,
        findChildIndexCallback: (key) {
          final at = tasks.indexWhere(
            (t) => ValueKey('task-row-${t.id}') == key,
          );
          return at < 0 ? null : at;
        },
        itemBuilder: (_, i) => _taskRow(tasks[i], end: end(tasks[i])),
      );

  /// What can be done with the chosen tasks, in a bar where a phone's places
  /// stand.
  Widget _selection() {
    final foot = MediaQuery.paddingOf(context).bottom;
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, math.max(25.5, foot)),
        child: RawToasterKeepClear(
          child: HyperToolbar(
            isFloating: true,
            semanticLabel: w.actions,
            children: [
              for (final act in _acts(c.selected))
                HyperTooltip(
                  message: act.label,
                  child: HyperIconButton.plain(
                    icon: HyperIcon(act.icon),
                    semanticLabel: act.label,
                    onPressed: c.selected.isEmpty ? null : act.run,
                    style: const HyperStyle(
                      minimumSize: WidgetStatePropertyAll(Size(72, 46)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The order of the tasks, how they show, and the way to choose several.
  Widget _listMenu({required bool room}) => HyperMenu(
    semanticLabel: w.view,
    entries: [
      HyperMenuEntry(label: w.select, onPressed: c.toggleSelection),
      const HyperMenuEntry.divider(),
      for (final s in TaskSort.values)
        HyperMenuEntry(
          label: w.sortName(s),
          checked: c.filters.sort == s,
          onPressed: () => c.filter((f) => f.sort = s),
        ),
      if (room) ...[
        const HyperMenuEntry.divider(),
        for (final layout in TaskLayout.values)
          HyperMenuEntry(
            label: w.layoutName(layout),
            checked: c.taskLayout == layout,
            onPressed: () => show(layout),
          ),
      ],
    ],
    builder: (_, anchor) => HyperIconButton.plain(
      icon: const HyperIcon(HyperIcons.more),
      semanticLabel: w.view,
      onPressed: anchor.toggle,
    ),
  );

  /// The tasks as a table: a press on a heading sorts, a row opens its task
  /// (or, while selecting, picks it), and the pages step under it.
  Widget _taskTable() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _gap,
    children: [
      HyperDataTable<Task>(
        controller: c.table,
        cellBuilder: (_, task, column) => Text(c.table.text(task, column)),
        flexOf: (column) => column.id == 'title' ? 3 : 2,
        selectable: c.selecting,
        onActivate: open,
      ),
      if (c.table.pageCount > 1)
        Center(
          child: HyperPagination(
            semanticLabel: w.pages,
            page: c.table.page,
            count: c.table.pageCount,
            onChanged: c.table.goToPage,
          ),
        ),
    ],
  );

  /// The filters in a sheet or a dialog, applied together.
  Future<void> _filterTasks() async {
    final draft = c.filters.copy();
    await raise(
      title: w.filters,
      builder: (_) => StatefulBuilder(
        builder: (_, set) {
          void change(VoidCallback edit) => set(edit);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              HyperCheckboxGroup<String>(
                legendText: w.project,
                options: [for (final p in projects) p.id],
                labelOf: c.projectName,
                value: draft.projects,
                onChanged: (v) => change(() => draft.projects = v),
              ),
              HyperListGroup(
                children: [
                  _Choice(
                    name: w.assignee,
                    value: draft.assignees.isEmpty
                        ? w.anyone
                        : [
                            for (final p in team)
                              if (draft.assignees.contains(p.id))
                                c.personName(p.id),
                          ].join(', '),
                    entries: [
                      HyperMenuEntry(
                        label: w.anyone,
                        checked: draft.assignees.isEmpty,
                        onPressed: () => change(() => draft.assignees = {}),
                      ),
                      for (final p in team)
                        HyperMenuEntry(
                          label: c.personName(p.id),
                          checked: draft.assignees.contains(p.id),
                          onPressed: () => change(
                            () =>
                                draft.assignees = draft.assignees.contains(p.id)
                                ? ({...draft.assignees}..remove(p.id))
                                : {...draft.assignees, p.id},
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              HyperField(
                labelText: w.labels,
                mergeSemantics: false,
                child: RawChipGroup(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final l in Label.values)
                      HyperChip(
                        label: Text(w.labelName(l)),
                        selected: draft.labels.contains(l),
                        onSelected: (on) => change(
                          () => draft.labels = on
                              ? {...draft.labels, l}
                              : ({...draft.labels}..remove(l)),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      other: w.reset,
      onOther: reset,
      action: w.apply,
      onAction: () {
        c.filter((f) => f.take(draft));
        return true;
      },
    );
  }

  /// What can be done with the tasks [ids].
  List<({HyperIconData icon, String label, VoidCallback run})> _acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        icon: HyperIcons.success,
        label: done ? w.reopen : w.complete,
        run: () => _act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      (
        icon: HyperIcons.folderOutline,
        label: w.move,
        run: () => _move({...ids}),
      ),
      (
        icon: HyperIcons.trash,
        label: w.delete,
        run: () => deleteTasks({...ids}),
      ),
    ];
  }

  Future<void> _act(Set<String> ids, VoidCallback change) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) change();
  }

  // The project to move the tasks to, from a sheet of actions.
  Future<void> _move(Set<String> ids) => showHyperActionSheet(
    context: context,
    title: Text(w.move),
    actions: [
      for (final p in projects)
        HyperSheetAction(
          c.projectName(p.id),
          onPressed: () => _act(ids, () => c.changeTasks(ids, project: p.id)),
        ),
    ],
  );

  Widget _taskRow(Task t, {required String end, bool plain = false}) {
    final runs = plain && c.data.timer?.taskId == t.id;
    final choosing = !plain && c.selecting;
    final chosen = c.selected.contains(t.id);
    final key = ValueKey('task-row-${t.id}');
    final row = HyperListTile(
      key: plain ? key : null,
      leading: choosing
          ? null
          : HyperCheckbox(
              value: t.done,
              semanticLabel: w.text(t.title),
              onChanged: (on) => c.changeTasks([t.id], done: on),
            ),
      title: Builder(
        builder: (context) => Text(
          w.text(t.title),
          style: t.done
              ? TextStyle(color: HyperTheme.of(context).colors.inkFaint)
              : null,
        ),
      ),
      // Large text gives the day a place under the name.
      subtitle: Text(
        [
          c.projectName(t.project),
          if (runs) w.runningTimer,
          if (large) end,
        ].join(w.dot),
      ),
      trailing: choosing
          ? ExcludeSemantics(
              child: ExcludeFocus(
                child: IgnorePointer(
                  child: HyperCheckbox(value: chosen, onChanged: (_) {}),
                ),
              ),
            )
          : large
          ? null
          : Text(end),
      selected: !plain && !choosing && c.draft?.task.id == t.id,
      onTap: () => choosing ? c.toggleSelection(t.id) : open(t),
      onLongPress: plain ? null : () => c.toggleSelection(t.id),
    );
    if (plain) return row;
    if (choosing) {
      return MergeSemantics(
        key: key,
        child: Semantics(checked: chosen, child: row),
      );
    }
    return HyperSwipeActions(
      key: key,
      endActions: [
        HyperSwipeAction(
          label: t.done ? w.reopen : w.complete,
          onPressed: () =>
              _act({t.id}, () => c.changeTasks([t.id], done: !t.done)),
        ),
        HyperSwipeAction(
          label: w.delete,
          isDestructiveAction: true,
          onPressed: () => deleteTasks({t.id}),
        ),
      ],
      child: row,
    );
  }

  /// Takes the tasks [ids] out, with a notice that brings them back.
  Future<void> deleteTasks(Set<String> ids) => _act(ids, () {
    final removed = c.deleteTasks(ids);
    showHyperToast(
      notices.forList(context),
      Text(w.deleted(removed.length)),
      actionLabel: Text(w.undo),
      onAction: () => c.undoDelete(removed),
    );
  });
}
