part of '../stint_northern_lights.dart';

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

  Future<void> close() async {
    if (await widget.studio.mayLeave() && mounted) c.openTask(null);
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
      if (d == null || d.task.id != widget.id) return const SizedBox.shrink();
      return ListenableBuilder(
        listenable: d,
        builder: (ctx, _) => PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) close();
          },
          child: LayoutBuilder(builder: (ctx, box) => _page(ctx, d, box)),
        ),
      );
    },
  );

  Widget _page(BuildContext context, TaskDraft d, BoxConstraints box) {
    final theme = AuroraTheme.of(context);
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
              pad.top + (phone ? 8 : 26),
              side,
              24,
            ),
            children: [
              _PageHead(
                title: d.isNew ? w.newTask : w.taskDetail,
                pushed: phone,
                onClose: close,
                end: d.isNew
                    ? null
                    : Text(t.id, style: theme.textTheme.secondary),
              ),
              if (!d.isNew && !phone) ...[
                const SizedBox(height: 6),
                AuroraBreadcrumb(
                  semanticLabel: w.breadcrumb,
                  crumbs: [
                    AuroraCrumb(label: w.projects, onPressed: up),
                    AuroraCrumb(
                      label: c.projectName(d.original.project),
                      onPressed: () => up(d.original.project),
                    ),
                    AuroraCrumb(label: w.text(d.original.title)),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              if (!d.isNew) ...[
                AuroraTabBar(
                  semanticLabel: w.taskDetail,
                  tabs: [
                    AuroraTab(label: w.details),
                    AuroraTab(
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
              const AuroraDivider(),
              Padding(
                padding: EdgeInsets.fromLTRB(side, 10, side, foot + 16),
                child: d.isNew || c.taskView == TaskView.details
                    ? Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          AuroraButton.text(
                            onPressed: close,
                            child: Text(w.cancel),
                          ),
                          AuroraTooltip(
                            message: stintShortcut(
                              context,
                              LogicalKeyboardKey.keyS,
                            ),
                            child: AuroraButton.primary(
                              onPressed: d.dirty ? widget.studio.save : null,
                              child: Text(w.save),
                            ),
                          ),
                        ],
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
          child: AuroraTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        AuroraButton.primary(
          style: _besideField(context),
          onPressed: send,
          child: Text(w.send),
        ),
      ],
    ),
  );

  Widget _comments(AuroraThemeData theme) {
    if (c.thread(widget.id).isEmpty) {
      return AuroraStatusView(
        icon: AuroraIcons.chat,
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
                width: 30,
                child: opens
                    ? AuroraAvatar(initials: _initials(person), size: 30)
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
                          style: type.bodyStrong,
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

  Widget _form(AuroraThemeData theme, TaskDraft d, double width) {
    final t = d.task;
    final errors = d.submitted ? d.errors(w) : const <String, String>{};
    final half = width >= 480 * widget.studio.em ? (width - 12) / 2 : width;
    final fields = <Widget>[
      AuroraTextField(
        labelText: w.title,
        controller: title,
        errorText: errors['title'],
        onChanged: (v) => d.title(v, w.language),
      ),
      AuroraTextField(
        labelText: w.notes,
        controller: notes,
        minLines: 3,
        maxLines: 7,
        onChanged: (v) => d.notes(v, w.language),
      ),
      Wrap(
        spacing: 12,
        runSpacing: 16,
        children: [
          SizedBox(
            width: half,
            child: AuroraSelect<String>(
              labelText: w.project,
              value: t.project,
              items: [
                for (final p in projects)
                  AuroraSelectItem(value: p.id, label: c.projectName(p.id)),
              ],
              errorText: errors['project'],
              onChanged: (v) => d.edit(t.copyWith(project: v)),
            ),
          ),
          SizedBox(
            width: half,
            child: AuroraSelect<String>(
              labelText: w.assignee,
              hintText: w.selectPerson,
              value: t.assignee,
              items: [
                for (final p in team)
                  AuroraSelectItem(value: p.id, label: c.personName(p.id)),
              ],
              errorText: errors['assignee'],
              onChanged: (v) => d.edit(t.copyWith(assignee: v)),
            ),
          ),
          SizedBox(
            width: half,
            child: AuroraDatePicker(
              labelText: w.due,
              value: t.due,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              currentDate: studyToday,
              errorText: errors['due'],
              onChanged: d.setDue,
            ),
          ),
          SizedBox(
            width: half,
            child: AuroraField(
              labelText:
                  '${w.estimateHeading}${w.dot}${w.duration(t.estimate)}',
              errorText: errors['estimate'],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: AuroraSlider(
                  value: t.estimate.toDouble().clamp(15, 480),
                  min: 15,
                  max: 480,
                  divisions: 31,
                  label: w.duration(t.estimate),
                  semanticLabel: w.estimate,
                  onChanged: (n) => d.edit(t.copyWith(estimate: n.round())),
                ),
              ),
            ),
          ),
        ],
      ),
      AuroraField(
        labelText: w.priority,
        mergeSemantics: false,
        child: AuroraSegmentedButton<Priority>(
          semanticLabel: w.priority,
          expanded: true,
          value: t.priority,
          segments: [
            for (final p in Priority.values)
              AuroraSegment(value: p, label: w.priorityName(p)),
          ],
          onChanged: (p) => d.edit(t.copyWith(priority: p)),
        ),
      ),
      AuroraField(
        labelText: w.labels,
        mergeSemantics: false,
        child: RawChipGroup(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final l in Label.values)
              AuroraChip(
                label: Text(w.labelName(l)),
                selected: t.labels.contains(l),
                onSelected: (_) => d.toggle(l),
              ),
          ],
        ),
      ),
      // Their words stand on the edge of the fields' own words.
      AuroraCard(
        style: const AuroraStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.all(4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Line(
              title: w.done,
              onTap: () => d.edit(t.copyWith(done: !t.done)),
              checked: t.done,
              end: AuroraCheckbox(value: t.done, onChanged: (_) {}),
            ),
            _Line(
              title: w.reminder,
              onTap: () => d.edit(t.copyWith(reminder: !t.reminder)),
              toggled: t.reminder,
              end: AuroraSwitch(value: t.reminder, onChanged: (_) {}),
            ),
            if (t.reminder)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
                child: RawBesideOrUnder(
                  spacing: 12,
                  underSpacing: 6,
                  end: SizedBox(
                    width:
                        (_touch(context) ? 164 : 134) + 16 * widget.studio.em,
                    child: AuroraTimeField(
                      semanticLabel: w.reminderTime,
                      value: AuroraTimeOfDay(
                        hour: t.reminderMinute ~/ 60,
                        minute: t.reminderMinute % 60,
                      ),
                      onChanged: (v) {
                        if (v == null) return;
                        d.edit(
                          d.task.copyWith(
                            reminderMinute: v.hour * 60 + v.minute,
                          ),
                        );
                      },
                    ),
                  ),
                  child: Text(w.reminderTime, style: theme.textTheme.body),
                ),
              ),
          ],
        ),
      ),
      if (!d.isNew) ...[_attachments(d.original), _facts(d.original)],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, field) in fields.indexed) ...[
          if (i > 0) const SizedBox(height: 16),
          field,
        ],
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return AuroraDescriptionList(
      items: [
        for (final (name, value) in [
          (w.createdBy, c.personName(t.createdBy)),
          (w.created, w.stamp(t.created, now)),
          (w.lastEdited, w.stamp(t.edited, now)),
          (w.timeTracked, tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ])
          AuroraDescription(term: Text(name), details: Text(value)),
      ],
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
          builder: (_, over) => AuroraFileUpload(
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
          AuroraListGroup(children: [for (final a in files) _file(a, shown)]),
      ],
    );
  }

  /// A file of the task: on its way, how far it has got and a button to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => AuroraListTile(
    leading: ExcludeSemantics(
      child: SizedBox(
        width: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AuroraMedia(
              aspectRatio: 4 / 3,
              placeholderIcon: a.kind == AttachmentKind.document
                  ? AuroraIcons.attach
                  : AuroraIcons.picture,
              child: a.picture == null
                  ? null
                  : Image(image: a.picture!, fit: BoxFit.cover),
            ),
            if (a.uploading) const AuroraSpinner(),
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
        ? AuroraIconButton.plain(
            icon: const AuroraIcon(AuroraIcons.close),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    onTap: a.uploading
        ? null
        : () => showAuroraDialog<void>(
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
    showAuroraToast(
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
    this.toggled,
  });
  final String title;
  final VoidCallback onTap;
  final Widget end;
  final bool? checked, toggled;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      checked: checked,
      toggled: toggled,
      child: AuroraListTile(
        title: Text(title),
        trailing: _Shown(child: end),
        onTap: onTap,
      ),
    ),
  );
}

// Room for a control whose words or icon stand on the page's edge while its
// face reaches past it at the start.
class _Outset extends SingleChildRenderObjectWidget {
  const _Outset({required this.start, required Widget super.child});
  final double start;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOutset(start, Directionality.of(context));
  @override
  void updateRenderObject(BuildContext context, _RenderOutset box) => box
    ..start = start
    ..direction = Directionality.of(context);
}

class _RenderOutset extends RenderShiftedBox {
  _RenderOutset(this._start, this._direction) : super(null);
  double _start;
  set start(double value) {
    if (value == _start) return;
    _start = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    child!.layout(
      BoxConstraints.tightFor(width: constraints.maxWidth + _start),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(constraints.maxWidth, child!.size.height),
    );
    (child!.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.ltr ? -_start : 0,
      0,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      hitTestChildren(result, position: position);
}
