part of '../stint_nothing.dart';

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
                return _panes(
                  sideBySide: sideBySide,
                  RawListDetail<String>(
                    sideBySide: sideBySide,
                    selectedItem: c.draft?.task.id,
                    onSelectedItemChanged: (id) {
                      if (id == null) c.openTask(null);
                    },
                    listWidth: _listWidth,
                    listBuilder: (_) => notices.list(
                      sideBySide: sideBySide,
                      child: _under != null && !sideBySide
                          ? today()
                          : _taskList(
                              wide: wide,
                              table: table,
                              sideBySide: sideBySide,
                            ),
                    ),
                    detailRouteBuilder: (builder) =>
                        NothingPageRoute<void>(builder: builder),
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
                        child: NothingStatusView(
                          picture: _Pictures.check,
                          title: Text(w.chooseTask),
                          message: Text(w.chooseTaskHelp),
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

  /// [wide]: a window that takes a table; [table]: the tasks show as one;
  /// [sideBySide]: the open task stands beside them.
  Widget _taskList({
    required bool wide,
    required bool table,
    required bool sideBySide,
  }) {
    final f = c.filters, result = c.visible;
    final noMatches = c.data.tasks.isNotEmpty && f.active;
    // The status has its own chips; the button counts the others.
    final filters = f.count - (f.status == TaskStatus.all ? 0 : 1);
    final rows = c.state == DataState.ready && result.isNotEmpty && !table
        ? _taskRows(result, marksOpen: sideBySide)
        : null;
    return screen(
      w.tasks,
      rows: rows,
      count: w.number(result.length),
      actions: [
        NothingIconButton(
          icon: NothingIcon(
            c.selecting ? NothingIcons.close : NothingIcons.checklist,
          ),
          semanticLabel: c.selecting ? w.stopSelecting : w.select,
          onPressed: c.toggleSelection,
        ),
        ?_addOnPage,
      ],
      (width) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: NothingSearchField(
                  controller: search,
                  hintText: w.titleOrId,
                  semanticLabel: w.search,
                  onChanged: (v) => c.filter((f) => f.search = v),
                ),
              ),
              _filterButton(wide: wide, count: filters),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: [
              RawChipGroup(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in TaskStatus.values)
                    NothingChip(
                      label: Text(w.statusName(status)),
                      selected: f.status == status,
                      onSelected: (_) => c.filter((f) => f.status = status),
                    ),
                ],
              ),
              if (wide)
                NothingSegmentedButton<TaskLayout>(
                  semanticLabel: w.view,
                  segments: [
                    for (final l in TaskLayout.values)
                      NothingSegment(value: l, label: w.layoutName(l)),
                  ],
                  value: c.taskLayout,
                  onChanged: show,
                ),
            ],
          ),
          if (c.selecting) ...[const SizedBox(height: 10), _selection()],
          const SizedBox(height: 12),
          if (rows == null)
            dataBody(
              () => table && result.isNotEmpty
                  ? _taskTable()
                  : NothingStatusView(
                      picture: noMatches ? _Pictures.search : _Pictures.check,
                      title: Text(noMatches ? w.noMatches : w.noTasks),
                      message: Text(noMatches ? w.searchHelp : w.allClear),
                      actions: [
                        if (noMatches)
                          NothingButton(onPressed: reset, child: Text(w.reset)),
                      ],
                    ),
            ),
        ],
      ),
    );
  }

  /// The tasks as a group of rows, those in view built. [marksOpen]: the row of
  /// the task that is open beside them is marked.
  Widget _taskRows(List<Task> tasks, {required bool marksOpen}) =>
      NothingSliverListGroup(
        itemCount: tasks.length,
        findChildIndexCallback: (key) {
          final at = tasks.indexWhere((t) => ValueKey(t.id) == key);
          return at < 0 ? null : at;
        },
        itemBuilder: (_, i) => KeyedSubtree(
          key: ValueKey(tasks[i].id),
          child: _taskRow(tasks[i], marksOpen: marksOpen),
        ),
      );

  /// How many tasks are picked, and what can be done with them.
  Widget _selection() => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 8,
    children: [
      Semantics(
        liveRegion: true,
        child: Text(
          w.selected(c.selected.length),
          style: theme.textTheme.label,
        ),
      ),
      NothingToolbar(
        semanticLabel: w.actions,
        children: [
          NothingButton.text(
            onPressed: c.selectResults,
            child: Text(w.selectAll),
          ),
          const NothingToolbarDivider(),
          for (final act in _acts(c.selected))
            NothingTooltip(
              message: act.label,
              child: NothingIconButton.plain(
                icon: NothingIcon(act.icon),
                semanticLabel: act.label,
                onPressed: c.selected.isEmpty ? null : act.run,
              ),
            ),
        ],
      ),
    ],
  );

  /// The tasks as a table: a press on a heading sorts, a row opens its task
  /// (or, while selecting, picks it), and the pages step under it.
  Widget _taskTable() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      NothingDataTable<Task>(
        controller: c.table,
        cellBuilder: (_, task, column) => Text(c.table.text(task, column)),
        flexOf: (column) => column.id == 'title' ? 3 : 2,
        selectable: c.selecting,
        onActivate: open,
      ),
      if (c.table.pageCount > 1)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: NothingPagination(
            semanticLabel: w.pages,
            page: c.table.page,
            count: c.table.pageCount,
            onChanged: c.table.goToPage,
          ),
        ),
    ],
  );

  /// The filters open under their button on a wide window, beside the list
  /// they change at once; on a phone in a sheet, applied together.
  Widget _filterButton({required bool wide, required int count}) {
    Widget button(VoidCallback onPressed) => NothingButton(
      onPressed: onPressed,
      child: Text(count == 0 ? w.filters : w.filtersKey(count)),
    );
    if (phone) return button(_filterSheet);
    return NothingPopover(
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
              child: NothingButton(onPressed: reset, child: Text(w.reset)),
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
      NothingSelect<TaskSort>(
        labelText: w.sort,
        value: f.sort,
        items: [
          for (final s in TaskSort.values)
            NothingSelectItem(value: s, label: w.sortName(s)),
        ],
        onChanged: (v) => change((f) => f.sort = v),
      ),
      NothingCheckboxGroup<String>(
        legendText: w.project,
        options: [for (final p in projects) p.id],
        labelOf: c.projectName,
        value: f.projects,
        onChanged: (v) => change((f) => f.projects = v),
      ),
      NothingTagInput<String>(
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
      NothingCheckboxGroup<Label>(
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
        NothingButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        NothingButton.primary(
          onPressed: () {
            c.filter((f) => f.take(draft));
            close();
          },
          child: Text(w.apply),
        ),
      ],
    );
  }

  Widget _taskRow(Task t, {required bool marksOpen}) {
    final ids = {t.id};
    final chosen = c.selecting
        ? c.selected.contains(t.id)
        : c.draft?.task.id == t.id;
    Widget row = NothingListTile(
      key: ValueKey('task-row-${t.id}'),
      // One width for either mark, so that the titles keep their edge.
      leading: SizedBox(
        width: 36,
        child: c.selecting
            ? Center(
                widthFactor: 1,
                heightFactor: 1,
                child: _RowBox(on: chosen),
              )
            : NothingAvatar(initials: _initials(c.personName(t.assignee))),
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
      selected: marksOpen && chosen && !c.selecting,
      style: const NothingStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.fromSTEB(16, 6, 6, 6),
        ),
      ),
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    if (c.selecting) {
      row = MergeSemantics(
        child: Semantics(checked: chosen, child: row),
      );
    }
    return NothingSwipeActions(
      endActions: [
        NothingSwipeAction(
          label: t.done ? w.reopen : w.complete,
          onPressed: () => _act(ids, () => c.changeTasks(ids, done: !t.done)),
        ),
        NothingSwipeAction(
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
  List<({NothingIconData icon, String label, VoidCallback run})> _acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        icon: NothingIcons.success,
        label: done ? w.reopen : w.complete,
        run: () => _act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      (icon: NothingIcons.folder, label: w.move, run: () => _move(ids)),
      (icon: NothingIcons.trash, label: w.delete, run: () => _remove(ids)),
    ];
  }

  Widget _more(Task t) => NothingMenu(
    semanticLabel: w.actions,
    entries: [
      for (final act in _acts({t.id})) ...[
        if (act.label == w.delete) const NothingMenuEntry.divider(),
        NothingMenuEntry(
          label: act.label,
          isDestructiveAction: act.label == w.delete,
          onPressed: act.run,
        ),
      ],
    ],
    builder: (_, anchor) => NothingIconButton.plain(
      icon: const NothingIcon(NothingIcons.more),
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
    showNothingToast(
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
            NothingListTile(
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
