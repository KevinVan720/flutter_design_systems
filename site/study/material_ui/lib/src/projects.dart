part of '../stint_material.dart';

extension _Projects on _WorkspaceState {
  /// The projects as cards, or the team.
  Widget overview() => _Page(
    title: w.projects,
    acts: [_SignAct(StudioSign.add, w.newProject, newProject), ?searchAct],
    under: kit.views(
      context,
      StudioViews(
        label: w.projects,
        names: [w.projects, w.team],
        open: c.projectView.index,
        onChanged: (i) => c.showProjects(ProjectView.values[i]),
      ),
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectCards(),
    ),
  );
}

/// The projects under way, a card for each; the ones delivered under them.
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
        final across = (width / 300).floor().clamp(1, 3);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 32,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                for (var i = 0; i < under.length; i += across)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        for (var j = i; j < i + across; j++)
                          Expanded(
                            child: j < under.length
                                ? _ProjectCard(under[j])
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  ),
              ],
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

/// A project at a glance: how far it is, its hours, until when, who is on it,
/// and what waits for Maya in it.
class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), type = context.type;
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    return Semantics(
      button: true,
      label: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
      onTap: () => context.host.openRoom(id),
      excludeSemantics: true,
      child: Card(
        child: InkWell(
          onTap: () => context.host.openRoom(id),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    _ProjectMark(id),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.projectName(id), style: type.titleMedium),
                          Facts([c.clientName(plan.client)]),
                        ],
                      ),
                    ),
                    if (needs > 0)
                      context.kit.badge(needs, w.waitingForYou(needs)),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        w.stageName(plan.stage),
                        style: type.labelLarge,
                      ),
                    ),
                    Text(w.shortDate(plan.end), style: text.small),
                  ],
                ),
                const SizedBox(height: 8),
                _Spent(used, of: plan.budget),
                const SizedBox(height: 8),
                Text(w.usedOfBudget(used, plan.budget), style: text.small),
                const Spacer(),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final who in ['maya', ...crew.roomOf(id).members])
                      _Face(who, size: 28),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
