part of '../stint_backlit.dart';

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
                final wide = PaneNotices.sideBySideAt(panes.maxWidth);
                // A table takes the whole width, and a task opens over it.
                final table = wide && c.taskLayout == TaskLayout.table;
                final sideBySide = wide && !table;
                return RawListDetail<String>(
                  sideBySide: sideBySide,
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: _listWidth,
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: _taskList(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (builder) =>
                      BacklitPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => notices.detail(
                    sideBySide: sideBySide,
                    child: LayoutBuilder(
                      builder: (ctx, box) => box.maxWidth < 96
                          ? const SizedBox.shrink()
                          : _Editor(key: ValueKey(id), studio: this, id: id),
                    ),
                  ),
                  emptyDetailBuilder: (_) => _centred(
                    Visibility(
                      visible: c.hasRowToOpen,
                      child: BacklitStatusView(
                        icon: BacklitIcons.check,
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

  /// [wide]: a window that takes a table; [table]: the tasks show as one.
  Widget _taskList({required bool wide, required bool table}) {
    final f = c.filters, result = c.visible;
    final noMatches = c.data.tasks.isNotEmpty && f.active;
    // The status has its own chips; the button counts the others.
    final filters = f.count - (f.status == TaskStatus.all ? 0 : 1);
    final rows = c.state == DataState.ready && result.isNotEmpty && !table
        ? _taskRows(result)
        : null;
    return screen(
      w.tasks,
      rows: rows,
      count: c.state == DataState.ready ? w.number(result.length) : null,
      actions: [
        BacklitIconButton.plain(
          icon: BacklitIcon(
            c.selecting ? BacklitIcons.close : BacklitIcons.check,
          ),
          semanticLabel: c.selecting ? w.stopSelecting : w.select,
          onPressed: c.toggleSelection,
        ),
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
      (width) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Large text gives the button a line of its own.
          if (large) ...[
            _searchField(),
            const SizedBox(height: 14),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _filterButton(wide: wide, count: filters),
            ),
          ] else
            Row(
              spacing: 12,
              children: [
                Expanded(child: _searchField()),
                _filterButton(wide: wide, count: filters),
              ],
            ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 14,
            children: [
              RawChipGroup(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in TaskStatus.values)
                    BacklitChip(
                      label: Text(w.statusName(status)),
                      selected: f.status == status,
                      onSelected: (_) => c.filter((f) => f.status = status),
                    ),
                ],
              ),
              if (wide)
                BacklitSegmentedButton<TaskLayout>(
                  semanticLabel: w.view,
                  segments: [
                    for (final l in TaskLayout.values)
                      BacklitSegment(value: l, label: w.layoutName(l)),
                  ],
                  value: c.taskLayout,
                  onChanged: show,
                ),
            ],
          ),
          if (c.selecting) ...[const SizedBox(height: 14), _selection()],
          const SizedBox(height: 18),
          if (rows == null)
            dataBody(
              () => table && result.isNotEmpty
                  ? _taskTable()
                  : BacklitStatusView(
                      icon: noMatches
                          ? BacklitIcons.search
                          : BacklitIcons.check,
                      title: Text(noMatches ? w.noMatches : w.noTasks),
                      message: Text(noMatches ? w.searchHelp : w.allClear),
                      actions: [
                        if (noMatches)
                          BacklitButton(onPressed: reset, child: Text(w.reset)),
                      ],
                    ),
            ),
        ],
      ),
    );
  }

  /// The tasks, those in view built.
  Widget _taskRows(List<Task> tasks) => SliverList.builder(
    itemCount: tasks.length,
    findChildIndexCallback: (key) {
      final at = tasks.indexWhere((t) => ValueKey(t.id) == key);
      return at < 0 ? null : at;
    },
    itemBuilder: (_, i) => _Outset(
      key: ValueKey(tasks[i].id),
      start: _row,
      end: _row,
      child: _taskRow(tasks[i]),
    ),
  );

  /// How many tasks are picked, and what can be done with them.
  Widget _selection() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              w.selected(c.selected.length),
              style: theme.textTheme.bodyStrong,
            ),
          ),
          BacklitToolbar(
            semanticLabel: w.actions,
            children: [
              for (final act in _acts(c.selected))
                BacklitTooltip(
                  message: act.label,
                  child: BacklitIconButton.plain(
                    icon: BacklitIcon(act.icon),
                    semanticLabel: act.label,
                    onPressed: c.selected.isEmpty ? null : act.run,
                  ),
                ),
            ],
          ),
        ],
      ),
      // On a line of its own: beside the actions it leaves them no room in a
      // longer language.
      _Outset(
        start: 20,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: BacklitButton.text(
            onPressed: c.selectResults,
            child: Text(w.selectAll),
          ),
        ),
      ),
    ],
  );

  /// The tasks as a table: a press on a heading sorts, a row opens its task
  /// (or, while selecting, picks it), and the pages step under it.
  Widget _taskTable() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      BacklitDataTable<Task>(
        controller: c.table,
        cellBuilder: (_, task, column) => Text(c.table.text(task, column)),
        flexOf: (column) => column.id == 'title' ? 3 : 2,
        selectable: c.selecting,
        onActivate: open,
      ),
      if (c.table.pageCount > 1)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: BacklitPagination(
            semanticLabel: w.pages,
            page: c.table.page,
            count: c.table.pageCount,
            onChanged: c.table.goToPage,
          ),
        ),
    ],
  );

  Widget _searchField() => BacklitSearchField(
    controller: search,
    hintText: w.titleOrId,
    semanticLabel: w.search,
    onChanged: (v) => c.filter((f) => f.search = v),
  );

  /// The filters open under their button on a wide window, beside the list
  /// they change at once; on a phone in a sheet, applied together.
  Widget _filterButton({required bool wide, required int count}) {
    Widget button(VoidCallback onPressed) => BacklitButton(
      style: _besideField(context),
      onPressed: onPressed,
      child: Text(count == 0 ? w.filters : w.filtersKey(count)),
    );
    if (phone) return button(_filterSheet);
    return BacklitPopover(
      semanticLabel: w.filters,
      width: 340,
      builder: (_, anchor) => button(anchor.toggle),
      content: (_, _) => ListenableBuilder(
        listenable: c,
        builder: (_, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            _filterFields(c.filters, c.filter),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: BacklitButton(onPressed: reset, child: Text(w.reset)),
            ),
          ],
        ),
      ),
    );
  }

  /// The fields of the filters [f]; [change] edits them, the list's own or a
  /// sheet's copy.
  Widget _filterFields(
    TaskFilters f,
    void Function(void Function(TaskFilters) edit) change,
  ) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 18,
    children: [
      BacklitSelect<TaskSort>(
        labelText: w.sort,
        value: f.sort,
        items: [
          for (final s in TaskSort.values)
            BacklitSelectItem(value: s, label: w.sortName(s)),
        ],
        onChanged: (v) => change((f) => f.sort = v),
      ),
      BacklitCheckboxGroup<String>(
        legendText: w.project,
        options: [for (final p in projects) p.id],
        labelOf: c.projectName,
        value: f.projects,
        onChanged: (v) => change((f) => f.projects = v),
      ),
      BacklitTagInput<String>(
        labelText: w.assignee,
        hintText: w.anyone,
        options: [for (final p in team) p.id],
        displayStringForOption: c.personName,
        values: [
          for (final p in team)
            if (f.assignees.contains(p.id)) p.id,
        ],
        onChanged: (v) => change((f) => f.assignees = v.toSet()),
      ),
      BacklitCheckboxGroup<Label>(
        legendText: w.labels,
        options: Label.values,
        labelOf: w.labelName,
        value: f.labels,
        onChanged: (v) => change((f) => f.labels = v),
      ),
    ],
  );

  Future<void> _filterSheet() async {
    final draft = c.filters.copy();
    await raise<void>(
      title: w.filters,
      builder: (_) => StatefulBuilder(
        builder: (_, set) =>
            _filterFields(draft, (edit) => set(() => edit(draft))),
      ),
      actions: (close) => [
        BacklitButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        BacklitButton.primary(
          onPressed: () {
            c.filter((f) => f.take(draft));
            close();
          },
          child: Text(w.apply),
        ),
      ],
    );
  }

  Widget _taskRow(Task t) {
    final ids = {t.id};
    final chosen = c.selecting
        ? c.selected.contains(t.id)
        : c.draft?.task.id == t.id;
    Widget row = BacklitListTile(
      key: ValueKey('task-row-${t.id}'),
      // One width for either mark, so that the titles keep their edge.
      leading: SizedBox(
        width: 30 * em.clamp(1, 1.5),
        child: c.selecting
            ? Center(
                widthFactor: 1,
                heightFactor: 1,
                child: _RowBox(on: chosen),
              )
            : BacklitAvatar(
                initials: _initials(c.personName(t.assignee)),
                size: 30,
              ),
      ),
      title: Text(
        w.text(t.title),
        style: t.done
            ? TextStyle(
                decoration: TextDecoration.lineThrough,
                color: theme.colors.inkFaint,
              )
            : null,
      ),
      // Large text gives the day a place under the name.
      subtitle: Text(
        large
            ? '${c.projectName(t.project)}\n${w.shortDate(t.due)}'
            : c.projectName(t.project),
      ),
      trailing: c.selecting
          ? Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: large ? null : Text(w.shortDate(t.due)),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [if (!large) Text(w.shortDate(t.due)), _more(t)],
            ),
      selected: chosen && !c.selecting,
      style: BacklitStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.fromSTEB(_row, 7 * em, 4, 7 * em),
        ),
      ),
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    if (c.selecting) {
      row = MergeSemantics(
        child: Semantics(checked: chosen, child: row),
      );
    }
    return BacklitSwipeActions(
      endActions: [
        BacklitSwipeAction(
          label: t.done ? w.reopen : w.complete,
          onPressed: () => _act(ids, () => c.changeTasks(ids, done: !t.done)),
        ),
        BacklitSwipeAction(
          label: w.delete,
          isDestructiveAction: true,
          onPressed: () => _remove(ids),
        ),
      ],
      child: row,
    );
  }

  /// What can be done with the tasks [ids]: a row's menu and the toolbar over
  /// the picked rows offer the same.
  List<({BacklitIconData icon, String label, VoidCallback run})> _acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        icon: BacklitIcons.success,
        label: done ? w.reopen : w.complete,
        run: () => _act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      (icon: BacklitIcons.folder, label: w.move, run: () => _move(ids)),
      (icon: BacklitIcons.trash, label: w.delete, run: () => _remove(ids)),
    ];
  }

  Widget _more(Task t) => BacklitMenu(
    semanticLabel: w.actions,
    entries: [
      for (final act in _acts({t.id})) ...[
        if (act.label == w.delete) const BacklitMenuEntry.divider(),
        BacklitMenuEntry(
          label: act.label,
          isDestructiveAction: act.label == w.delete,
          onPressed: act.run,
        ),
      ],
    ],
    builder: (_, anchor) => BacklitIconButton.plain(
      icon: const BacklitIcon(BacklitIcons.more),
      semanticLabel: '${w.actions}${w.dot}${t.id}',
      onPressed: anchor.toggle,
    ),
  );

  Future<void> _act(Set<String> ids, VoidCallback change) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) change();
  }

  void _remove(Set<String> ids) => _act(ids, () {
    final removed = c.deleteTasks(ids);
    showBacklitToast(
      notices.forList(context),
      Text(w.deleted(removed.length)),
      actionLabel: Text(w.undo),
      onAction: () => c.undoDelete(removed),
    );
  });

  Future<void> _move(Set<String> ids) async {
    final project = await raise<String>(
      title: w.move,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in projects)
            BacklitListTile(
              title: Text(c.projectName(p.id)),
              onTap: () => Navigator.pop(ctx, p.id),
            ),
        ],
      ),
    );
    if (project != null && mounted) {
      await _act(ids, () => c.changeTasks(ids, project: project));
    }
  }
}
