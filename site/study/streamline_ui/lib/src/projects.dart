part of '../stint_streamline.dart';

extension _Projects on _WorkspaceState {
  /// The projects or the team. On a tablet the room of the [open] one stands
  /// beside them.
  Widget overview({String? open}) => _Page(
    title: w.projects,
    acts: [?searchAct, _begins(w.newProject, newProject)],
    views: Builder(
      builder: (context) => kit.views(
        context,
        StudioViews(
          label: w.projects,
          names: [w.projects, w.team],
          open: c.projectView.index,
          onChanged: (i) => c.showProjects(ProjectView.values[i]),
        ),
        wide: true,
      ),
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : _ProjectGroups(open: open),
    ),
  );
}

/// The projects under way in one group, the ones delivered in another.
class _ProjectGroups extends StatelessWidget {
  const _ProjectGroups({this.open});

  final String? open;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
    final plans = [
      for (final project in c.everyProject) ?c.data.plans[project.id],
    ];
    Widget group(String title, Iterable<ProjectPlan> plans) => kit.list(
      context,
      title: title,
      rows: [
        for (final plan in plans)
          _ProjectLine(plan, isOpen: plan.project == open),
      ],
    );
    final now = group(
      w.taskStage(Stage.working),
      plans.where((plan) => !plan.delivered),
    );
    final delivered = plans.where((plan) => plan.delivered);
    if (delivered.isEmpty) return now;
    final done = group(w.stageName(ProjectStage.delivered), delivered);
    return kit.halves(context)
        ? kit.beside(now, done, shares: (3, 2))
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 18,
            children: [now, done],
          );
  }
}

/// A project at a glance: its hours on the way through its budget, when it is
/// due, and how much in it waits for Maya.
class _ProjectLine extends StatelessWidget {
  const _ProjectLine(this.plan, {required this.isOpen});

  final ProjectPlan plan;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final kit = context.kit, over = used > plan.budget && !plan.delivered;
    return StintRowSemantics(
      onTap: () => context.host.openRoom(id),
      label: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
      child: StreamlineListTile(
        selected: isOpen,
        onTap: () => context.host.openRoom(id),
        leading: ExcludeSemantics(child: _ProjectTile(id, size: 36)),
        // Beside the name: every bar under it is as long as the others.
        title: Row(
          spacing: 8,
          children: [
            Expanded(child: Text(c.projectName(id))),
            if (needs > 0)
              ExcludeSemantics(child: kit.badge(needs, w.waitingForYou(needs))),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              [
                if (plan.delivered)
                  w.shortDate(plan.end)
                else ...[
                  w.stageName(plan.stage),
                  w.shortDate(plan.end),
                ],
                w.usedOfBudget(used, plan.budget),
              ].join(w.dot),
            ),
            if (!plan.delivered)
              ExcludeSemantics(
                child: _Way(
                  plan.budget == 0 ? 0 : math.min(1, used / plan.budget),
                  color: over ? context.colors.red : _projectColor(context, id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// How far a project is on its line: the way behind it in the line's enamel.
class _Way extends StatelessWidget {
  const _Way(this.at, {required this.color});

  final double at;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 8,
    width: double.infinity,
    child: CustomPaint(
      painter: _DayBarPainter(
        track: context.colors.ink.withValues(alpha: .13),
        parts: [(0, at, color)],
        direction: Directionality.of(context),
      ),
    ),
  );
}
