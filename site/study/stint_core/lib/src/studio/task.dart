import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../stint_core.dart';
import 'cards.dart';
import 'faces.dart';
import 'kit.dart';
import 'studio.dart';

/// A task, to read and to change. One that is there already keeps every change
/// by itself; a new one waits for its button.
class TaskPage extends StatefulWidget {
  const TaskPage({super.key, required this.host, required this.id});

  final StudioHost host;
  final String id;

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  StudioHost get host => widget.host;
  StintController get c => host.c;
  StintWords get w => c.words;
  StudioKit get kit => host.kit;
  late final title = TextEditingController(text: w.text(c.draft!.task.title)),
      notes = TextEditingController(text: w.text(c.draft!.task.notes));

  /// Saves what was changed, a moment after the last change.
  Timer? _saves;

  @override
  void dispose() {
    _saves?.cancel();
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  void _edit(TaskDraft d, Task task) {
    d.edit(task);
    _keep(d);
  }

  void _keep(TaskDraft d) {
    if (d.isNew) return;
    _saves?.cancel();
    _saves = Timer(const Duration(milliseconds: 600), () {
      final open = c.draft;
      if (open?.task.id == widget.id && open!.dirty && open.errors(w).isEmpty) {
        c.saveTask();
      }
    });
  }

  /// Keeps what was changed at once, before something else changes the task.
  void _keepNow(TaskDraft d) {
    _saves?.cancel();
    if (d.dirty && d.errors(w).isEmpty) c.saveTask();
  }

  Future<void> _close() async {
    if (await host.mayLeave() && mounted) host.leaveTask();
  }

  void _create() {
    final task = c.draft?.task;
    if (task == null || !c.saveTask()) return;
    kit.notice(context, w.taskCreated(w.text(task.title)));
    host.leaveTask();
  }

  /// Marks the task as done, or takes that back.
  void _finish(TaskDraft d) {
    final done = !d.task.done;
    _keepNow(d);
    c.changeTasks([d.task.id], done: done);
    if (!done) return;
    kit.notice(
      context,
      w.taskDone(w.text(d.task.title)),
      act: (w.undo, () => c.changeTasks([d.task.id], done: false)),
    );
  }

  /// Gives the task to [who]; an agent starts on it.
  void _give(TaskDraft d, String who) {
    if (d.isNew) {
      d.edit(d.task.copyWith(assignee: who));
    } else if (who != d.task.assignee) {
      _saves?.cancel();
      d.edit(d.task.copyWith(assignee: who));
      if (d.errors(w).isEmpty && c.saveTask()) {
        host.crew.give(c.draft!.task, who);
      }
    }
  }

  /// Takes [file] off the task, with a notice that puts it back.
  void _remove(Attachment file) {
    final removed = c.removeAttachment(file.id);
    if (removed == null || !mounted) return;
    kit.notice(
      context,
      w.fileRemoved(w.text(file.name)),
      act: (w.undo, () => c.restoreAttachment(removed)),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (_, _) {
      final d = c.draftOf(widget.id);
      if (d == null) return const SizedBox.shrink();
      return ListenableBuilder(
        listenable: d,
        builder: (context, _) => LayoutBuilder(
          builder: (context, box) => _page(
            context,
            d,
            // Over the board there is room for its facts beside the task.
            wide:
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 860,
          ),
        ),
      );
    },
  );

  Widget _page(BuildContext context, TaskDraft d, {required bool wide}) {
    final phone = context.isPhone, task = d.task;
    // Side by side the talk stands under the task: no second view.
    final views = !d.isNew && !wide;
    final commenting = views && c.taskView == TaskView.comments;
    final unread = c.unread(task.id);
    return PopScope<Object?>(
      // Nothing to lose, a finger from the edge takes the page out.
      canPop: !d.isNew || !d.dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: kit.page(
        context,
        title: d.isNew ? w.newTask : w.taskDetail,
        whole: true,
        // Beside the list the task is a pane of its own, and closes at its
        // head's end. A phone pushes it, the way back at the start.
        back: phone ? _close : null,
        acts: [
          if (!d.isNew)
            phone
                ? kit.signButton(
                    context,
                    task.done ? StudioSign.again : StudioSign.check,
                    task.done ? w.reopen : w.complete,
                    () => _finish(d),
                  )
                : kit.button(
                    context,
                    task.done ? w.reopen : w.complete,
                    () => _finish(d),
                    sign: kit.sign(
                      task.done ? StudioSign.again : StudioSign.check,
                    ),
                  ),
          if (!phone)
            kit.signButton(context, StudioSign.close, w.close, _close),
        ],
        footer: commenting
            ? _writeComment(context)
            : d.isNew
            ? kit.button(
                context,
                w.createTask,
                d.dirty ? _create : null,
                act: StudioAct.main,
                sign: kit.sign(StudioSign.check),
                wide: true,
              )
            : null,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kit.between(16),
          children: [
            if (views)
              kit.views(
                context,
                StudioViews(
                  label: w.taskDetail,
                  names: [w.details, w.comments],
                  open: c.taskView.index,
                  onChanged: (i) => c.showTask(TaskView.values[i]),
                  badges: {if (unread > 0) 1: (unread, w.unreadCount(unread))},
                ),
                wide: true,
              ),
            if (commenting)
              _comments(context)
            else if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: kit.gutter,
                children: [
                  Expanded(
                    child: PagePart(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: kit.between(16),
                        children: [
                          ..._work(context, d),
                          if (!d.isNew) _talk(context),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: kit.fieldsWidth,
                    child: PagePart(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: kit.between(16),
                        children: _about(context, d),
                      ),
                    ),
                  ),
                ],
              )
            else
              ..._work(context, d, facts: _about(context, d)),
          ],
        ),
      ),
    );
  }

  /// The task itself: what its agent is at, its words and its files. In one
  /// column its [facts] stand before the files.
  List<Widget> _work(
    BuildContext context,
    TaskDraft d, {
    List<Widget> facts = const [],
  }) {
    final errors = d.submitted ? d.errors(w) : const <String, String>{};
    return [
      if (!d.isNew && _AgentOnIt.shows(host.crew, d.original.id))
        _AgentOnIt(d.original.id),
      kit.card(
        context,
        StudioCard.form,
        project: d.task.project,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kit.between(14),
          children: [
            kit.write(
              context,
              label: w.title,
              controller: title,
              wraps: true,
              autofocus: d.isNew,
              error: errors['title'],
              onChanged: (v) {
                d.title(v, w.language);
                _keep(d);
              },
            ),
            kit.write(
              context,
              label: w.notes,
              controller: notes,
              error: errors['notes'],
              lines: 3,
              most: 9,
              onChanged: (v) {
                d.notes(v, w.language);
                _keep(d);
              },
            ),
          ],
        ),
      ),
      ...facts,
      if (!d.isNew) _files(context, d.original),
    ];
  }

