part of '../stint_northern_lights.dart';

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
                    child: _under != null && !sideBySide
                        ? today()
                        : _taskList(wide: wide, table: table),
                  ),
                  detailRouteBuilder: (builder) =>
                      AuroraPageRoute<void>(builder: builder),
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
                      child: AuroraStatusView(
                        icon: AuroraIcons.check,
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
      count: w.number(result.length),
      actions: [
        AuroraIconButton.plain(
          icon: AuroraIcon(
            c.selecting ? AuroraIcons.close : AuroraIcons.checklist,
          ),
          semanticLabel: c.selecting ? w.stopSelecting : w.select,
          onPressed: c.toggleSelection,
        ),
        if (phone)
          AuroraIconButton(
            icon: const AuroraIcon(AuroraIcons.add),
            semanticLabel: w.newTask,
            onPressed: create,
          )
        else
          AuroraButton(
            icon: const AuroraIcon(AuroraIcons.add),
            onPressed: create,
            child: Text(w.newTask),
          ),
      ],
      (width) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: AuroraSearchField(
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
                    AuroraChip(
                      label: Text(w.statusName(status)),
                      selected: f.status == status,
                      onSelected: (_) => c.filter((f) => f.status = status),
                    ),
                ],
              ),
              if (wide)
                AuroraSegmentedButton<TaskLayout>(
                  semanticLabel: w.view,
                  segments: [
                    for (final l in TaskLayout.values)
                      AuroraSegment(value: l, label: w.layoutName(l)),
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
                  : AuroraStatusView(
                      icon: noMatches ? AuroraIcons.search : AuroraIcons.check,
                      title: Text(noMatches ? w.noMatches : w.noTasks),
                      message: Text(noMatches ? w.searchHelp : w.allClear),
                      actions: [
                        if (noMatches)
                          AuroraButton(onPressed: reset, child: Text(w.reset)),
                      ],
                    ),
            ),
        ],
      ),
    );
  }

  /// The tasks on one panel, those in view built.
  Widget _taskRows(List<Task> tasks) => DecoratedSliver(
    decoration: BoxDecoration(
      color: theme.colors.panel,
      borderRadius: BorderRadius.circular(20),
    ),
    sliver: SliverPadding(
      padding: const EdgeInsets.all(8),
      sliver: SliverList.builder(
        itemCount: tasks.length,
        findChildIndexCallback: (key) {
          final at = tasks.indexWhere((t) => ValueKey(t.id) == key);
          return at < 0 ? null : at;
        },
        itemBuilder: (_, i) =>
            KeyedSubtree(key: ValueKey(tasks[i].id), child: _taskRow(tasks[i])),
      ),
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
          style: theme.textTheme.bodyStrong,
        ),
      ),
      AuroraToolbar(
        semanticLabel: w.actions,
        children: [
          AuroraButton.text(
            onPressed: c.selectResults,
            child: Text(w.selectAll),
          ),
          const AuroraToolbarDivider(),
          for (final act in _acts(c.selected))
            AuroraTooltip(
              message: act.label,
              child: AuroraIconButton.plain(
                icon: AuroraIcon(act.icon),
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
      AuroraDataTable<Task>(
        controller: c.table,
        cellBuilder: (_, task, column) => Text(c.table.text(task, column)),
        flexOf: (column) => column.id == 'title' ? 3 : 2,
        selectable: c.selecting,
        onActivate: open,
      ),
      if (c.table.pageCount > 1)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AuroraPagination(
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
    Widget button(VoidCallback onPressed) => AuroraButton(
      style: _besideField(context),
      onPressed: onPressed,
      child: Text(count == 0 ? w.filters : w.filtersKey(count)),
    );
    if (phone) return button(_filterSheet);
    return AuroraPopover(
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
              child: AuroraButton(onPressed: reset, child: Text(w.reset)),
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
      AuroraSelect<TaskSort>(
        labelText: w.sort,
        value: f.sort,
        items: [
          for (final s in TaskSort.values)
            AuroraSelectItem(value: s, label: w.sortName(s)),
        ],
        onChanged: (v) => change((f) => f.sort = v),
      ),
      AuroraCheckboxGroup<String>(
        legendText: w.project,
        options: [for (final p in projects) p.id],
        labelOf: c.projectName,
        value: f.projects,
        onChanged: (v) => change((f) => f.projects = v),
      ),
      AuroraTagInput<String>(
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
      AuroraCheckboxGroup<Label>(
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
        AuroraButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        AuroraButton.primary(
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
    Widget row = AuroraListTile(
      key: ValueKey('task-row-${t.id}'),
      // One width for either mark, so that the titles keep their edge.
      leading: SizedBox(
        width: 30,
        child: c.selecting
            ? Center(
                widthFactor: 1,
                heightFactor: 1,
                child: _RowBox(on: chosen),
              )
            : AuroraAvatar(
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
      style: const AuroraStyle(
        padding: WidgetStatePropertyAll(EdgeInsetsDirectional.only(start: 10)),
      ),
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    if (c.selecting) {
      row = MergeSemantics(
        child: Semantics(checked: chosen, child: row),
      );
    }
    return AuroraSwipeActions(
      endActions: [
        AuroraSwipeAction(
          label: t.done ? w.reopen : w.complete,
          onPressed: () => _act(ids, () => c.changeTasks(ids, done: !t.done)),
        ),
        AuroraSwipeAction(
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
  List<({AuroraIconData icon, String label, VoidCallback run})> _acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        icon: AuroraIcons.success,
        label: done ? w.reopen : w.complete,
        run: () => _act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      (icon: AuroraIcons.folder, label: w.move, run: () => _move(ids)),
      (icon: AuroraIcons.trash, label: w.delete, run: () => _remove(ids)),
    ];
  }

  Widget _more(Task t) => AuroraMenu(
    semanticLabel: w.actions,
    entries: [
      for (final act in _acts({t.id})) ...[
        if (act.label == w.delete) const AuroraMenuEntry.divider(),
        AuroraMenuEntry(
          label: act.label,
          isDestructiveAction: act.label == w.delete,
          onPressed: act.run,
        ),
      ],
    ],
    builder: (_, anchor) => AuroraIconButton.plain(
      icon: const AuroraIcon(AuroraIcons.more),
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
    showAuroraToast(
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
            AuroraListTile(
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
