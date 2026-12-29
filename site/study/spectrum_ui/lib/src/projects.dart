part of '../stint_spectrum.dart';

extension _Projects on _WorkspaceState {
  /// The projects as cards, or the team.
  Widget overview() {
    final tabs = SpectrumTabs(
      semanticLabel: w.projects,
      selectedIndex: c.projectView.index,
      onChanged: (i) => c.showProjects(ProjectView.values[i]),
      tabs: [
        SpectrumTab(label: w.projects),
        SpectrumTab(label: w.team),
      ],
    );
    return _Page(
      bar: _barOf(
        context,
        title: w.projects,
        acts: [
          kit.signButton(context, StudioSign.add, w.newProject, newProject),
          ?searchAct,
        ],
      ),
      head: context.isPhone
          ? tabs
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                _Head(
                  title: w.projects,
                  acts: [
                    kit.button(
                      context,
                      w.newProject,
                      newProject,
                      sign: kit.sign(StudioSign.add),
                    ),
                  ],
                ),
                tabs,
              ],
            ),
      headStays: true,
      body: WhenReady(
        this,
        builder: (_) => c.projectView == ProjectView.team
            ? const TeamList()
            : const _ProjectCards(),
      ),
    );
  }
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
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final across = (box.maxWidth ~/ (296 * scale)).clamp(1, 3);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            for (var from = 0; from < under.length; from += across)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    for (var i = from; i < from + across; i++)
                      Expanded(
                        child: i < under.length
                            ? _ProjectCard(under[i])
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
            if (delivered.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: kit.list(
                  context,
                  title: w.stageName(ProjectStage.delivered),
                  rows: [for (final plan in delivered) ProjectRow(plan)],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A project at a glance: whose it is, how far, its hours, who is on it, and
/// how much in it waits for Maya.
class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    return SpectrumCard(
      variant: SpectrumCardVariant.secondary,
      size: SpectrumSize.l,
      semanticLabel: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
        teamWords(context, id),
      ].join(w.listSeparator),
      onPressed: () => context.host.openRoom(id),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                kit.projectMark(context, id, small: true),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(c.projectName(id), style: text.name),
                      Facts([c.clientName(plan.client)]),
                    ],
                  ),
                ),
                if (needs > 0) kit.badge(needs, w.waitingForYou(needs)),
              ],
            ),
            SpectrumMeter(
              size: SpectrumSize.s,
              labelText: w.hoursSeries,
              valueText: w.usedOfBudget(used, plan.budget),
              value: plan.budget == 0
                  ? 0
                  : (used / plan.budget).clamp(0.0, 1.0),
              tone: used > plan.budget
                  ? SpectrumTone.negative
                  : SpectrumTone.informative,
            ),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Facts([
                    w.stageName(plan.stage),
                    '${w.due} ${w.shortDate(plan.end)}',
                  ]),
                ),
                SpectrumAvatarGroup(
                  max: 4,
                  children: [
                    for (final who in ['maya', ...crew.roomOf(id).members])
                      _Face(who, size: 24),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
