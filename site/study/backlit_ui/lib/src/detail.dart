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
            on: d.isNew || c.taskView == TaskView.details,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                side,
                pad.top + (phone ? 8 : 24),
                side,
                24,
              ),
              children: [
                // The arrow stands on the page's edge, its round face past it.
                _Outset(
                  start: 11,
                  child: Row(
                    children: [
                      BacklitIconButton.plain(
                        icon: BacklitIcon(
                          phone ? BacklitIcons.back : BacklitIcons.close,
                        ),
                        semanticLabel: RawWidgetsLocalizations.of(context)
                            .backButtonTooltip,
                        onPressed: close,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            d.isNew ? w.newTask : w.taskDetail,
                            style: theme.textTheme.title,
                          ),
                        ),
                      ),
                      if (!d.isNew)
                        Text(t.id, style: theme.textTheme.secondary),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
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
        if (d.isNew || c.taskView == TaskView.details) ...[
          // A toast stands above the foot, not on its buttons.
          RawToasterKeepClear(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(side, 14, side, pad.bottom + 20),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 14,
                    runSpacing: 14,
                    children: [
                      BacklitButton.text(
                        onPressed: close,
                        child: Text(w.cancel),
                      ),
                      BacklitButton.primary(
                        onPressed: d.dirty ? widget.studio.save : null,
                        child: Text(w.save),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _comments(BacklitThemeData theme) {
    final thread = c.thread(widget.id);
    if (thread.isEmpty) {
      return _Empty(icon: BacklitIcons.chat, title: w.noComments);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        for (final item in thread)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              BacklitAvatar(
                initials: _initials(c.personName(item.comment.person)),
                size: 34,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: c.personName(item.comment.person),
                        style: theme.textTheme.bodyStrong,
                        children: [
                          TextSpan(
                            text:
                                '  ${w.stamp(item.comment.at, c.repository.now())}',
                            style: theme.textTheme.secondary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      w.text(item.comment.text),
                      style: theme.textTheme.reading,
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _form(BacklitThemeData theme, TaskDraft d, double width) {
    final t = d.task;
    final errors = d.submitted ? d.errors(w) : const <String, String>{};
    final half = width >= 480 * widget.studio.em ? (width - 16) / 2 : width;
    final days = [
      for (var i = -7; i <= 28; i++) addDays(studyToday, i),
      if (t.due case final due
          when due.isBefore(addDays(studyToday, -7)) ||
              due.isAfter(addDays(studyToday, 28)))
        due,
    ];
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
            child: BacklitSelect<DateTime>(
              labelText: w.due,
              value: t.due,
              items: [
                for (final day in days)
                  BacklitSelectItem(
                    value: day,
                    label: '${w.weekdayShort(day)}${w.dot}${w.shortDate(day)}',
                  ),
              ],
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
          spacing: 10,
          runSpacing: 10,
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
          ],
        ),
      ),
      if (!d.isNew) ...[const BacklitDivider(), _facts(theme, d.original)],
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

  Widget _facts(BacklitThemeData theme, Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    final type = theme.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (name, value) in [
          (w.createdBy, c.personName(t.createdBy)),
          (w.created, w.stamp(t.created, now)),
          (w.lastEdited, w.stamp(t.edited, now)),
          (w.timeTracked, tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ])
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              // In line with the form's two columns.
              spacing: 16,
              children: [
                Expanded(child: Text(name, style: type.secondary)),
                Expanded(child: Text(value, style: type.body)),
              ],
            ),
          ),
      ],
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
  const _Outset({this.start = 0, this.end = 0, required Widget super.child});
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
