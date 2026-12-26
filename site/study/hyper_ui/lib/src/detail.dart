part of '../stint_hyper.dart';

class _Editor extends StatefulWidget {
  const _Editor({
    super.key,
    required this.studio,
    required this.id,
    required this.pushed,
  });
  final _WorkspaceState studio;
  final String id;

  /// Whether it covers its list, with a way back, rather than stand beside it.
  final bool pushed;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  StintController get c => widget.studio.c;
  StintWords get w => c.words;
  late final title = TextEditingController(text: w.text(c.draft!.task.title));
  late final notes = TextEditingController(text: w.text(c.draft!.task.notes));

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> close() async {
    if (await widget.studio.mayLeave() && mounted) c.openTask(null);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      final d = c.draft;
      if (d == null || d.task.id != widget.id) return const SizedBox.shrink();
      return ListenableBuilder(
        listenable: d,
        builder: (ctx, _) => PopScope<Object?>(
          // A finger may take the page back; what is not saved asks first.
          canPop: !d.dirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) close();
          },
          child: _page(ctx, d),
        ),
      );
    },
  );

  Widget _page(BuildContext context, TaskDraft d) {
    final t = d.task;
    final comments = !d.isNew && c.taskView == TaskView.comments;
    final page = widget.studio.screen(
      title: d.isNew ? w.newTask : w.taskDetail,
      largeTitle: null,
      small: true,
      reading: true,
      pageKey: ValueKey('task-${t.id}'),
      leading: widget.pushed
          ? HyperIconButton.plain(
              icon: const HyperIcon(HyperIcons.back, weight: 2),
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .backButtonTooltip,
              onPressed: close,
            )
          : null,
      actions: [
        if (!d.isNew)
          HyperMenu(
            semanticLabel: w.actions,
            entries: [
              HyperMenuEntry(
                label: t.done ? w.reopen : w.complete,
                onPressed: () => d.edit(t.copyWith(done: !t.done)),
              ),
              HyperMenuEntry(
                label: w.delete,
                isDestructiveAction: true,
                onPressed: () {
                  c.openTask(null);
                  widget.studio.deleteTask(d.original);
                },
              ),
            ],
            builder: (_, anchor) => HyperIconButton.plain(
              icon: const HyperIcon(HyperIcons.more),
              semanticLabel: w.actions,
              onPressed: anchor.toggle,
            ),
          ),
        HyperButton.primary(
          size: HyperButtonSize.small,
          onPressed: d.dirty ? widget.studio.save : null,
          child: Text(w.save),
        ),
      ],
      slivers: (width) => [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              if (!d.isNew) ...[
                HyperTabBar(
                  semanticLabel: w.taskDetail,
                  expand: true,
                  tabs: [
                    HyperTab(label: w.details),
                    HyperTab(
                      label: w.comments,
                      badge: c.unread(t.id) == 0
                          ? null
                          : w.number(c.unread(t.id)),
                    ),
                  ],
                  selectedIndex: c.taskView.index,
                  onChanged: (i) => c.showTask(TaskView.values[i]),
                ),
                const SizedBox(height: _gap),
              ],
              if (comments) _comments() else _form(d),
            ],
          ),
        ),
      ],
    );
    if (!comments) return page;
    final pad = MediaQuery.paddingOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: page),
        RawToasterKeepClear(
          child: LayoutBuilder(
            builder: (context, box) {
              final side =
                  (box.maxWidth - widget.studio.column(box.maxWidth)) / 2;
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  side,
                  8,
                  side,
                  math.min(
                        pad.bottom,
                        MediaQuery.viewPaddingOf(context).bottom,
                      ) +
                      12,
                ),
                child: _writeComment(),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _writeComment() => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (_, text, send) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 10,
      children: [
        Expanded(
          child: HyperTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        HyperIconButton.primary(
          icon: const HyperIcon(HyperIcons.arrowUp, weight: 2.2),
          semanticLabel: w.send,
          onPressed: send,
        ),
      ],
    ),
  );

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) return _Empty(title: w.noComments);
    final type = HyperTheme.of(context).textTheme;
    return HyperCard(
      child: TaskThread(
        model: c,
        task: widget.id,
        gaps: (run: 4, turn: 18, day: 24),
        day: (_, name) => Text(name, style: type.secondary),
        bubble: (_, item) {
          final person = c.personName(item.comment.person);
          // Comments one after another by one person stand under one name.
          final opens = switch (item.position) {
            RawChatRunPosition.first || RawChatRunPosition.single => true,
            _ => false,
          };
          return MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                SizedBox(
                  width: 36,
                  child: opens
                      ? widget.studio.face(item.comment.person, size: 36)
                      : null,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (opens)
                        Text.rich(
                          TextSpan(
                            text: person,
                            style: type.control,
                            children: [
                              TextSpan(
                                text: '  ${_clock(item.comment.at)}',
                                style: type.secondary,
                              ),
                            ],
                          ),
                        ),
                      Text(w.text(item.comment.text), style: type.reading),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _clock(DateTime at) => w.clock(at.hour * 60 + at.minute);

  Widget _form(TaskDraft d) {
    final theme = HyperTheme.of(context);
    final t = d.task;
    final errors = d.submitted ? d.errors(w) : const <String, String>{};
    final now = c.repository.now();
    final fields = <Widget>[
      HyperTextField(
        labelText: w.title,
        controller: title,
        errorText: errors['title'],
        onChanged: (v) => d.title(v, w.language),
      ),
      HyperTextField(
        labelText: w.notes,
        controller: notes,
        minLines: 3,
        maxLines: 7,
        onChanged: (v) => d.notes(v, w.language),
      ),
      HyperListGroup(
        children: [
          _Choice(
            name: w.project,
            value: c.projectName(t.project),
            entries: [
              for (final p in projects)
                HyperMenuEntry(
                  label: c.projectName(p.id),
                  checked: p.id == t.project,
                  onPressed: () => d.edit(t.copyWith(project: p.id)),
                ),
            ],
          ),
          _Choice(
            name: w.assignee,
            value: t.assignee.isEmpty
                ? w.selectPerson
                : c.personName(t.assignee),
            error: errors['assignee'],
            entries: [
              for (final p in team)
                HyperMenuEntry(
                  label: c.personName(p.id),
                  checked: p.id == t.assignee,
                  onPressed: () => d.edit(t.copyWith(assignee: p.id)),
                ),
            ],
          ),
          _Choice(
            name: w.due,
            value: w.dueDate(t.due),
            entries: [
              for (var i = 0; i < 7; i++)
                HyperMenuEntry(
                  label:
                      '${w.weekday(addDays(studyToday, i))}${w.dot}${w.shortDate(addDays(studyToday, i))}',
                  checked: t.due == addDays(studyToday, i),
                  onPressed: () => d.setDue(addDays(studyToday, i)),
                ),
            ],
          ),
          _Switch(
            title: w.reminder,
            under: t.reminder ? w.clock(t.reminderMinute) : null,
            value: t.reminder,
            onChanged: (on) => d.edit(t.copyWith(reminder: on)),
          ),
        ],
      ),
      HyperCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 12,
              children: [
                Flexible(
                  child: Text(w.estimate, style: theme.textTheme.bodyStrong),
                ),
                Text(w.duration(t.estimate), style: theme.textTheme.secondary),
              ],
            ),
            HyperSlider(
              value: t.estimate.toDouble().clamp(15, 480),
              min: 15,
              max: 480,
              divisions: 31,
              label: w.duration(t.estimate),
              semanticLabel: w.estimate,
              onChanged: (n) => d.edit(t.copyWith(estimate: n.round())),
            ),
          ],
        ),
      ),
      HyperField(
        labelText: w.priority,
        mergeSemantics: false,
        child: HyperSegmentedButton<Priority>(
          semanticLabel: w.priority,
          expanded: true,
          value: t.priority,
          segments: [
            for (final p in Priority.values)
              HyperSegment(value: p, label: w.priorityName(p)),
          ],
          onChanged: (p) => d.edit(t.copyWith(priority: p)),
        ),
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
                selected: t.labels.contains(l),
                onSelected: (_) => d.toggle(l),
              ),
          ],
        ),
      ),
      if (!d.isNew)
        HyperListGroup(
          children: [
            for (final (name, value) in [
              (
                w.timeTracked,
                c.trackedOn(t.id, now) == 0
                    ? w.noTimeYet
                    : w.duration(c.trackedOn(t.id, now)),
              ),
              (w.createdBy, c.personName(t.createdBy)),
              (w.created, w.stamp(t.created, now)),
              (w.lastEdited, w.stamp(t.edited, now)),
            ])
              HyperListTile(title: Text(name), trailing: Text(value)),
          ],
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: fields,
    );
  }
}

