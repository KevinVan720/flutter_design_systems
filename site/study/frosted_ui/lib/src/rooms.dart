part of '../stint_frosted.dart';

/// The head of a talk: whose it is, and its views.
class _TalkHead extends StatelessWidget {
  const _TalkHead({
    required this.mark,
    required this.title,
    required this.facts,
    required this.tabs,
    this.act,
    this.onBack,
  });

  final Widget mark;
  final String title;
  final List<String> facts;
  final Widget tabs;

  /// A control at the head's end.
  final Widget? act;

  /// The way back where the page stands over its list.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final phone = context.isPhone, wide = FrostedBreakpoints.isWide(context);
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: phone
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.titleLarge,
          ),
        ),
        _Facts(facts, maxLines: 1),
      ],
    );
    return Padding(
      padding: EdgeInsets.only(
        top: wide ? FrostedChromeMetrics.barTopWide : 8,
        bottom: 8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              spacing: 12,
              children: [
                if (onBack != null)
                  _IconAct(
                    icon: LucideIcons.chevronLeftDir,
                    label: context.crew.c.words.back,
                    act: onBack,
                  ),
                if (!phone) mark,
                Expanded(child: words),
                if (!phone) tabs,
                // On a phone the title keeps the middle.
                ?act ?? (phone ? const SizedBox(width: 44) : null),
              ],
            ),
          ),
          if (phone) tabs,
        ],
      ),
    );
  }
}

enum _RoomTab { talk, tasks, files, about }

/// A project is a room: the talk of the people and agents on it, its tasks,
/// its files, and what it is about.
class _RoomPage extends StatefulWidget {
  const _RoomPage(this.project, {this.onBack});
  final String project;
  final VoidCallback? onBack;

  @override
  State<_RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<_RoomPage> {
  late _RoomTab tab = context.host.roomViews[widget.project] ?? _RoomTab.talk;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, id = widget.project;
    if (c.data.plans[id] == null) return const SizedBox.shrink();
    final plan = c.planOf(id), room = crew.roomOf(id);
    final needs = crew.needs
        .where(
          (need) => switch (need) {
            CardNeed(:final talk) => talk == room,
            TaskNeed(:final task) => task.project == id,
          },
        )
        .length;
    return LayoutBuilder(
      builder: (context, box) {
        // Where there is room, what the project is about stands beside the
        // talk; elsewhere it is a view of its own.
        final beside = box.maxWidth >= 920 && !largeText(context);
        final views = [
          for (final tab in _RoomTab.values)
            if (tab != _RoomTab.about || !beside) tab,
        ];
        final tab = views.contains(this.tab) ? this.tab : _RoomTab.talk;
        return _Page(
          topBar: _TalkHead(
            mark: _ProjectMark(id),
            title: c.projectName(id),
            facts: [c.clientName(plan.client), w.stageName(plan.stage)],
            onBack: widget.onBack,
            tabs: FrostedTabBar(
              semanticLabel: c.projectName(id),
              selectedIndex: views.indexOf(tab),
              expand: context.isPhone,
              onChanged: (i) => setState(
                () => this.tab = context.host.roomViews[id] = views[i],
              ),
              tabs: [
                for (final view in views)
                  Text(switch (view) {
                    _RoomTab.talk => 'Talk',
                    _RoomTab.tasks => w.tasks,
                    _RoomTab.files => 'Files',
                    _RoomTab.about => 'About',
                  }),
              ],
              badges: {
                if (needs > 0 && tab != _RoomTab.tasks && !context.isPhone)
                  1: FrostedBadge(needs, label: '$needs waiting for you'),
              },
            ),
          ),
          scroll: tab != _RoomTab.talk,
          body: switch (tab) {
            _RoomTab.talk =>
              !beside
                  ? _TalkView(room, key: ValueKey(room.id))
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _TalkView(
                            room,
                            key: ValueKey(room.id),
                            beside: true,
                          ),
                        ),
                        SizedBox(
                          width: 328,
                          child: SingleChildScrollView(
                            padding: const EdgeInsetsDirectional.only(
                              start: 24,
                              top: 4,
                              bottom: 32,
                            ),
                            clipBehavior: Clip.none,
                            child: _RoomFacts(id),
                          ),
                        ),
                      ],
                    ),
            _RoomTab.tasks => _RoomTasks(id),
            _RoomTab.files => _RoomFiles(id),
            _RoomTab.about => _measured760(_RoomFacts(id, whole: true)),
          },
        );
      },
    );
  }
}

/// What a project is about: its brief, how far it is, and whose hours went into
/// it. The pencil changes it.
class _RoomFacts extends StatelessWidget {
  const _RoomFacts(this.project, {this.whole = false});
  final String project;

  /// Whether the brief stands in full rather than in its first lines.
  final bool whole;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final plan = c.planOf(project), next = plan.stage.next;
    final brief = c.briefOf(project).trim();
    final until = c.budgetUntil(project);
    final short = until != null && until.isBefore(plan.end);
    final helped = crew
        .agentsHoursOn(project)
        .fold(0, (sum, agent) => sum + agent.$2);
    void move() {
      c.advanceStage(project);
      FrostedToast.show(
        context,
        Text('${c.projectName(project)}: ${w.stageName(next!)}'),
        actionLabel: Text(w.undo),
        onAction: () => c.setPlan(plan),
      );
    }

