part of '../stint_retro_desktop.dart';

extension _Projects on _WorkspaceState {
  /// The projects as folders, or the team.
  Widget overview() => _Page(
    title: w.projects,
    acts: [
      if (context.isPhone)
        _IconAct(icon: LucideIcons.plus, label: w.newProject, act: newProject)
      else
        kit.button(
          context,
          w.newProject,
          newProject,
          sign: kit.sign(StudioSign.add),
        ),
      ?searchAct,
    ],
    views: _Views(
      key: projectTabs,
      label: w.projects,
      names: [w.projects, w.team],
      open: c.projectView.index,
      onChanged: (i) => c.showProjects(ProjectView.values[i]),
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _Folders(),
    ),
  );
}

/// The projects under way as folders in an icon view, the ones delivered in a
/// list under them.
class _Folders extends StatelessWidget {
  const _Folders();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
    final plans = [
      for (final project in c.everyProject) ?c.data.plans[project.id],
    ];
    if (plans.isEmpty) {
      return kit.empty(
        context,
        title: w.nothingHere,
        act: w.newProject,
        sign: StudioSign.project,
        onAct: context.host.newProject,
      );
    }
    final under = plans.where((plan) => !plan.delivered).toList();
    final delivered = plans.where((plan) => plan.delivered).toList();
    return LayoutBuilder(
      builder: (context, box) {
        final width = _Page.roomOf(context, box);
        final across = math.min(
          under.length,
          width >= 780
              ? 3
              : width >= 520
              ? 2
              : 1,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            if (under.isNotEmpty)
              RetroDesktopWell(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < under.length; i += across) ...[
                      if (i > 0) const _Rule(),
                      RetroDesktopEqualRow(
                        flex: [for (var j = 0; j < across; j++) 1],
                        children: [
                          for (var j = i; j < i + across; j++)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                border: j == i
                                    ? null
                                    : BorderDirectional(
                                        start: BorderSide(
                                          color: context.desk.colors.divider,
                                        ),
                                      ),
                              ),
                              child: j < under.length
                                  ? _Folder(under[j])
                                  : const SizedBox.shrink(),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            if (delivered.isNotEmpty)
              kit.list(
                context,
                title: w.stageName(ProjectStage.delivered),
                rows: [for (final plan in delivered) ProjectRow(plan)],
              ),
          ],
        );
      },
    );
  }
}

/// A project as a folder: its sign on it, its name under it as an icon's is,
/// then how full it is and who is on it.
class _Folder extends StatelessWidget {
  const _Folder(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final t = context.desk, text = context.kit.text(context);
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final name = c.projectName(id);
    final Widget inside = Builder(
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Column(
          spacing: 12,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                _FolderMark(id, size: 84),
                if (needs > 0)
                  PositionedDirectional(top: 4, end: -10, child: _Count(needs)),
              ],
            ),
            Column(
              children: [
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: context.desk.textTheme.head,
                ),
                Text(
                  [
                    c.clientName(plan.client),
                    w.stageName(plan.stage),
                  ].join(w.dot),
                  textAlign: TextAlign.center,
                  style: context.desk.textTheme.meta,
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                RetroDesktopLinearProgressIndicator(
                  label: Text(name),
                  quiet: true,
                  value: (used / math.max(1, plan.budget)).clamp(0, 1),
                ),
                Text(
                  w.usedOfBudget(used, plan.budget),
                  textAlign: TextAlign.center,
                  style: used > plan.budget
                      ? text.small.copyWith(
                          color: context.desk.colors.text,
                          fontWeight: FontWeight.w700,
                        )
                      : context.desk.textTheme.caption,
                ),
              ],
            ),
            Center(
              heightFactor: 1,
              child: TeamFaces(
                ['maya', ...crew.roomOf(id).members],
                size: 26,
                gap: 4,
                face: (who) => _Face(who, size: 26),
                more: (count) => _Face.more(count, size: 26),
              ),
            ),
          ],
        ),
      ),
    );
    return RetroDesktopPressable(
      onPressed: () => context.host.openRoom(id),
      inside: true,
      // Next to its neighbours in one panel, which would cut a ring round it.
      ringInside: true,
      label: [
        name,
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
        teamWords(context, id),
      ].join(w.listSeparator),
      builder: (_, states) => ExcludeSemantics(
        child: states.contains(WidgetState.pressed)
            ? RetroDesktopOnHighlight(
                child: ColoredBox(color: t.colors.highlight, child: inside),
              )
            : inside,
      ),
    );
  }
}