  /// The task's files and the place to add more: the key opens the device's
  /// chooser, and on the web files can be let go on it.
  Widget _files(BuildContext context, Task task) {
    final files = c.attachments(task.id);
    final there = [
      for (final file in files)
        if (!file.uploading) file,
    ];
    return kit.card(
      context,
      StudioCard.form,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: kit.between(12),
        children: [
          FileDropTarget(
            onDrop: (dropped) => c.attach(task.id, dropped),
            builder: (context, over) => kit.upload(
              context,
              label: w.attachments,
              hint: w.attachHelp,
              takesDrops: takesDroppedFiles && !context.isPhone,
              over: over,
              onPressed: () => c.addFiles(task.id),
            ),
          ),
          for (final file in files)
            kit.row(
              context,
              leading: ExcludeSemantics(child: kit.fileMark(context, file)),
              title: w.text(file.name),
              facts: file.uploading
                  ? w.uploading(file.sent)
                  : '${w.fileSize(file.size)}${w.dot}${c.personName(file.person)}',
              trailing: file.uploading
                  ? kit.signButton(
                      context,
                      StudioSign.close,
                      w.cancelUpload,
                      () => c.removeAttachment(file.id),
                    )
                  : null,
              onPressed: file.uploading
                  ? null
                  : () => kit.showFiles(
                      context,
                      there,
                      there.indexOf(file),
                      onRemove: _remove,
                    ),
              // It opens over the page: a button, not a link.
              opensHere: true,
            ),
        ],
      ),
    );
  }

  /// What was written about it, and the field to add to that.
  Widget _talk(BuildContext context) => kit.section(
    context,
    title: w.comments,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kit.between(16),
      children: [
        if (c.thread(widget.id).isEmpty)
          Text(w.noComments, style: kit.text(context).quiet)
        else
          _comments(context),
        _writeComment(context),
      ],
    ),
  );

  Widget _comments(BuildContext context) {
    if (c.thread(widget.id).isEmpty) {
      return kit.empty(context, title: w.noComments);
    }
    return TaskThread(
      model: c,
      task: widget.id,
      gaps: (run: kit.down(4), turn: kit.down(12), day: kit.down(20)),
      day: (context, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: kit.text(context).small,
      ),
      bubble: (context, item) => kit.bubble(
        context,
        w.text(item.comment.text),
        own: item.comment.person == 'maya',
        position: item.position,
        sender: c.personName(item.comment.person),
        time: item.comment.at,
        status: item.comment.status,
      ),
    );
  }

  // Enter sends and Shift+Enter starts a line, as in every look.
  Widget _writeComment(BuildContext context) => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (context, text, _) => kit.field(
      context,
      controller: text,
      hint: w.writeComment,
      onSend: (text) => c.comment(widget.id, text),
    ),
  );

  static const _minutes = [
    5, 10, 15, 30, 45, 60, 90, 120, 180, 240, 300, 360, 480, //
  ];

  /// Who does it, for which project, until when and for how long.
  List<Widget> _about(BuildContext context, TaskDraft d) {
    final errors = d.submitted ? d.errors(w) : const <String, String>{};
    final task = d.task, crew = host.crew;
    return [
      kit.card(
        context,
        StudioCard.form,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kit.between(16),
          children: [
            if (!d.isNew)
              kit.choose<Stage>(
                context,
                label: w.stage,
                value: crew.stageOf(d.original),
                options: [
                  for (final stage in Stage.values)
                    if (stage != Stage.needsYou ||
                        stage == crew.stageOf(d.original))
                      (stage, w.taskStage(stage)),
                ],
                onChanged: (stage) {
                  _keepNow(d);
                  host.moveTo(c.draft!.task, stage);
                },
              ),
            kit.choose<String>(
              context,
              label: w.assignee,
              hint: w.selectPerson,
              value: task.assignee,
              options: [for (final id in everybody) (id, c.personName(id))],
              type: true,
              error: errors['assignee'],
              onChanged: (who) => _give(d, who),
            ),
            kit.choose<String>(
              context,
              label: w.project,
              value: task.project,
              options: [
                for (final p in c.projects) (p.id, c.projectName(p.id)),
              ],
              type: true,
              error: errors['project'],
              onChanged: (p) => _edit(d, d.task.copyWith(project: p)),
            ),
            kit.date(
              context,
              label: w.due,
              value: task.due,
              onChanged: (chosen) {
                if (!mounted || !identical(d, c.draft)) return;
                d.setDue(chosen);
                _keep(d);
              },
            ),
            kit.choose<int>(
              context,
              label: w.estimateHeading,
              value: task.estimate,
              options: [
                for (final n in {..._minutes, task.estimate}.toList()..sort())
                  (n, w.duration(n)),
              ],
              error: errors['estimate'],
              onChanged: (n) => _edit(d, d.task.copyWith(estimate: n)),
            ),
            kit.labelled(
              context,
              w.priority,
              // Each of them is one to press.
              parts: true,
              kit.choice<Priority>(
                context,
                label: w.priority,
                value: task.priority,
                wide: true,
                options: [
                  for (final p in Priority.values) (p, w.priorityName(p)),
                ],
                onChanged: (v) => _edit(d, d.task.copyWith(priority: v)),
              ),
            ),
            kit.labelled(
              context,
              w.labels,
              // Each chip keeps its own node.
              parts: true,
              RawChipGroup(
                spacing: kit.along(8),
                runSpacing: kit.down(8),
                children: [
                  for (final l in Label.values)
                    kit.chip(
                      context,
                      w.labelName(l),
                      on: task.labels.contains(l),
                      onPressed: () {
                        d.toggle(l);
                        _keep(d);
                      },
                    ),
                ],
              ),
            ),
            Lines([
              kit.toggle(
                context,
                label: w.reminder,
                value: task.reminder,
                onChanged: (v) => _edit(d, d.task.copyWith(reminder: v)),
              ),
              if (task.reminder)
                kit.time(
                  context,
                  label: w.reminderTime,
                  minute: task.reminderMinute,
                  onChanged: (v) =>
                      _edit(d, d.task.copyWith(reminderMinute: v)),
                ),
            ]),
          ],
        ),
      ),
      if (!d.isNew) _facts(context, d.original),
    ];
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(BuildContext context, Task task) {
    final now = c.repository.now(), tracked = c.trackedOn(task.id, now);
    return kit.terms(context, [
      (w.createdBy, c.personName(task.createdBy), null),
      (w.created, w.stamp(task.created, now), null),
      (w.lastEdited, w.stamp(task.edited, now), null),
      (w.timeTracked, tracked == 0 ? w.noTimeYet : w.duration(tracked), null),
    ]);
  }
}