    return FrostedCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('About', style: context.type.titleMedium),
                ),
              ),
              FrostedTooltip(
                message: 'Edit project',
                child: FrostedIconButton(
                  const Icon(LucideIcons.pencil),
                  size: FrostedIconButtonSize.small,
                  semanticLabel: 'Edit project',
                  onPressed: () => context.host.editProject(project),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            brief.isEmpty ? 'No brief yet.' : brief,
            style: context.type.bodySmall,
            maxLines: whole ? null : 6,
            overflow: whole ? null : TextOverflow.ellipsis,
          ),
          const SizedBox(height: 20),
          FrostedStepProgress(
            count: ProjectStage.values.length,
            currentStep: plan.stage.index,
            name: Text(w.stageName(plan.stage)),
          ),
          const SizedBox(height: 6),
          _Facts([
            '${StintCrew.dayOf(plan.start)} – ${StintCrew.dayOf(plan.end)}',
          ]),
          if (next != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FrostedButton.glass(
                size: FrostedButtonSize.small,
                onPressed: move,
                child: Text(w.moveTo(next)),
              ),
            ),
          ],
          const SizedBox(height: 18),
          const _Hairline(),
          const SizedBox(height: 16),
          Text('Hours', style: context.type.titleMedium),
          const SizedBox(height: 10),
          _HoursOf(project, people: true),
          if (helped > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _Facts([
                'The agents worked ${w.duration(helped)} on it this week. '
                    'That isn’t in the budget.',
              ]),
            ),
          if (until != null && !plan.delivered)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                short
                    ? 'At this pace the budget runs out on '
                          '${StintCrew.dayOf(until)}, before the end.'
                    : 'At this pace the budget lasts until '
                          '${StintCrew.dayOf(until)}.',
                style: context.quietStyle.copyWith(
                  color: short ? context.ink.danger : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Widget _measured760(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: child,
  ),
);

/// A project's tasks by their state, what waits for Maya first.
class _RoomTasks extends StatelessWidget {
  const _RoomTasks(this.project);
  final String project;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final tasks = {
      for (final stage in const [
        Stage.needsYou,
        Stage.working,
        Stage.todo,
        Stage.done,
      ])
        stage: [
          for (final task in c.data.tasks)
            if (task.project == project && crew.stageOf(task) == stage) task,
        ]..sort((a, b) => a.due.compareTo(b.due)),
    };
    final add = FrostedButton.glass(
      icon: const Icon(LucideIcons.plus),
      onPressed: () => context.host.create(project: project),
      child: Text(w.newTask),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                w.openTaskCount(c.openTasksIn(project)),
                style: context.type.labelMedium,
              ),
            ),
            add,
          ],
        ),
        if (tasks.values.every((of) => of.isEmpty))
          FrostedEmptyState(title: Text(w.noTasks))
        else
          for (final MapEntry(key: stage, value: of) in tasks.entries)
            if (of.isNotEmpty)
              FrostedListSection(
                title: Text(_stageName(stage)),
                aside: Text(w.number(of.length)),
                hairlines: true,
                rows: [for (final task in of) _TaskLine(task, from: project)],
              ),
      ],
    );
  }
}

String _stageName(Stage stage) => switch (stage) {
  Stage.todo => 'To do',
  Stage.working => 'In work',
  Stage.needsYou => 'Needs you',
  Stage.done => 'Done',
};

RawWorkState _workOf(Stage stage) => switch (stage) {
  Stage.todo => RawWorkState.waiting,
  Stage.working => RawWorkState.working,
  Stage.needsYou => RawWorkState.needsYou,
  Stage.done => RawWorkState.done,
};

/// A task in a list: its state, its name, what goes on or when it is due, and
/// who does it.
class _TaskLine extends StatelessWidget {
  const _TaskLine(this.task, {this.from});
  final Task task;

  /// The project's room it is listed in, where its page leads back to.
  final String? from;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = crew.c.words;
    return FrostedListTile(
      leading: FrostedWorkMark(state: _workOf(crew.stageOf(task))),
      title: Text(w.text(task.title)),
      meta: Text(crew.doingOf(task.id) ?? StintCrew.dayOf(task.due)),
      action: _GiveTo(task),
      onPressed: () => context.host.open(task, from: from),
    );
  }
}

/// Who does a task; a press gives it to somebody else.
class _GiveTo extends StatelessWidget {
  const _GiveTo(this.task);
  final Task task;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, who = task.assignee;
    return Builder(
      builder: (anchor) => FrostedPressable(
        onPressed: () async {
          final to = await FrostedMenu.show<String>(
            anchor,
            semanticLabel: 'Give this task to',
            items: [
              for (final id in [
                for (final agent in agents) agent.id,
                for (final person in team) person.id,
              ])
                FrostedMenuItem(
                  id,
                  Text(c.personName(id)),
                  leading: _Face(id, size: 24),
                  checked: id == who,
                ),
            ],
          );
          if (to != null) await crew.give(task, to);
        },
        radius: 14,
        semanticLabel:
            '${c.personName(who)} does this. Give it to somebody else',
        excludeChild: true,
        child: _Face(who, size: 28),
      ),
    );
  }
}

