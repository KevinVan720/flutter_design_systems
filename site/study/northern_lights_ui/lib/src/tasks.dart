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
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  sideBySide: sideBySide,
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 424,
                  listBuilder: (_) =>
                      notices.list(sideBySide: sideBySide, child: _taskList()),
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
                  emptyDetailBuilder: (_) => Center(
                    child: _Empty(
                      icon: AuroraIcons.check,
                      title: w.chooseTask,
                      message: w.chooseTaskHelp,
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

  Widget _taskList() {
    final f = c.filters, result = c.visible;
    return screen(
      w.tasks,
      count: w.number(result.length),
      actions: [
        if (phone)
          AuroraIconButton.primary(
            icon: const AuroraIcon(AuroraIcons.add),
            semanticLabel: w.newTask,
            onPressed: create,
          )
        else
          AuroraButton.primary(
            icon: const AuroraIcon(AuroraIcons.add),
            onPressed: create,
            child: Text(w.newTask),
          ),
      ],
      (width) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuroraTextField(
            controller: search,
            hintText: w.titleOrId,
            semanticLabel: w.search,
            leading: const AuroraIcon(AuroraIcons.search),
            onChanged: (v) => c.filter((f) => f.search = v),
          ),
          const SizedBox(height: 10),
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
          const SizedBox(height: 12),
          dataBody(
            () => result.isEmpty
                ? _Empty(
                    icon: AuroraIcons.search,
                    title: f.active ? w.noMatches : w.noTasks,
                    message: f.active ? w.searchHelp : w.allClear,
                    action: f.active
                        ? AuroraButton(onPressed: reset, child: Text(w.reset))
                        : null,
                  )
                : AuroraCard(
                    style: const AuroraStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.all(8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [for (final t in result) _taskRow(t)],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _taskRow(Task t) => AuroraListTile(
    key: ValueKey('task-row-${t.id}'),
    leading: AuroraAvatar(
      initials: _initials(c.personName(t.assignee)),
      size: 30,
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
    subtitle: Text(c.projectName(t.project)),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [Text(w.shortDate(t.due)), const SizedBox(width: 4), _more(t)],
    ),
    selected: c.draft?.task.id == t.id,
    style: const AuroraStyle(
      padding: WidgetStatePropertyAll(EdgeInsetsDirectional.only(start: 10)),
    ),
    onTap: () => open(t),
  );

  Widget _more(Task t) => AuroraMenu(
    semanticLabel: w.actions,
    entries: [
      AuroraMenuEntry(
        label: t.done ? w.reopen : w.complete,
        onPressed: () => _act(t, () => c.changeTasks([t.id], done: !t.done)),
      ),
      const AuroraMenuEntry.divider(),
      AuroraMenuEntry(
        label: w.delete,
        isDestructiveAction: true,
        onPressed: () => _act(t, () => _remove(t)),
      ),
    ],
    builder: (_, anchor) => AuroraIconButton.plain(
      icon: const AuroraIcon(AuroraIcons.more),
      semanticLabel: '${w.actions}${w.dot}${t.id}',
      onPressed: anchor.toggle,
    ),
  );

  Future<void> _act(Task t, VoidCallback change) async {
    if (t.id == c.draft?.task.id && !await mayLeave()) return;
    if (mounted) change();
  }

  void _remove(Task t) {
    final removed = c.deleteTasks({t.id});
    showAuroraToast(
      notices.forList(context),
      Text(w.deleted),
      actionLabel: Text(w.undo),
      onAction: () => c.undoDelete(removed),
    );
  }
}
