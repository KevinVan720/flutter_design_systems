part of '../stint_liquid_glass_design.dart';

extension _Today on _WorkspaceState {
  /// What waits for Maya first, each question on a card she answers or sends away; then her day, and who is at work. The timer plays over a
  /// phone's tabs, and has a card of its own elsewhere.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      title: w.today,
      spot: commandSpot,
      // The day in one quiet line under the title.
      lead: phone ? w.dayHeading(studyToday) : null,
      acts: [
        _New(beginnings),
        if (phone)
          GlassAvatar(
            size: 44,
            initials: initialsOf(w.avatarName(c.personName('maya'))),
            color: _hues['maya']!.at(context),
            semanticLabel: '${w.settings}, ${c.personName('maya')}',
            onPressed: () => go(Place.settings),
          ),
      ],
      body: WhenReady(
        this,
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!phone) _greeting(context),
            NeedsYou(spot: needsSpot),
            if (putOff > 0)
              GlassListSection(
                margin: EdgeInsets.zero,
                children: [
                  GlassListRow(
                    leading: Icon(CupertinoIcons.clock, color: _Ink.secondary.at(context)),
                    title: Text(w.putOff(putOff)),
                    trailing: StintRowKey(child: _Button(w.bringBack, bringBack, small: true)),
                  ),
                ],
              ),
            if (!phone) _Section(title: timer.task == null ? w.stoppedTimer : w.runningTimer, child: KeyedSubtree(key: timerSpot, child: const _Timer())),
            KeyedSubtree(key: planSpot, child: const _Plan()),
            const AtWorkNow(),
          ],
        ),
      ),
    );
  }

  /// The greeting and the day, on one line where they fit.
  Widget _greeting(BuildContext context) {
    final text = kit.text(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(_inset(context).left, 0, _inset(context).left, 6),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(w.greeting, style: text.name),
          ),
          Text('${w.weekday(studyToday)}${w.dot}${w.shortDate(studyToday)}', style: text.quiet),
        ],
      ),
    );
  }
}

/// New: its menu comes out of the key's own glass.
class _New extends StatelessWidget implements _OnBar {
  const _New(this.beginnings);

  final List<({StudioSign sign, String short, String name, Future<void> Function() act})> beginnings;

  @override
  GlassBarItem item(BuildContext context) => GlassBarItem.menu(
    icon: const Icon(CupertinoIcons.plus),
    semanticLabel: context.words.startNew,
    menu: [for (final one in beginnings) GlassMenuItem(label: one.short, icon: ExcludeSemantics(child: Icon(_signs[one.sign])), onSelected: one.act)],
  );

  @override
  Widget build(BuildContext context) => GlassButtonGroup(items: [item(context)]);
}

/// The day's plan in Maya's order: a press checks a task off, its grabber moves it.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks, muted = _Ink.secondary.at(context);
    final header = _Head(w.todaysPlan, end: tasks.isEmpty ? null : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)));
    if (tasks.isEmpty) {
      return GlassListSection(margin: EdgeInsets.zero, header: header, children: [GlassListRow(title: Text(w.noTasksToday))]);
    }
    return GlassReorderableSection<Task>(
      margin: EdgeInsets.zero,
      header: header,
      items: tasks,
      keyOf: (task) => task.id,
      labelOf: (task) => w.text(task.title),
      grabberLabel: w.dragToMove,
      onReorder: c.movePlan,
      itemBuilder: (context, task, grabber) {
        void check() => c.changeTasks([task.id], done: !task.done);
        return MergeSemantics(
          child: Semantics(
            checked: task.done,
            child: GlassListRow(
              key: ValueKey('plan-${task.id}'),
              leading: ExcludeSemantics(
                child: GlassCheckCircle(value: task.done, style: GlassCheckCircleStyle.completion, onChanged: (_) => check()),
              ),
              title: Text(w.text(task.title), style: task.done ? TextStyle(color: muted) : null),
              subtitle: Text(c.projectName(task.project)),
              onTap: check,
              // A touch on the grabber alone is not one on the row.
              trailing: GestureDetector(excludeFromSemantics: true, onTap: () {}, child: grabber),
            ),
          ),
        );
      },
    );
  }
}
