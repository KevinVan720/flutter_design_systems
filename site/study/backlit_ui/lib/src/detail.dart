part of '../stint_backlit.dart';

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
    final theme = BacklitTheme.of(context);
    final phone = widget.studio.phone;
    final margin = widget.studio.margin;
    final width = math.min(box.maxWidth - 2 * margin, _reading);
    final side = (box.maxWidth - width) / 2;
    final pad = MediaQuery.paddingOf(context);
    final t = d.task;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _FadedFoot(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                side,
                pad.top + (phone ? 8 : 34),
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
                  BacklitBreadcrumb(
                    semanticLabel: w.breadcrumb,
                    crumbs: [
                      BacklitCrumb(label: w.projects, onPressed: up),
                      BacklitCrumb(
                        label: c.projectName(d.original.project),
                        onPressed: () => up(d.original.project),
                      ),
                      BacklitCrumb(label: w.text(d.original.title)),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                if (!d.isNew) ...[
                  BacklitTabBar(
                    semanticLabel: w.taskDetail,
                    tabs: [
                      BacklitTab(label: w.details),
                      BacklitTab(
                        label: w.comments,
                        badge: c.unread(t.id) == 0
                            ? null
                            : w.number(c.unread(t.id)),
                      ),
                    ],
                    selectedIndex: c.taskView.index,
                    onChanged: (i) => c.showTask(TaskView.values[i]),
                  ),
                  const SizedBox(height: 24),
                ],
                if (!d.isNew && c.taskView == TaskView.comments)
                  _comments(theme)
                else
                  _form(theme, d, width),
              ],
            ),
          ),
        ),
        // A toast stands above the foot, not on its buttons.
        RawToasterKeepClear(
          // The buttons' light lies over the page that goes out above them.
          child: BacklitWall.clear(
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.fromLTRB(side, 14, side, pad.bottom + 20),
                child: d.isNew || c.taskView == TaskView.details
                    ? Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          BacklitButton.text(
                            onPressed: close,
                            child: Text(w.cancel),
                          ),
                          BacklitTooltip(
                            message: stintShortcut(
                              context,
                              LogicalKeyboardKey.keyS,
                            ),
                            child: BacklitButton.primary(
                              onPressed: d.dirty ? widget.studio.save : null,
                              child: Text(w.save),
                            ),
                          ),
                        ],
                      )
                    : _writeComment(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _writeComment() => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (_, text, send) {
      final field = BacklitTextField(
        controller: text,
        hintText: w.writeComment,
        semanticLabel: w.writeComment,
        minLines: 1,
        maxLines: 4,
      );
      final button = BacklitButton.primary(
        style: _besideField(context),
        onPressed: send,
        child: Text(w.send),
      );
      // Large text gives the button a line of its own on a phone.
      return widget.studio.phone && widget.studio.large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [field, button],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 12,
              children: [
                Expanded(child: field),
                button,
              ],
            );
    },
  );

  Widget _comments(BacklitThemeData theme) {
    if (c.thread(widget.id).isEmpty) {
      return BacklitStatusView(
        icon: BacklitIcons.chat,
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
                width: 34 * widget.studio.em.clamp(1, 1.5),
                child: opens
                    ? BacklitAvatar(initials: _initials(person), size: 34)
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

  Widget _form(BacklitThemeData theme, TaskDraft d, double width) {
    final t = d.task;
    final errors = d.submitted ? d.errors(w) : const <String, String>{};
    final half = width >= 480 * widget.studio.em ? (width - 16) / 2 : width;
    final fields = <Widget>[
      BacklitTextField(
        labelText: w.title,
        controller: title,
        errorText: errors['title'],
        onChanged: (v) => d.title(v, w.language),
      ),
      BacklitTextField(
        labelText: w.notes,
        controller: notes,
        minLines: 3,
        maxLines: 7,
        onChanged: (v) => d.notes(v, w.language),
      ),
      Wrap(
        spacing: 16,
        runSpacing: 20,
        children: [
          SizedBox(
            width: half,
            child: BacklitSelect<String>(
              labelText: w.project,
              value: t.project,
              items: [
                for (final p in projects)
                  BacklitSelectItem(value: p.id, label: c.projectName(p.id)),
              ],
              errorText: errors['project'],
              onChanged: (v) => d.edit(t.copyWith(project: v)),
            ),
          ),
          SizedBox(
            width: half,
            child: BacklitSelect<String>(
              labelText: w.assignee,
              hintText: w.selectPerson,
              value: t.assignee,
              items: [
                for (final p in team)
                  BacklitSelectItem(value: p.id, label: c.personName(p.id)),
              ],
              errorText: errors['assignee'],
              onChanged: (v) => d.edit(t.copyWith(assignee: v)),
            ),
          ),
          SizedBox(
            width: half,
            child: BacklitDatePicker(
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
            child: BacklitField(
              labelText:
                  '${w.estimateHeading}${w.dot}${w.duration(t.estimate)}',
              errorText: errors['estimate'],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: BacklitSlider(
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
      BacklitField(
        labelText: w.priority,
        mergeSemantics: false,
        child: BacklitSegmentedButton<Priority>(
          semanticLabel: w.priority,
          expanded: true,
          value: t.priority,
          segments: [
            for (final p in Priority.values)
              BacklitSegment(value: p, label: w.priorityName(p)),
          ],
          onChanged: (p) => d.edit(t.copyWith(priority: p)),
        ),
      ),
      BacklitField(
        labelText: w.labels,
        mergeSemantics: false,
        child: RawChipGroup(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final l in Label.values)
              BacklitChip(
                label: Text(w.labelName(l)),
                selected: t.labels.contains(l),
                onSelected: (_) => d.toggle(l),
              ),
          ],
        ),
      ),
      _Outset(
        start: _row,
        end: _row,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Line(
              title: w.done,
              onTap: () => d.edit(t.copyWith(done: !t.done)),
              checked: t.done,
              end: BacklitCheckbox(value: t.done, onChanged: (_) {}),
            ),
            _Line(
              title: w.reminder,
              onTap: () => d.edit(t.copyWith(reminder: !t.reminder)),
              toggled: t.reminder,
              end: BacklitSwitch(value: t.reminder, onChanged: (_) {}),
            ),
            if (t.reminder)
              Padding(
                padding: const EdgeInsets.fromLTRB(_row, 4, _row, 10),
                child: RawBesideOrUnder(
                  spacing: 12,
                  underSpacing: 6,
                  end: SizedBox(
                    width:
                        (_touch(context) ? 164 : 134) + 16 * widget.studio.em,
                    child: BacklitTimeField(
                      semanticLabel: w.reminderTime,
                      value: BacklitTimeOfDay(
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
          if (i > 0) const SizedBox(height: 20),
          field,
        ],
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return BacklitDescriptionList(
      items: [
        for (final (name, value) in [
          (w.createdBy, c.personName(t.createdBy)),
          (w.created, w.stamp(t.created, now)),
          (w.lastEdited, w.stamp(t.edited, now)),
          (w.timeTracked, tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ])
          BacklitDescription(term: Text(name), details: Text(value)),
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
          builder: (_, over) => BacklitFileUpload(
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
          BacklitListGroup(children: [for (final a in files) _file(a, shown)]),
      ],
    );
  }

  /// A file of the task: on its way, how far it has got and a button to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => BacklitListTile(
    leading: ExcludeSemantics(
      child: SizedBox(
        width: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            BacklitMedia(
              aspectRatio: 4 / 3,
              style: const BacklitStyle(
                borderRadius: WidgetStatePropertyAll(
                  BorderRadius.all(Radius.circular(9)),
                ),
                iconSize: WidgetStatePropertyAll(18),
              ),
              placeholderIcon: a.kind == AttachmentKind.document
                  ? BacklitIcons.attach
                  : BacklitIcons.picture,
              child: a.picture == null
                  ? null
                  : Image(image: a.picture!, fit: BoxFit.cover),
            ),
            if (a.uploading) const BacklitSpinner(),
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
        ? BacklitIconButton.plain(
            icon: const BacklitIcon(BacklitIcons.close),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    onTap: a.uploading
        ? null
        : () => showBacklitDialog<void>(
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
    showBacklitToast(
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
      child: BacklitListTile(
        title: Text(title),
        trailing: _Shown(child: end),
        onTap: onTap,
      ),
    ),
  );
}

// Room for a part whose words or icon stand on the page's edge while its panel
// reaches past it.
class _Outset extends SingleChildRenderObjectWidget {
  const _Outset({
    super.key,
    this.start = 0,
    this.end = 0,
    required Widget super.child,
  });
  final double start, end;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOutset(_edges(context));
  @override
  void updateRenderObject(BuildContext context, _RenderOutset box) =>
      box.edges = _edges(context);

  EdgeInsets _edges(BuildContext context) => EdgeInsetsDirectional.only(
    start: start,
    end: end,
  ).resolve(Directionality.of(context));
}

class _RenderOutset extends RenderShiftedBox {
  _RenderOutset(this._edges) : super(null);
  EdgeInsets _edges;
  set edges(EdgeInsets value) {
    if (value == _edges) return;
    _edges = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      child!.getMinIntrinsicHeight(width + _edges.horizontal);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      child!.getMaxIntrinsicHeight(width + _edges.horizontal);

  @override
  void performLayout() {
    child!.layout(
      BoxConstraints.tightFor(width: constraints.maxWidth + _edges.horizontal),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(constraints.maxWidth, child!.size.height),
    );
    (child!.parentData! as BoxParentData).offset = Offset(-_edges.left, 0);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      hitTestChildren(result, position: position);
}