/// What the agent that does the task is at, or its question with the answers to
/// it. Nothing for a person's task.
class _AgentOnIt extends StatelessWidget {
  const _AgentOnIt(this.id);

  final String id;

  /// Whether an agent is at the task [id], or came back with a question.
  static bool shows(StintCrew crew, String id) {
    final task = crew.c.data.tasks.where((t) => t.id == id).firstOrNull;
    if (task == null || agentOf(task.assignee) == null) return false;
    final stage = crew.stageOf(task);
    return stage == Stage.working || stage == Stage.needsYou;
  }

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = context.words;
    if (!shows(crew, id)) return const SizedBox.shrink();
    final task = crew.c.data.tasks.firstWhere((t) => t.id == id);
    final agent = agentOf(task.assignee)!, stage = crew.stageOf(task);
    final need = stage == Stage.needsYou
        ? crew.questionOf(id) ??
              crew.needs
                  .whereType<TaskNeed>()
                  .where((need) => need.task.id == id)
                  .firstOrNull
        : null;
    final asks = need != null;
    return kit.card(
      context,
      StudioCard.agent,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: kit.down(14),
        children: [
          Row(
            spacing: kit.along(12),
            children: [
              kit.face(context, agent.id),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asks ? w.hasAQuestion(agent.name) : w.isOnIt(agent.name),
                      style: kit.text(context).name,
                    ),
                    if (crew.doingOf(id) case final doing?) Facts([doing]),
                  ],
                ),
              ),
              kit.state(asks ? RawWorkState.needsYou : RawWorkState.working),
            ],
          ),
          if (need != null) NeedBody(need, onDone: context.host.leaveTask),
        ],
      ),
    );
  }
}
