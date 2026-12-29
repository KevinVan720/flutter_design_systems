part of '../stint_ant_design.dart';

extension _Projects on _WorkspaceState {
  /// The projects as cards, or the team.
  Widget overview() {
    final tabs = AntTabs(
      semanticLabel: w.projects,
      selectedIndex: c.projectView.index,
      onChanged: (i) => c.showProjects(ProjectView.values[i]),
      tabs: [
        AntTab(label: w.projects),
        AntTab(label: w.team),
      ],
    );
    return _Page(
      bar: _barOf(
        context,
        title: w.projects,
        acts: [
          kit.signButton(context, StudioSign.add, w.newProject, newProject),
        ],
      ),
      under: ColoredBox(color: context.colors.container, child: tabs),
      head: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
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
    final room = context.isPhone ? 12.0 : 24.0;
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final across = (box.maxWidth ~/ (296 * scale)).clamp(1, 3);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: room,
          children: [
            for (var from = 0; from < under.length; from += across)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: room,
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
    return AntCard(
      semanticLabel: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
        teamWords(context, id),
      ].join(w.listSeparator),
      onPressed: () => context.host.openRoom(id),
      title: ExcludeSemantics(
        child: Row(
          spacing: 8,
          children: [
            kit.projectMark(context, id, small: true),
            Flexible(child: Text(c.projectName(id))),
            if (needs > 0) AntBadge(count: needs, semanticLabel: ''),
          ],
        ),
      ),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.isPhone ? 12 : 16,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.clientName(plan.client), style: text.row),
                Facts([
                  '${w.due} ${w.shortDate(plan.end)}',
                  w.openTaskCount(c.openTasksIn(id)),
                ]),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    AntTag(
                      hue: AntHue.blue,
                      child: Text(w.stageName(plan.stage)),
                    ),
                    Expanded(
                      child: Text(
                        w.usedOfBudget(used, plan.budget),
                        textAlign: TextAlign.end,
                        style: text.quiet,
                      ),
                    ),
                  ],
                ),
                AntProgress(
                  value: plan.budget == 0
                      ? 0
                      : (used / plan.budget).clamp(0.0, 1.0),
                  status: used > plan.budget
                      ? AntProgressStatus.exception
                      : AntProgressStatus.normal,
                  showInfo: false,
                ),
              ],
            ),
            AntAvatarGroup(
              dimension: 32,
              children: [
                for (final who in ['maya', ...crew.roomOf(id).members])
                  _Face(who, size: 32),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
