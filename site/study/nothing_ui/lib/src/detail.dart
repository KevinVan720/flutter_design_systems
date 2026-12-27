part of '../stint_nothing.dart';

class _Editor extends StatefulWidget {
  const _Editor({super.key, required this.studio, required this.id});
  final _WorkspaceState studio;
  final String id;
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

  // What stood here last: a page that leaves keeps it, though its task is put
  // away.
  Widget? _last;

  // Whether the task lies over the list as a page of its own.
  bool get _pushed => !(ModalRoute.of(context)?.isFirst ?? true);

  Future<void> close() async {
    if (!await widget.studio.mayLeave() || !mounted) return;
    // A page goes back the way it came, and the list hears of it.
    _pushed ? Navigator.pop(context) : c.openTask(null);
  }

  /// Up from the task: to the projects, or to [project]'s page.
  Future<void> up([String? project]) async {
    if (!await widget.studio.mayLeave() || !mounted) return;
    project == null ? c.navigate(Place.projects) : c.showProject(project);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      final d = c.draft;
      final here = d != null && d.task.id == widget.id;
      if (here) {
        _last = ListenableBuilder(
          listenable: d,
          builder: (ctx, _) => PopScope<Object?>(
            canPop: _pushed && !d.dirty,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: LayoutBuilder(builder: (ctx, box) => _page(ctx, d, box)),
          ),
        );
      }
      return IgnorePointer(
        ignoring: !here,
        child: _last ?? const SizedBox.shrink(),
      );
    },
  );

  Widget _page(BuildContext context, TaskDraft d, BoxConstraints box) {
    final theme = NothingTheme.of(context);
    final phone = widget.studio.phone;
    final width = widget.studio.column(box.maxWidth);
    final side = (box.maxWidth - width) / 2;
    final pad = MediaQuery.paddingOf(context);
    // The foot stands on the screen's own edge from the start, not on the bar
    // that goes away under it.
    final foot = math.min(pad.bottom, MediaQuery.viewPaddingOf(context).bottom);
    final t = d.task;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              side,
              pad.top + (phone ? 12 : 18),
              side,
              24,
            ),
            children: [
              _PageHead(
                // On a phone the task's own name stands large under it.
                title: d.isNew
                    ? w.newTask
                    : phone
                    ? null
                    : w.taskDetail,
                pushed: phone,
                onClose: close,
                end: d.isNew
                    ? null
                    : Text(t.id, style: theme.textTheme.secondary),
              ),
              if (!d.isNew && !phone) ...[
                const SizedBox(height: 6),
                NothingBreadcrumb(
                  semanticLabel: w.breadcrumb,
                  crumbs: [
                    NothingCrumb(label: w.projects, onPressed: up),
                    NothingCrumb(
                      label: c.projectName(d.original.project),
                      onPressed: () => up(d.original.project),
                    ),
                    NothingCrumb(label: w.text(d.original.title)),
                  ],
                ),
              ],
              if (!d.isNew) ...[
                Padding(
                  padding: EdgeInsets.fromLTRB(4, phone ? 10 : 4, 4, 14),
                  child: Semantics(
                    header: true,
                    child: Text(
                      w.text(d.original.title),
                      style: theme.textTheme.headline,
                    ),
                  ),
                ),
                NothingTabBar(
                  semanticLabel: w.taskDetail,
                  tabs: [
                    NothingTab(label: w.details),
                    NothingTab(
                      label: w.comments,
                      badge: c.unread(t.id) == 0
                          ? null
                          : w.number(c.unread(t.id)),
                    ),
                  ],
                  selectedIndex: c.taskView.index,
                  onChanged: (i) => c.showTask(TaskView.values[i]),
                ),
                const SizedBox(height: 16),
              ],
              if (!d.isNew && c.taskView == TaskView.comments)
                _comments(theme)
              else
                _form(theme, d, width),
            ],
          ),
        ),
        // A toast stands above the foot, not on its buttons.
        RawToasterKeepClear(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(side, 12, side, foot + 16),
                child: d.isNew || c.taskView == TaskView.details
                    ? StintPair(
                        first: NothingButton(
                          wide: true,
                          onPressed: close,
                          child: Text(w.cancel),
                        ),
                        second: NothingTooltip(
                          message: stintShortcut(
                            context,
                            LogicalKeyboardKey.keyS,
                          ),
                          child: NothingButton.primary(
                            wide: true,
                            onPressed: d.dirty ? widget.studio.save : null,
                            child: Text(w.save),
                          ),
                        ),
                        spacing: 12,
                        runSpacing: 8,
                      )
                    : _writeComment(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _writeComment() => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (_, text, send) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        Expanded(
          child: NothingTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        _ByField(NothingButton.primary(onPressed: send, child: Text(w.send))),
      ],
    ),
  );

  Widget _comments(NothingThemeData theme) {
    if (c.thread(widget.id).isEmpty) {
      return NothingStatusView(
        picture: _Pictures.chat,
        title: Text(w.noComments),
      );
    }
    final type = theme.textTheme;
    return TaskThread(
      model: c,
      task: widget.id,
      gaps: (run: 6, turn: 18, day: 28),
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
                width: 32,
                child: opens
                    ? NothingAvatar(initials: _initials(person), size: 32)
                    : null,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (opens) ...[
                      Text.rich(
                        TextSpan(
                          text: person,
                          style: type.label,
                          children: [
                            TextSpan(
                              text: '  ${_clock(item.comment.at)}',
                              style: type.secondary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(w.text(item.comment.text), style: type.reading),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _clock(DateTime at) => w.clock(at.hour * 60 + at.minute);

  Widget _form(NothingThemeData theme, TaskDraft d, double width) {
    final t = d.task;
    final errors = d.submitted ? d.errors(w) : const <String, String>{};
    final type = theme.textTheme;
    Widget cell(List<Widget> children) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: children,
      ),
    );
    Widget named(String name, Widget control, {String? error, String? aside}) =>
        cell([
          NothingField(
            labelText: aside == null ? name : '$name${w.dot}$aside',
            errorText: error,
            mergeSemantics: false,
            child: control,
          ),
        ]);
    final fields = <Widget>[
      _Section(
        title: w.details,
        rows: [
          cell([
            NothingTextField(
              labelText: w.title,
              controller: title,
              errorText: errors['title'],
              onChanged: (v) => d.title(v, w.language),
            ),
            NothingTextField(
              labelText: w.notes,
              controller: notes,
              minLines: 3,
              maxLines: 7,
              onChanged: (v) => d.notes(v, w.language),
            ),
          ]),
          _Choice(
            icon: NothingIcons.folder,
            title: w.project,
            value: t.project.isEmpty ? null : c.projectName(t.project),
            error: errors['project'],
            entries: [
              for (final p in projects)
                (c.projectName(p.id), () => d.edit(t.copyWith(project: p.id))),
            ],
          ),
          _Choice(
            icon: NothingIcons.user,
            title: w.assignee,
            value: t.assignee.isEmpty ? null : c.personName(t.assignee),
            hint: w.selectPerson,
            error: errors['assignee'],
            entries: [
              for (final p in team)
                (c.personName(p.id), () => d.edit(t.copyWith(assignee: p.id))),
            ],
          ),
          NothingListTile(
            leading: const NothingIcon(NothingIcons.calendar),
            title: Text(w.due),
            subtitle: Text(
              errors['due'] ?? w.dueDate(t.due),
              style: errors['due'] == null
                  ? null
                  : TextStyle(color: theme.colors.danger),
            ),
            trailing: const NothingIcon(NothingIcons.chevronEnd),
            onTap: () => _pickDue(d),
          ),
        ],
      ),
      _Section(
        title: w.estimateHeading,
        rows: [
          named(
            w.estimate,
            aside: w.duration(t.estimate),
            error: errors['estimate'],
            NothingSlider.steps(
              value: (t.estimate / 30).clamp(0, 16),
              max: 16,
              divisions: 16,
              label: w.duration(t.estimate),
              semanticLabel: w.estimate,
              onChanged: (n) =>
                  d.edit(t.copyWith(estimate: math.max(15, n.round() * 30))),
            ),
          ),
          named(
            w.priority,
            NothingSegmentedButton<Priority>(
              semanticLabel: w.priority,
              expanded: true,
              value: t.priority,
              segments: [
                for (final p in Priority.values)
                  NothingSegment(value: p, label: w.priorityName(p)),
              ],
              onChanged: (p) => d.edit(t.copyWith(priority: p)),
            ),
          ),
          named(
            w.labels,
            RawChipGroup(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final l in Label.values)
                  NothingChip(
                    label: Text(w.labelName(l)),
                    selected: t.labels.contains(l),
                    onSelected: (_) => d.toggle(l),
                  ),
              ],
            ),
          ),
        ],
      ),
      _Section(
        title: w.status,
        rows: [
          _Line(
            title: w.done,
            onTap: () => d.edit(t.copyWith(done: !t.done)),
            checked: t.done,
            end: NothingCheckbox(value: t.done, onChanged: (_) {}),
          ),
          NothingListTile.toggle(
            title: Text(w.reminder),
            value: t.reminder,
            onChanged: (on) => d.edit(t.copyWith(reminder: on)),
          ),
          if (t.reminder)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: RawBesideOrUnder(
                spacing: 12,
                underSpacing: 6,
                end: SizedBox(
                  width: (_touch(context) ? 176 : 146) + 16 * widget.studio.em,
                  child: NothingTimeField(
                    semanticLabel: w.reminderTime,
                    value: NothingTimeOfDay(
                      hour: t.reminderMinute ~/ 60,
                      minute: t.reminderMinute % 60,
                    ),
                    onChanged: (v) {
                      if (v == null) return;
                      d.edit(
                        d.task.copyWith(reminderMinute: v.hour * 60 + v.minute),
                      );
                    },
                  ),
                ),
                child: Text(w.reminderTime, style: type.body),
              ),
            ),
        ],
      ),
      if (!d.isNew) ...[_attachments(d.original), _facts(d.original)],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, field) in fields.indexed) ...[
          if (i > 0) const SizedBox(height: _gap),
          field,
        ],
      ],
    );
  }

  /// Its last day, from a calendar.
  Future<void> _pickDue(TaskDraft d) async {
    final day = await showNothingDatePicker(
      context: context,
      semanticLabel: w.due,
      initialDate: d.task.due,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040, 12, 31),
      currentDate: studyToday,
    );
    if (day != null) d.setDue(day);
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return NothingCard(
      child: NothingDescriptionList(
        items: [
          for (final (name, value) in [
            (w.createdBy, c.personName(t.createdBy)),
            (w.created, w.stamp(t.created, now)),
            (w.lastEdited, w.stamp(t.edited, now)),
            (w.timeTracked, tracked == 0 ? w.noTimeYet : w.duration(tracked)),
          ])
            NothingDescription(term: Text(name), details: Text(value)),
        ],
      ),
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
          builder: (_, over) => NothingFileUpload(
            labelText: w.attachments,
            buttonLabel: w.addFiles,
            helperText: takesDroppedFiles && !widget.studio.phone
                ? w.dropFiles
                : w.attachHelp,
            onPressed: () => c.addFiles(t.id),
            dragging: over,
          ),
        ),
        if (files.isNotEmpty)
          NothingListGroup(children: [for (final a in files) _file(a, shown)]),
      ],
    );
  }

  /// A file of the task: on its way, how far it has got and a button to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => NothingListTile(
    leading: ExcludeSemantics(
      child: SizedBox(
        width: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            NothingMedia(
              aspectRatio: 4 / 3,
              placeholderIcon: a.kind == AttachmentKind.document
                  ? NothingIcons.attach
                  : NothingIcons.picture,
              child: a.picture == null
                  ? null
                  : Image(image: a.picture!, fit: BoxFit.cover),
            ),
            if (a.uploading) const NothingSpinner(),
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
        ? NothingIconButton.plain(
            icon: const NothingIcon(NothingIcons.close),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    onTap: a.uploading
        ? null
        : () => showNothingDialog<void>(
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
    showNothingToast(
      widget.studio.notices.forDetail(context),
      Text(w.fileRemoved(w.text(a.name))),
      actionLabel: Text(w.undo),
      onAction: () => c.restoreAttachment(removed),
    );
  }
}

// A line of a form whose words press the control at its end.
class _Line extends StatelessWidget {
  const _Line({
    required this.title,
    required this.onTap,
    required this.end,
    this.checked,
  });
  final String title;
  final VoidCallback onTap;
  final Widget end;
  final bool? checked;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      checked: checked,
      child: NothingListTile(
        title: Text(title),
        trailing: _Shown(child: end),
        onTap: onTap,
      ),
    ),
  );
}

// A row that opens a menu: what it is for, and the choice under it.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.icon,
    required this.title,
    required this.value,
    this.hint,
    this.error,
    required this.entries,
  });
  final NothingIconData icon;
  final String title;
  final String? value, hint, error;
  final List<(String, VoidCallback)> entries;

  @override
  Widget build(BuildContext context) => NothingMenu(
    semanticLabel: title,
    entries: [
      for (final (label, choose) in entries)
        NothingMenuEntry(
          label: label,
          checked: label == value,
          onPressed: choose,
        ),
    ],
    builder: (context, anchor) => NothingListTile(
      leading: NothingIcon(icon),
      title: Text(title),
      subtitle: Text(
        error ?? value ?? hint ?? '',
        style: error == null
            ? null
            : TextStyle(color: NothingTheme.of(context).colors.danger),
      ),
      trailing: const NothingIcon(NothingIcons.chevronDown),
      onTap: anchor.toggle,
    ),
  );
}