// A line of a form whose value is chosen from a menu.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.name,
    required this.value,
    required this.entries,
    this.error,
    this.leading,
  });
  final String name, value;
  final Widget? leading;
  final String? error;
  final List<HyperMenuEntry> entries;

  @override
  Widget build(BuildContext context) => HyperMenu(
    semanticLabel: name,
    entries: entries,
    builder: (context, anchor) => HyperListTile(
      leading: leading,
      title: Text(name),
      subtitle: error == null
          ? null
          : Text(
              error!,
              style: TextStyle(color: HyperTheme.of(context).colors.danger),
            ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Flexible(child: Text(value)),
          HyperIcon(
            HyperIcons.updown,
            size: 18,
            color: HyperTheme.of(context).colors.mark,
          ),
        ],
      ),
      onTap: anchor.toggle,
    ),
  );
}

// A line whose words press the switch at its end.
class _Switch extends StatelessWidget {
  const _Switch({
    required this.title,
    required this.value,
    required this.onChanged,
    this.under,
  });
  final String title;
  final String? under;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      toggled: value,
      child: HyperListTile(
        title: Text(title),
        subtitle: under == null ? null : Text(under!),
        trailing: ExcludeSemantics(
          child: ExcludeFocus(
            child: HyperSwitch(value: value, onChanged: onChanged),
          ),
        ),
        onTap: () => onChanged(!value),
      ),
    ),
  );
}
