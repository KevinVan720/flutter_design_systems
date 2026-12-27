part of '../stint_hyper_design.dart';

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
  TaskDraft get _draft => c.draftOf(widget.id)!;
  late final title = TextEditingController(text: w.text(_draft.task.title));
  late final notes = TextEditingController(text: w.text(_draft.task.notes));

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
          HyperWheelColumn(
            itemCount: 21,
            itemLabel: (i) => '${first + i}',
            semanticLabel: names.dateFieldYearLabel,
          ),
          HyperWheelColumn(
            itemCount: 12,
            itemLabel: (i) => names.formatShortMonth(DateTime(2026, i + 1)),
            semanticLabel: names.dateFieldMonthLabel,
          ),
          HyperWheelColumn(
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
        HyperWheelColumn(
          itemCount: 24,
          itemLabel: (i) => '$i'.padLeft(2, '0'),
          semanticLabel: names.timePickerHourLabel,
        ),
        HyperWheelColumn(
          itemCount: 60,
          itemLabel: (i) => '$i'.padLeft(2, '0'),
          semanticLabel: names.timePickerMinuteLabel,
        ),
      ],
    );
    if (to == null || !mounted) return;
    d.edit(d.task.copyWith(reminderMinute: to[0] * 60 + to[1]));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      // The page that moves away still shows the task just closed.
      final d = c.draftOf(widget.id);
      if (d == null) return const SizedBox.shrink();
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

  // On a phone one word leaves the title its place in the middle.
  String get _save => switch (w.language) {
    StintLanguage.en => 'Save',
    StintLanguage.ar => 'حفظ',
    StintLanguage.zh => '保存',
    StintLanguage.es => 'Guardar',
  };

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
                  widget.studio.deleteTasks({d.original.id});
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
          semanticLabel: w.save,
          child: Text(widget.studio.wide ? w.save : _save),
        ),
      ],
      slivers: (width) => [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              if (!d.isNew && widget.studio.wide) ...[
                HyperBreadcrumb(
                  semanticLabel: w.breadcrumb,
                  crumbs: [
                    HyperCrumb(label: w.projects, onPressed: up),
                    HyperCrumb(
                      label: c.projectName(d.original.project),
                      onPressed: () => up(d.original.project),
                    ),
                    HyperCrumb(label: w.text(d.original.title)),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              if (!d.isNew) ...[
                StintFit(
                  names: [w.details, '${w.comments} 2'],
                  letters: 9,
                  child: HyperTabBar(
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
                ),
                const SizedBox(height: _gap),
              ],
              if (comments) _comments() else _form(d),
            ],
          ),
        ),
      ],
    );
    final pad = MediaQuery.paddingOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // In one place for both, so that the tabs stay the ones pressed.
        Expanded(child: page),
        if (comments)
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
    if (c.thread(widget.id).isEmpty) {
      return HyperStatusView(
        icon: HyperIcons.chatOutline,
        title: Text(w.noComments),
      );
    }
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
                  width: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 2)
                      .scale(36),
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
          HyperListTile(
            title: Text(w.due),
            trailing: Text(w.dueDate(t.due)),
            showArrow: true,
            onTap: () => _pickDue(d),
          ),
          _Switch(
            title: w.done,
            value: t.done,
            onChanged: (on) => d.edit(t.copyWith(done: on)),
          ),
          _Switch(
            title: w.reminder,
            value: t.reminder,
            onChanged: (on) => d.edit(t.copyWith(reminder: on)),
          ),
          if (t.reminder)
            HyperListTile(
              title: Text(w.reminderTime),
              trailing: Text(w.clock(t.reminderMinute)),
              showArrow: true,
              onTap: () => _pickReminder(d),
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
      if (!d.isNew) _attachments(d.original),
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

  /// The task's files and the place to add more: the button opens the
  /// device's chooser, and on the web files can be let go on it.
  Widget _attachments(Task t) {
    final files = c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        FileDropTarget(
          onDrop: (dropped) => c.attach(t.id, dropped),
          builder: (_, over) => HyperFileUpload(
            labelText: w.attachments,
            buttonLabel: w.addFiles,
            helperText: takesDroppedFiles && widget.studio.wide
                ? w.dropFiles
                : w.attachHelp,
            onPressed: () => c.addFiles(t.id),
            dragging: over,
          ),
        ),
        if (files.isNotEmpty)
          HyperListGroup(children: [for (final a in files) _file(a, shown)]),
      ],
    );
  }

  /// A file of the task: on its way, how far it has got and a button to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => HyperListTile(
    leading: ExcludeSemantics(
      child: SizedBox(
        width: 52,
        child: Stack(
          alignment: Alignment.center,
          children: [
            HyperMedia(
              aspectRatio: 4 / 3,
              placeholderIcon: a.kind == AttachmentKind.document
                  ? HyperIcons.document
                  : HyperIcons.picture,
              style: const HyperStyle(
                borderRadius: WidgetStatePropertyAll(
                  BorderRadius.all(Radius.circular(8)),
                ),
              ),
              child: a.picture == null
                  ? null
                  : Image(image: a.picture!, fit: BoxFit.cover),
            ),
            if (a.uploading) const HyperSpinner(),
          ],
        ),
      ),
    ),
    title: Text(w.fileTitle(a.name), semanticsLabel: w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    trailing: a.uploading
        ? HyperIconButton.plain(
            icon: const HyperIcon(HyperIcons.close),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    showArrow: !a.uploading,
    onTap: a.uploading
        ? null
        : () => showHyperDialog<void>(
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
    showHyperToast(
      widget.studio.notices.forDetail(context),
      Text(w.fileRemoved(w.text(a.name))),
      actionLabel: Text(w.undo),
      onAction: () => c.restoreAttachment(removed),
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
    builder: (context, anchor) => HyperListTile.choice(
      leading: leading,
      title: Text(name),
      subtitle: error == null
          ? null
          : Text(
              error!,
              style: TextStyle(color: HyperTheme.of(context).colors.danger),
            ),
      value: Text(value),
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
  });
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      toggled: value,
      child: HyperListTile(
        title: Text(title),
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