/// A project's files in their folders, and the one chosen beside them.
class _RoomFiles extends StatefulWidget {
  const _RoomFiles(this.project);
  final String project;

  @override
  State<_RoomFiles> createState() => _RoomFilesState();
}

class _RoomFilesState extends State<_RoomFiles> {
  late final files = {
    for (final file in context.host.c.crew.filesOf(widget.project))
      '${file.folder}/${file.name}': file,
  };
  late final folders = {for (final file in files.values) file.folder};
  late final tree = RawTreeController<String>(
    roots: folders.toList(),
    childrenOf: (node) => [
      for (final MapEntry(key: path, value: file) in files.entries)
        if (file.folder == node) path,
    ],
    expanded: folders,
  );
  late String? chosen = files.keys.firstOrNull;

  @override
  void dispose() {
    tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.crew;
    if (files.isEmpty) {
      return const FrostedEmptyState(
        title: Text('No files yet'),
        body: Text('Files added to the project’s tasks and talk stand here.'),
      );
    }
    final wide = MediaQuery.sizeOf(context).width >= 900 && !largeText(context);
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          for (final folder in folders)
            FrostedListSection(
              title: Text(folder),
              hairlines: true,
              rows: [
                for (final file in files.values)
                  if (file.folder == folder)
                    FrostedListTile(
                      leading: FrostedIconMark(
                        Icon(_fileIcon(file.kind)),
                        size: FrostedMarkSize.small,
                        quiet: true,
                      ),
                      title: Text(file.name),
                      meta: Text(_added(context, file)),
                      opensInPlace: true,
                      onPressed: () => _open(context, file),
                    ),
              ],
            ),
        ],
      );
    }
    final file = files[chosen]!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 20,
      children: [
        SizedBox(
          width: 360,
          child: FrostedCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: FrostedTreeView<String>(
              controller: tree,
              semanticLabel: 'Files',
              labelOf: (node) => files[node]?.name ?? node,
              leadingOf: (node) => Icon(switch (files[node]) {
                final file? => _fileIcon(file.kind),
                null => LucideIcons.folder,
              }),
              onActivate: (node) {
                if (files.containsKey(node)) setState(() => chosen = node);
              },
            ),
          ),
        ),
        Expanded(child: _FileCard(file, key: ValueKey(chosen))),
      ],
    );
  }

  static String _added(BuildContext context, ProjectFile file) {
    final crew = context.crew;
    return '${crew.shortName(file.who)} · ${crew.stamp(file.at)}';
  }

  static void _open(BuildContext context, ProjectFile file) {
    if (_plateOf(file) case final i?) {
      showFrostedImageViewer(context, images: _plates, initialIndex: i);
      return;
    }
    FrostedSheet.show<void>(
      context,
      title: file.name,
      builder: (_) => [_FileCard(file, bare: true)],
    );
  }
}

IconData _fileIcon(FileKind kind) => switch (kind) {
  FileKind.text => LucideIcons.fileText,
  FileKind.map => LucideIcons.map,
  FileKind.plate => LucideIcons.image,
  FileKind.sheet => LucideIcons.fileSpreadsheet,
};

// The painted picture a file is, if it is one of Noor's plates.
int? _plateOf(ProjectFile file) {
  if (file.kind != FileKind.plate) return null;
  final at = _plates.indexWhere((plate) => plate.title == file.name);
  return at < 0 ? null : at;
}

/// A file: what it shows, who added it and when.
class _FileCard extends StatelessWidget {
  const _FileCard(this.file, {super.key, this.bare = false});
  final ProjectFile file;
  final bool bare;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, plate = _plateOf(file);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (plate != null)
          AspectRatio(
            aspectRatio: 4 / 3,
            child: FrostedThumbnail(images: _plates, index: plate),
          )
        else if (file.name == 'Introduction')
          _Well(
            padding: const EdgeInsets.all(18),
            child: Text(
              introduction
                  .where((s) => s.$1 != Cut.fresh)
                  .map((s) => s.$2)
                  .join(),
              style: context.type.bodyMedium.copyWith(height: 1.55),
            ),
          )
        else
          _Well(
            padding: const EdgeInsets.symmetric(vertical: 44),
            child: Icon(
              _fileIcon(file.kind),
              size: 40,
              color: context.ink.textTertiary,
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            if (!bare)
              Semantics(
                header: true,
                child: Text(file.name, style: context.type.titleLarge),
              ),
            _Facts([
              'Added by ${crew.c.personName(file.who)}',
              crew.stamp(file.at),
            ]),
          ],
        ),
      ],
    );
    return bare ? content : FrostedCard(child: content);
  }
}
