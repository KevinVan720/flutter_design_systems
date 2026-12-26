part of '../stint_one_design.dart';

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
                    child: _under != null && !sideBySide
                        ? today()
                        : _taskList(room: room, table: table),
                  ),
                  detailRouteBuilder: (builder) =>
                      OnePageRoute<void>(builder: builder),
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
                      child: OneStatusView(
                        icon: OneIcons.sheet,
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
    final selecting = c.selecting, seeking = _seeks;
    // The status has its own chips; the button counts the others.
    final filters = f.count - (f.status == TaskStatus.all ? 0 : 1);
    final list = screen(
      title: selecting
          ? w.selected(c.selected.length)
          : seeking
          ? w.search
          : w.tasks,
      pane: room && !selecting,
      small: selecting || seeking,
      subtitle: selecting ? null : w.openTaskCount(c.openTasks.length),
      // Beside a list of places the field is at the foot; over a phone's bar of
      // them it opens from the top.
      foot: selecting
          ? _selection()
          : !wide && !seeking
          ? null
          : OneSearchField(
              floats: true,
              autofocus: _asksSearch,
              controller: search,
              hintText: w.titleOrId,
              semanticLabel: w.search,
              onChanged: (v) => c.filter((f) => f.search = v),
            ),
      pageKey: PageStorageKey(seeking ? 'tasks-sought' : 'tasks'),
      leading: selecting
          ? OneIconButton.plain(
              icon: const OneIcon(OneIcons.close),
              semanticLabel: w.stopSelecting,
              onPressed: c.toggleSelection,
            )
          : seeking
          ? OneIconButton.plain(
              icon: const OneIcon(OneIcons.back, weight: 1.65),
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .backButtonTooltip,
              onPressed: _endSearch,
            )
          : null,
      actions: selecting
          ? [
              OneTooltip(
                message: w.selectAll,
                child: OneIconButton.plain(
                  icon: const OneIcon(OneIcons.checklist),
                  semanticLabel: w.selectAll,
                  onPressed: c.selectResults,
                ),
              ),
            ]
          : [
              if (!wide && !seeking)
                OneIconButton.plain(
                  icon: const OneIcon(OneIcons.search),
                  semanticLabel: w.search,
                  onPressed: () => _ask(true),
                ),
              if (room)
                OneIconButton.plain(
                  icon: const OneIcon(OneIcons.add),
                  semanticLabel: w.newTask,
                  onPressed: create,
                ),
              OneIconButton.plain(
                icon: filters == 0
                    ? const OneIcon(OneIcons.filter)
                    : OneBadge(
                        label: w.number(filters),
                        child: const OneIcon(OneIcons.filter),
                      ),
                semanticLabel: filters == 0 ? w.filters : w.filtersKey(filters),
                onPressed: _filterTasks,
              ),
              if (!seeking) _listMenu(room: room),
            ],
      slivers: (width) => [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RawChipGroup(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in TaskStatus.values)
                    OneChip(
                      label: Text(w.statusName(status)),
                      selected: f.status == status,
                      onSelected: (_) => c.filter((f) => f.status = status),
                    ),
                  for (final p in projects)
                    if (f.projects.contains(p.id))
                      OneChip(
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
              () => OneStatusView(
                icon: noMatches ? OneIcons.search : OneIcons.sheet,
                title: Text(noMatches ? w.noMatches : w.noTasks),
                message: Text(noMatches ? w.searchHelp : w.allClear),
                actions: [
                  if (noMatches)
                    OneButton(
                      size: OneButtonSize.medium,
                      onPressed: reset,
                      child: Text(w.reset),
                    ),
                ],
              ),
            ),
          )
        else if (table)
          SliverToBoxAdapter(child: _taskTable())
        else
          OneSliverListGroup(
            itemCount: result.length,
            findChildIndexCallback: (key) {
              final at = result.indexWhere(
                (t) => ValueKey('task-row-${t.id}') == key,
              );
              return at < 0 ? null : at;
            },
            itemBuilder: (_, i) =>
                _taskRow(result[i], end: w.shortDate(result[i].due)),
          ),
      ],
    );
    return PopScope<Object?>(
      canPop: !selecting && !seeking,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (c.selecting) {
          c.toggleSelection();
        } else if (_seeks) {
          _endSearch();
        }
      },
      child: Actions(
        actions: {
          if (selecting)
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (_) => c.toggleSelection(),
            ),
        },
        child: list,
      ),
    );
  }

  void _endSearch() {
    search.clear();
    _ask(false);
    c.filter((f) => f.search = '');
  }

  /// What can be done with the chosen tasks, in a bar where a phone's places
  /// stand.
  Widget _selection() => OneToolbar(
    isFloating: true,
    semanticLabel: w.actions,
    children: [
      for (final act in _acts(c.selected))
        OneTooltip(
          message: act.label,
          child: OneIconButton.plain(
            icon: OneIcon(act.icon),
            semanticLabel: act.label,
            onPressed: c.selected.isEmpty ? null : act.run,
            style: const OneStyle(
              minimumSize: WidgetStatePropertyAll(Size(72, 46)),
            ),
          ),
        ),
    ],
  );

  /// The order of the tasks, how they show, and the way to choose several.
  Widget _listMenu({required bool room}) => OneMenu(
    semanticLabel: w.view,
    entries: [
      OneMenuEntry(label: w.select, onPressed: c.toggleSelection),
      const OneMenuEntry.divider(),
      for (final s in TaskSort.values)
        OneMenuEntry(
          label: w.sortName(s),
          checked: c.filters.sort == s,
          onPressed: () => c.filter((f) => f.sort = s),
        ),
      if (room) ...[
        const OneMenuEntry.divider(),
        for (final layout in TaskLayout.values)
          OneMenuEntry(
            label: w.layoutName(layout),
            checked: c.taskLayout == layout,
            onPressed: () => show(layout),
          ),
      ],
    ],
    builder: (_, anchor) => OneIconButton.plain(
      icon: const OneIcon(OneIcons.more),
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
      OneDataTable<Task>(
        controller: c.table,
        cellBuilder: (_, task, column) => Text(c.table.text(task, column)),
        flexOf: (column) => column.id == 'title' ? 3 : 2,
        selectable: c.selecting,
        onActivate: open,
      ),
      if (c.table.pageCount > 1)
        Center(
          child: OnePagination(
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
              OneCheckboxGroup<String>(
                legendText: w.project,
                options: [for (final p in projects) p.id],
                labelOf: c.projectName,
                value: draft.projects,
                onChanged: (v) => change(() => draft.projects = v),
              ),
              OneTagInput<String>(
                labelText: w.assignee,
                hintText: w.anyone,
                options: [for (final p in team) p.id],
                displayStringForOption: c.personName,
                values: [
                  for (final p in team)
                    if (draft.assignees.contains(p.id)) p.id,
                ],
                onChanged: (v) => change(() => draft.assignees = v.toSet()),
              ),
              OneField(
                labelText: w.labels,
                mergeSemantics: false,
                child: RawChipGroup(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final l in Label.values)
                      OneChip(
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
  List<({OneIconData icon, String label, VoidCallback run})> _acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        icon: OneIcons.success,
        label: done ? w.reopen : w.complete,
        run: () => _act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      (icon: OneIcons.folderOutline, label: w.move, run: () => _move({...ids})),
      (icon: OneIcons.trash, label: w.delete, run: () => deleteTasks({...ids})),
    ];
  }

  Future<void> _act(Set<String> ids, VoidCallback change) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) change();
  }

  // The project to move the tasks to, from a sheet of actions.
  Future<void> _move(Set<String> ids) => showOneActionSheet(
    context: context,
    title: Text(w.move),
    actions: [
      for (final p in projects)
        OneSheetAction(
          c.projectName(p.id),
          onPressed: () => _act(ids, () => c.changeTasks(ids, project: p.id)),
        ),
    ],
  );

  Widget _taskRow(Task t, {required String end, bool plain = false}) {
    final colors = theme.colors;
    final runs = plain && c.data.timer?.taskId == t.id;
    final choosing = !plain && c.selecting;
    final chosen = c.selected.contains(t.id);
    final key = ValueKey('task-row-${t.id}');
    final row = OneListTile(
      key: plain ? key : null,
      leading: choosing
          ? null
          : OneCheckbox(
              value: t.done,
              semanticLabel: w.text(t.title),
              onChanged: (on) => c.changeTasks([t.id], done: on),
            ),
      title: Text(
        w.text(t.title),
        style: t.done
            ? TextStyle(
                color: colors.inkMuted,
                decoration: TextDecoration.lineThrough,
              )
            : null,
      ),
      // Large text gives the day a place under the name.
      value: runs ? Text([w.runningTimer, if (large) end].join(w.dot)) : null,
      subtitle: Text([c.projectName(t.project), if (large) end].join(w.dot)),
      trailing: choosing
          ? ExcludeSemantics(
              child: ExcludeFocus(
                child: IgnorePointer(
                  child: OneCheckbox(value: chosen, onChanged: (_) {}),
                ),
              ),
            )
          : large
          ? null
          : Text(end),
      // On a phone the task covers the list.
      selected: wide && !plain && !choosing && c.draft?.task.id == t.id,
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
    return OneSwipeActions(
      key: key,
      endActions: [
        OneSwipeAction(
          label: t.done ? w.reopen : w.complete,
          onPressed: () =>
              _act({t.id}, () => c.changeTasks([t.id], done: !t.done)),
        ),
        OneSwipeAction(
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
    showOneToast(
      notices.forList(context),
      Text(w.deleted(removed.length)),
      actionLabel: Text(w.undo),
      onAction: () => c.undoDelete(removed),
    );
  });
}
