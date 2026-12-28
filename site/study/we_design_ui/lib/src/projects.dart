part of '../stint_we_design.dart';

extension _Projects on _WorkspaceState {
  Widget overview() {
    final tabs = kit._tabs(
      context,
      StudioViews(
        label: w.projects,
        names: [w.projects, w.team],
        open: c.projectView.index,
        onChanged: (i) => c.showProjects(ProjectView.values[i]),
      ),
    );
    return _Page(
      bar: _barOf(
        context,
        title: w.projects,
        acts: [
          kit.signButton(context, StudioSign.add, w.newProject, newProject),
        ],
      ),
      under: tabs,
      head: Column(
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
                act: StudioAct.main,
                sign: kit.sign(StudioSign.add),
              ),
            ],
          ),
          Align(alignment: AlignmentDirectional.centerStart, child: tabs),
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

/// Every project: what is under way as a card with its tile, as a chat app
/// shows its small programs, and what is delivered as rows.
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
    final room = context.isPhone ? 12.0 : 16.0;
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final across = (box.maxWidth ~/ (320 * scale)).clamp(1, 3);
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
              Padding(
                padding: const EdgeInsets.only(top: 8),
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

class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    return WeCard(
      inset: true,
      semanticLabel: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
      onTap: () => context.host.openRoom(id),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                kit.projectMark(context, id),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.projectName(id), style: text.name),
                      Facts([
                        c.clientName(plan.client),
                        '${w.due} ${w.shortDate(plan.end)}',
                      ]),
                    ],
                  ),
                ),
                if (needs > 0) WeBadge(label: w.number(needs)),
              ],
            ),
            WeProgressBar(
              value: plan.budget == 0
                  ? 0
                  : (used / plan.budget).clamp(0.0, 1.0),
              style: used > plan.budget
                  ? WeStyle(
                      backgroundColor: WidgetStatePropertyAll(
                        context.colors.danger,
                      ),
                    )
                  : null,
            ),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Facts([
                    w.stageName(plan.stage),
                    w.usedOfBudget(used, plan.budget),
                  ]),
                ),
                _Members(['maya', ...crew.roomOf(id).members]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Who is on a project: small pictures side by side, and how many more.
class _Members extends StatelessWidget {
  const _Members(this.members);

  final List<String> members;

  @override
  Widget build(BuildContext context) {
    final more = members.length - 5;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 3,
      children: [
        for (final who in members.take(5)) _Face(who, size: 20),
        if (more > 0)
          Text(
            '+${context.words.number(more)}',
            style: context.kit.text(context).small,
          ),
      ],
    );
  }
}
