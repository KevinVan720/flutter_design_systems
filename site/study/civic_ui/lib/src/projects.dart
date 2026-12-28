part of '../stint_civic.dart';

extension _Projects on _WorkspaceState {
  /// The projects, what there is to know of each in words, or the team.
  Widget overview() => _Page(
    title: w.projects,
    acts: [
      ?searchAct,
      if (context.isPhone)
        _Sign(LucideIcons.plus, label: w.newProject, onPressed: newProject)
      else
        kit.button(
          context,
          w.newProject,
          newProject,
          sign: kit.sign(StudioSign.add),
        ),
    ],
    under: _Tabs(
      key: projectTabs,
      open: c.projectView.index,
      onChanged: (i) => c.showProjects(ProjectView.values[i]),
      tabs: [(w.projects, null, null), (w.team, null, null)],
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectCards(),
    ),
  );
}

/// The projects under way, a card for each; the ones delivered in rows under
/// them.
class _ProjectCards extends StatelessWidget {
  const _ProjectCards();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = context.crew.c, w = c.words;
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
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CivicSpacing.s32,
        children: [
          _Grid(
            across:
                (box.maxWidth ~/
                        (300 * MediaQuery.textScalerOf(context).scale(1)))
                    .clamp(1, 3),
            [for (final plan in under) _ProjectCard(plan)],
          ),
          if (delivered.isNotEmpty)
            kit.list(
              context,
              title: w.stageName(ProjectStage.delivered),
              rows: [for (final plan in delivered) ProjectRow(plan)],
            ),
        ],
      ),
    );
  }
}

/// What there is to know of a project, name by name, as a public record tells
/// it.
class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    return CivicCard(
      style: const CivicStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero)),
      semanticLabel: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
      onPressed: () => context.host.openRoom(id),
      child: Padding(
        padding: EdgeInsets.all(_inset(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CivicSpacing.s12,
          children: [
            _LinkWords(
              c.projectName(id),
              style: context.kit.text(context).title,
            ),
            // The same facts for each, so that they stand on the same lines.
            SizedBox(
              height: 28 * MediaQuery.textScalerOf(context).scale(1),
              child: _Fact(
                w.needsYou,
                needs > 0
                    ? Align(
                        alignment: AlignmentDirectional.topStart,
                        child: CivicTag(
                          label: Text(w.questionCount(needs)),
                          tone: CivicTone.warning,
                        ),
                      )
                    : const Text('–'),
              ),
            ),
            for (final (name, value) in [
              (w.client, c.clientName(plan.client)),
              (w.stage, w.stageName(plan.stage)),
              (w.due, w.shortDate(plan.end)),
              (w.hoursSeries, w.usedOfBudget(used, plan.budget)),
              (
                w.people,
                [
                  for (final who in ['maya', ...crew.roomOf(id).members])
                    crew.shortName(who),
                ].join(w.listSeparator),
              ),
            ])
              _Fact(name, Text(value)),
          ],
        ),
      ),
    );
  }
}
