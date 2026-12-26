part of '../stint_one_design.dart';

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

  /// Up from the task: to the projects, or to [project]'s page.
  Future<void> up([String? project]) async {
    if (!await widget.studio.mayLeave() || !mounted) return;
    project == null ? c.navigate(Place.projects) : c.showProject(project);
  }

  // The day the task is due, from three wheels.
  Future<void> _pickDue(TaskDraft d) async {
    const first = 2020;
    final due = d.task.due;
    // The wheels in the order the language writes a date.
    final order = switch (w.language) {
      StintLanguage.en => const [1, 2, 0],
      StintLanguage.zh => const [0, 1, 2],
      _ => const [2, 1, 0],
    };
    List<int> date(List<int> at) => [
      for (var part = 0; part < 3; part++) at[order.indexOf(part)],
    ];
    final names = RawWidgetsLocalizations.of(context);
    final to = await widget.studio.turnWheels(
      title: w.due,
      at: [
        for (final part in order)
          [due.year - first, due.month - 1, due.day - 1][part],
      ],
      columns: (at) {
        final [year, month, _] = date(at);
        final wheels = [
          OneWheelColumn(
            itemCount: 21,
            itemLabel: (i) => '${first + i}',
            semanticLabel: names.dateFieldYearLabel,
          ),
          OneWheelColumn(
            itemCount: 12,
            itemLabel: (i) => names.formatShortMonth(DateTime(2026, i + 1)),
            semanticLabel: names.dateFieldMonthLabel,
          ),
          OneWheelColumn(
            itemCount: DateTime(first + year, month + 2, 0).day,
            itemLabel: (i) => w.number(i + 1),
            semanticLabel: names.dateFieldDayLabel,
          ),
        ];
        return [for (final part in order) wheels[part]];
      },
    );
    if (to == null || !mounted) return;
    final [year, month, day] = date(to);
    d.setDue(DateTime(first + year, month + 1, day + 1));
  }

  // When the reminder comes, from an hour and a minute wheel.
  Future<void> _pickReminder(TaskDraft d) async {
    final names = RawWidgetsLocalizations.of(context);
    final to = await widget.studio.turnWheels(
      title: w.reminderTime,
      isLarge: true,
      at: [d.task.reminderMinute ~/ 60, d.task.reminderMinute % 60],
      columns: (_) => [
        OneWheelColumn(
          itemCount: 24,
          itemLabel: (i) => '$i'.padLeft(2, '0'),
          semanticLabel: names.timePickerHourLabel,
        ),
        OneWheelColumn(
          itemCount: 60,
          itemLabel: (i) => '$i'.padLeft(2, '0'),
          semanticLabel: names.timePickerMinuteLabel,
        ),
      ],
    );
    if (to == null || !mounted) return;
    d.edit(d.task.copyWith(reminderMinute: to[0] * 60 + to[1]));
  }

  // The page as it last was: closed, it is seen until it is out of the window.
  Widget? _last;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      final d = c.draft;
      final open = d != null && d.task.id == widget.id;
      if (open) {
        _last = ListenableBuilder(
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
      }
      final seen = open || widget.pushed && !widget.studio._leaves;
      return (seen ? _last : null) ?? const SizedBox.shrink();
    },
  );

  Widget _page(BuildContext context, TaskDraft d) {
    final t = d.task;
    final comments = !d.isNew && c.taskView == TaskView.comments;
    final page = widget.studio.screen(
      title: d.isNew ? w.newTask : w.taskDetail,
      small: true,
      reading: true,
      pageKey: ValueKey('task-${t.id}'),
      leading: widget.pushed
          ? OneIconButton.plain(
              icon: const OneIcon(OneIcons.back, weight: 2),
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .backButtonTooltip,
              onPressed: close,
            )
          : null,
      actions: [
        if (!d.isNew)
          OneMenu(
            semanticLabel: w.actions,
            entries: [
              OneMenuEntry(
                label: t.done ? w.reopen : w.complete,
                onPressed: () => d.edit(t.copyWith(done: !t.done)),
              ),
              OneMenuEntry(
                label: w.delete,
                isDestructiveAction: true,
                onPressed: () {
                  c.openTask(null);
                  widget.studio.deleteTasks({d.original.id});
                },
              ),
            ],
            builder: (_, anchor) => OneIconButton.plain(
              icon: const OneIcon(OneIcons.more),
              semanticLabel: w.actions,
              onPressed: anchor.toggle,
            ),
          ),
      ],
      foot: comments
          ? null
          : OneToolbar(
              isFloating: true,
              semanticLabel: w.actions,
              children: [
                OneButton.text(onPressed: close, child: Text(w.cancel)),
                const OneToolbarDivider(),
                OneButton.text(
                  onPressed: d.dirty ? widget.studio.save : null,
                  child: Text(w.save),
                ),
              ],
            ),
      slivers: (width) => [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              if (!d.isNew && widget.studio.wide) ...[
                OneBreadcrumb(
                  semanticLabel: w.breadcrumb,
                  crumbs: [
                    OneCrumb(label: w.projects, onPressed: up),
                    OneCrumb(
                      label: c.projectName(d.original.project),
                      onPressed: () => up(d.original.project),
                    ),
                    OneCrumb(label: w.text(d.original.title)),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              if (!d.isNew) ...[
                OneTabBar(
                  semanticLabel: w.taskDetail,
                  expand: true,
                  tabs: [
                    OneTab(label: w.details),
                    OneTab(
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
          child: OneTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        OneIconButton.primary(
          icon: const OneIcon(OneIcons.arrowUp, weight: 2.2),
          semanticLabel: w.send,
          onPressed: send,
        ),
      ],
    ),
  );

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return OneStatusView(
        icon: OneIcons.chatOutline,
        title: Text(w.noComments),
      );
    }
    final type = OneTheme.of(context).textTheme;
    return OneCard(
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
    final t = d.task;
    final errors = d.submitted ? d.errors(w) : const <String, String>{};
    final now = c.repository.now();
    final files = d.isNew ? const <Attachment>[] : c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    Widget icon(OneIconData icon) => OneIcon(icon);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 276 * widget.studio.em),
            child: OneSegmentedButton<Priority>(
              semanticLabel: w.priority,
              expanded: true,
              value: t.priority,
              segments: [
                for (final p in Priority.values)
                  OneSegment(value: p, label: w.priorityName(p)),
              ],
              onChanged: (p) => d.edit(t.copyWith(priority: p)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        OneListGroup(
          children: [
            OneListTile(
              title: OneTextField(
                controller: title,
                hintText: w.title,
                semanticLabel: w.title,
                errorText: errors['title'],
                style: const OneStyle(
                  textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 20)),
                ),
                onChanged: (v) => d.title(v, w.language),
              ),
              trailing: ExcludeSemantics(child: _ProjectDot(t.project)),
            ),
            OneListTile(
              leading: icon(OneIcons.calendar),
              title: Text(w.dueDate(t.due)),
              semanticLabel: '${w.due}, ${w.dueDate(t.due)}',
              onTap: () => _pickDue(d),
            ),
            _Choice.bare(
              leading: icon(OneIcons.folderOutline),
              name: w.project,
              value: c.projectName(t.project),
              entries: [
                for (final p in projects)
                  OneMenuEntry(
                    label: c.projectName(p.id),
                    checked: p.id == t.project,
                    onPressed: () => d.edit(t.copyWith(project: p.id)),
                  ),
              ],
            ),
            _Choice.bare(
              leading: icon(OneIcons.userOutline),
              name: w.assignee,
              value: t.assignee.isEmpty
                  ? w.selectPerson
                  : c.personName(t.assignee),
              error: errors['assignee'],
              entries: [
                for (final p in team)
                  OneMenuEntry(
                    label: c.personName(p.id),
                    checked: p.id == t.assignee,
                    onPressed: () => d.edit(t.copyWith(assignee: p.id)),
                  ),
              ],
            ),
            if (t.reminder)
              OneListTile(
                leading: icon(OneIcons.bellOutline),
                title: Text(w.reminder),
                value: Text(w.clock(t.reminderMinute)),
                split: true,
                trailing: OneSwitch(
                  value: true,
                  semanticLabel: w.reminder,
                  onChanged: (on) => d.edit(t.copyWith(reminder: on)),
                ),
                onTap: () => _pickReminder(d),
              )
            else
              _Switch(
                leading: icon(OneIcons.bellOutline),
                title: w.reminder,
                value: false,
                onChanged: (on) => d.edit(t.copyWith(reminder: on)),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OneListTile(
                  leading: icon(OneIcons.hourglass),
                  title: Text(w.estimate),
                  trailing: _Now(w.duration(t.estimate)),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(63, 0, 24, 18),
                  child: OneSlider(
                    value: t.estimate.toDouble().clamp(15, 480),
                    min: 15,
                    max: 480,
                    divisions: 31,
                    label: w.duration(t.estimate),
                    semanticLabel: w.estimate,
                    onChanged: (n) => d.edit(t.copyWith(estimate: n.round())),
                  ),
                ),
              ],
            ),
            OneListTile(
              leading: icon(OneIcons.note),
              title: OneTextField(
                controller: notes,
                hintText: w.notes,
                semanticLabel: w.notes,
                minLines: 3,
                maxLines: 7,
                onChanged: (v) => d.notes(v, w.language),
              ),
            ),
            if (!d.isNew)
              FileDropTarget(
                onDrop: (dropped) => c.attach(t.id, dropped),
                builder: (_, over) => OneListTile(
                  leading: icon(OneIcons.attach),
                  title: Text(w.addFiles),
                  selected: over,
                  onTap: () => c.addFiles(t.id),
                ),
              ),
            for (final a in files) _file(a, shown),
          ],
        ),
        OneSectionHeader(title: Text(w.labels)),
        RawChipGroup(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final l in Label.values)
              OneChip(
                label: Text(w.labelName(l)),
                selected: t.labels.contains(l),
                onSelected: (_) => d.toggle(l),
              ),
          ],
        ),
        if (!d.isNew) ...[
          const SizedBox(height: _gap),
          OneListGroup(
            footer: Text(
              w.metaLine([
                '${w.createdBy} ${c.personName(t.createdBy)}',
                w.stamp(t.created, now),
              ]),
            ),
            children: [
              OneListTile(
                title: Text(w.timeTracked),
                subtitle: Text(
                  c.trackedOn(t.id, now) == 0
                      ? w.noTimeYet
                      : w.duration(c.trackedOn(t.id, now)),
                ),
                trailing: _timerButton(t),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Starts the timer on [t], or stops it.
  Widget _timerButton(Task t) => c.data.timer?.taskId == t.id
      ? OneButton(
          size: OneButtonSize.small,
          onPressed: c.stopTimer,
          child: Text(w.stopTimer),
        )
      : OneButton(
          size: OneButtonSize.small,
          onPressed: t.done ? null : () => c.track(t.id),
          child: Text(w.startTimer),
        );

  /// A file of the task: on its way, how far it has got and a button to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => OneListTile(
    leading: ExcludeSemantics(
      child: SizedBox(
        width: 52,
        child: Stack(
          alignment: Alignment.center,
          children: [
            OneMedia(
              aspectRatio: 4 / 3,
              placeholderIcon: a.kind == AttachmentKind.document
                  ? OneIcons.document
                  : OneIcons.picture,
              style: const OneStyle(
                borderRadius: WidgetStatePropertyAll(
                  BorderRadius.all(Radius.circular(8)),
                ),
              ),
              child: a.picture == null
                  ? null
                  : Image(image: a.picture!, fit: BoxFit.cover),
            ),
            if (a.uploading) const OneSpinner(),
          ],
        ),
      ),
    ),
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    trailing: a.uploading
        ? OneIconButton.plain(
            icon: const OneIcon(OneIcons.close),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    onTap: a.uploading
        ? null
        : () => showOneDialog<void>(
            context: context,
            builder: (_) => _Viewer(
              c: c,
              files: shown,
              start: shown.indexOf(a),
              onRemove: _remove,
            ),
          ),
  );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showOneToast(
      widget.studio.notices.forDetail(context),
      Text(w.fileRemoved(w.text(a.name))),
      actionLabel: Text(w.undo),
      onAction: () => c.restoreAttachment(removed),
    );
  }
}

// The colour of a task's project.
class _ProjectDot extends StatelessWidget {
  const _ProjectDot(this.project);
  final String project;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      shape: const CircleBorder(),
      color: _projectColors[project] ?? const Color(0xFF3979FF),
    ),
    child: const SizedBox.square(dimension: 17),
  );
}

// A row whose value is chosen from a menu: its name with the value under it,
// or, [bare], the value alone after an icon.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.name,
    required this.value,
    required this.entries,
    this.leading,
  }) : bare = false,
       error = null;

  const _Choice.bare({
    required this.name,
    required this.value,
    required this.entries,
    required this.leading,
    this.error,
  }) : bare = true;

  final String name, value;
  final Widget? leading;
  final String? error;
  final bool bare;
  final List<OneMenuEntry> entries;

  @override
  Widget build(BuildContext context) => OneMenu(
    semanticLabel: name,
    entries: entries,
    builder: (context, anchor) => OneListTile(
      leading: leading,
      title: Text(bare ? value : name),
      value: bare ? null : Text(value),
      subtitle: error == null
          ? null
          : Text(
              error!,
              style: TextStyle(color: OneTheme.of(context).colors.danger),
            ),
      semanticLabel: [name, value, ?error].join(', '),
      onTap: anchor.toggle,
    ),
  );
}

// A row whose words press the switch at its end.
class _Switch extends StatelessWidget {
  const _Switch({
    required this.title,
    required this.value,
    required this.onChanged,
    this.leading,
  });
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      toggled: value,
      child: OneListTile(
        leading: leading,
        title: Text(title),
        trailing: ExcludeSemantics(
          child: ExcludeFocus(
            child: OneSwitch(value: value, onChanged: onChanged),
          ),
        ),
        onTap: () => onChanged(!value),
      ),
    ),
  );
}
