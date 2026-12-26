part of '../stint_hyper.dart';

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
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  sideBySide: sideBySide,
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: math.min(420, panes.maxWidth * 0.42),
                  listBuilder: (_) => notices.list(
                    sideBySide: sideBySide,
                    child: _under != null && !sideBySide
                        ? today()
                        : _taskList(pane: sideBySide),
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
                      child: _Empty(
                        title: w.chooseTask,
                        message: w.chooseTaskHelp,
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

  Widget _taskList({required bool pane}) {
    final f = c.filters, result = c.visible;
    final ready = c.state == DataState.ready;
    final noMatches = c.data.tasks.isNotEmpty && f.active;
    return screen(
      title: w.tasks,
      pane: pane,
      pageKey: const PageStorageKey('tasks'),
      actions: [
        if (pane)
          HyperIconButton.plain(
            icon: const HyperIcon(HyperIcons.add),
            semanticLabel: w.newTask,
            onPressed: create,
          ),
        HyperMenu(
          semanticLabel: w.sort,
          entries: [
            for (final s in TaskSort.values)
              HyperMenuEntry(
                label: w.sortName(s),
                checked: f.sort == s,
                onPressed: () => c.filter((f) => f.sort = s),
              ),
          ],
          builder: (_, anchor) => HyperIconButton.plain(
            icon: const HyperIcon(HyperIcons.sort),
            semanticLabel: w.sort,
            onPressed: anchor.toggle,
          ),
        ),
      ],
      slivers: (width) => [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HyperSearchField(
                controller: search,
                hintText: w.titleOrId,
                semanticLabel: w.search,
                showCancel: !pane,
                onChanged: (v) => c.filter((f) => f.search = v),
              ),
              const SizedBox(height: 12),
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
              () => _Empty(
                title: noMatches ? w.noMatches : w.noTasks,
                message: noMatches ? w.searchHelp : w.allClear,
                action: noMatches
                    ? HyperButton(
                        size: HyperButtonSize.medium,
                        onPressed: reset,
                        child: Text(w.reset),
                      )
                    : null,
              ),
            ),
          )
        else
          HyperSliverListGroup(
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
  }

  Widget _taskRow(Task t, {required String end, bool plain = false}) {
    final colors = theme.colors;
    final runs = plain && c.data.timer?.taskId == t.id;
    return HyperListTile(
      key: ValueKey('task-row-${t.id}'),
      leading: HyperCheckbox(
        value: t.done,
        semanticLabel: w.text(t.title),
        onChanged: (on) => c.changeTasks([t.id], done: on),
      ),
      title: Text(
        w.text(t.title),
        style: t.done ? TextStyle(color: colors.inkFaint) : null,
      ),
      // Large text gives the day a place under the name.
      subtitle: Text(
        [
          c.projectName(t.project),
          if (runs) w.runningTimer,
          if (large) end,
        ].join(w.dot),
      ),
      trailing: large ? null : Text(end),
      selected: !plain && c.draft?.task.id == t.id,
      onTap: () => open(t),
    );
  }

  Future<void> deleteTask(Task t) async {
    final removed = c.deleteTasks({t.id});
    showHyperToast(
      notices.forList(context),
      Text(w.deleted(1)),
      actionLabel: Text(w.undo),
      onAction: () => c.undoDelete(removed),
    );
  }
}
