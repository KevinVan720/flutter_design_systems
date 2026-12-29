part of '../stint_sketch.dart';

extension _Projects on _WorkspaceState {
  /// The projects as cards on the page, or the team.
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
    views: _Tabs<ProjectView>(
      key: projectTabs,
      label: w.projects,
      value: c.projectView,
      onChanged: c.showProjects,
      tabs: [
        (ProjectView.projects, w.projects, null),
        (ProjectView.team, w.team, null),
      ],
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectCards(),
    ),
  );
}

/// The projects under way as cards, the ones delivered in a list under them.
class _ProjectCards extends StatelessWidget {
  const _ProjectCards();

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
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final across = width >= 900
            ? 3
            : width >= 560
            ? 2
            : 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            // A line of cards fills the page's width, however many are in it.
            for (var i = 0; i < under.length; i += across)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [
                    for (final plan in under.skip(i).take(across))
                      Expanded(child: _ProjectCard(plan)),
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

/// A project on a card: its sign, how far it is, how much of its time is used, and
/// who is on it.
class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final t = context.sketchTheme.textTheme, text = context.kit.text(context);
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final name = c.projectName(id);
    return SketchCard(
      onTap: () => context.host.openRoom(id),
      semanticLabel: [
        name,
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
        teamWords(context, id),
      ].join(w.listSeparator),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: SketchSpacing.regular,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SketchSpacing.medium,
              children: [
                _ProjectMark(id),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: t.headline),
                      Facts([c.clientName(plan.client), w.shortDate(plan.end)]),
                    ],
                  ),
                ),
                if (needs > 0) _Count(needs),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                // Side by side while neither breaks a word.
                RawBesideOrUnder(
                  spacing: SketchSpacing.small,
                  end: Text(
                    w.usedOfBudget(used, plan.budget),
                    style: used > plan.budget
                        ? text.small.copyWith(color: text.bad)
                        : text.small,
                  ),
                  child: Text(w.stageName(plan.stage), style: text.row),
                ),
                SketchProgressBar(
                  value: (used / math.max(1, plan.budget)).clamp(0, 1),
                  color: _projectOf(context, id).$2,
                ),
              ],
            ),
            TeamFaces(
              ['maya', ...crew.roomOf(id).members],
              size: 28,
              gap: 6,
              face: (who) => _Face(who, size: 28),
              more: (count) => _Face.more(count, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}
