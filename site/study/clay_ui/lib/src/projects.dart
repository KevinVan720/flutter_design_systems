part of '../stint_clay.dart';

extension _Projects on _WorkspaceState {
  /// The projects, a lump of its own clay for each, or the team.
  Widget overview() => _Page(
    topBar: _barOf(
      context,
      title: w.projects,
      acts: [
        ?searchAct,
        // A phone begins one beside its bar.
        if (!context.isPhone)
          kit.button(
            context,
            w.newProject,
            newProject,
            sign: kit.sign(StudioSign.add),
          ),
      ],
      under: _Switch(
        key: projectTabs,
        open: c.projectView.index,
        onChanged: (i) => c.showProjects(ProjectView.values[i]),
        tabs: [Text(w.projects), Text(w.team)],
      ),
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectPieces(),
    ),
  );
}

/// The projects under way, a piece for each; the ones delivered under them,
/// pressed flat.
class _ProjectPieces extends StatelessWidget {
  const _ProjectPieces();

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
        final across = (box.maxWidth ~/ (300 * scale)).clamp(1, 3);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ClaySpacing.regular,
          children: [
            for (var from = 0; from < under.length; from += across)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: ClaySpacing.regular,
                  children: [
                    for (var i = from; i < from + across; i++)
                      Expanded(
                        child: i < under.length
                            ? _ProjectPiece(under[i])
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
            if (delivered.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: ClaySpacing.regular),
                child: kit.settled(
                  kit.list(
                    context,
                    title: w.stageName(ProjectStage.delivered),
                    rows: [for (final plan in delivered) ProjectRow(plan)],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A project at a glance, in its own clay: whose it is, how far, its hours, who
/// is on it, and how much in it waits for Maya.
class _ProjectPiece extends StatelessWidget {
  const _ProjectPiece(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final colors = context.clayTheme.colors;
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final (icon, tint) = _markOf(context, id);
    final fill = colors.tint(tint), ink = colors.onColor(fill);
    final quiet = text.quiet.copyWith(color: ink);
    return ClayCard(
      color: fill,
      semanticLabel: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
        teamWords(context, id),
      ].join(w.listSeparator),
      onTap: () => context.host.openRoom(id),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: ClaySpacing.medium,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(icon, size: 22, color: ink),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.projectName(id),
                        style: text.title.copyWith(color: ink),
                      ),
                      Text(c.clientName(plan.client), style: quiet),
                    ],
                  ),
                ),
                if (needs > 0) kit.badge(needs, w.waitingForYou(needs)),
              ],
            ),
            const SizedBox(height: ClaySpacing.roomy),
            Text(
              w.usedOfBudget(used, plan.budget),
              style: text.row.copyWith(color: ink),
            ),
            const SizedBox(height: ClaySpacing.small),
            ClayProgressBar(
              value: plan.budget == 0
                  ? 0
                  : (used / plan.budget).clamp(0.0, 1.0),
              color: used > plan.budget ? colors.danger : null,
            ),
            const SizedBox(height: ClaySpacing.roomy),
            const Spacer(),
            WordsAndTeam(
              words: Text(
                '${w.stageName(plan.stage)}\n'
                '${w.due} ${w.shortDate(plan.end)}',
                style: quiet,
              ),
              spacing: ClaySpacing.medium,
              atFoot: true,
              team: TeamFaces(
                ['maya', ...crew.roomOf(id).members],
                size: 28,
                gap: -4,
                face: (who) => _Face(who, size: 28),
                more: (count) => _Face.more(count, size: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
