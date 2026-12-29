part of '../stint_studio.dart';

extension _Projects on _WorkspaceState {
  /// The studio's projects, each a track with the hours recorded of its budget,
  /// or the team.
  Widget overview() => _Page(
    title: w.projects,
    acts: [
      if (context.isPhone)
        kit.signButton(context, StudioSign.add, w.newProject, newProject)
      else
        kit.button(
          context,
          w.newProject,
          newProject,
          sign: kit.sign(StudioSign.add),
        ),
      ?searchAct,
    ],
    views: _ViewTabs(
      key: projectTabs,
      label: w.projects,
      open: c.projectView.index,
      onChanged: (i) => c.showProjects(ProjectView.values[i]),
      names: [w.projects, w.team],
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectList(),
    ),
  );
}

class _ProjectList extends StatelessWidget {
  const _ProjectList();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = context.crew.c, w = c.words;
    final plans = [
      for (final project in c.everyProject) ?c.data.plans[project.id],
    ];
    final running = plans.where((plan) => !plan.delivered).toList();
    final delivered = plans.where((plan) => plan.delivered).toList()
      ..sort((a, b) => b.end.compareTo(a.end));
    if (plans.isEmpty) {
      return kit.empty(
        context,
        title: w.nothingHere,
        act: w.newProject,
        sign: StudioSign.project,
        onAct: context.host.newProject,
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 860;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: StudioSpacing.regular,
          children: [
            for (final (title, plans) in [
              (null, running),
              (w.stageName(ProjectStage.delivered), delivered),
            ])
              if (plans.isNotEmpty)
                kit.list(
                  context,
                  title: title,
                  rows: [
                    for (final plan in plans) _ProjectTrack(plan, wide: wide),
                  ],
                ),
          ],
        );
      },
    );
  }
}

/// A project as a track: its hours light up along its budget, what has run past
/// it in red.
class _ProjectTrack extends StatelessWidget {
  const _ProjectTrack(this.plan, {required this.wide});

  final ProjectPlan plan;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    final t = context.studioTheme, text = kit.text(context);
    final id = plan.project, used = c.minutesOn(id), unread = crew.needsIn(id);
    final over = used > plan.budget;
    final hours = Text(
      w.usedOfBudget(used, plan.budget),
      textAlign: wide ? TextAlign.end : TextAlign.start,
      style: text.quiet.copyWith(
        color: over ? t.colors.dangerLegend : t.colors.onDisplay,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final meter = _Share(
      used,
      plan.budget,
      thickness: wide ? 14 : 10,
      segments: wide ? 28 : 24,
    );
    final stage = plan.delivered
        ? w.shortDate(plan.end)
        : w.stageName(plan.stage);
    return _Track(
      leading: _ProjectMark(id, small: !wide),
      onPressed: () => context.host.openRoom(id),
      words: wide
          ? Row(
              spacing: StudioSpacing.regular,
              children: [
                Expanded(
                  flex: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      Text(c.projectName(id), style: text.row),
                      Text(c.clientName(plan.client), style: text.quiet),
                    ],
                  ),
                ),
                Expanded(
                  flex: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      Text(w.stageName(plan.stage), style: text.row),
                      Text(
                        '${w.due} ${w.shortDate(plan.end)}',
                        style: text.quiet,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 24,
                  child: Semantics(
                    label: teamWords(context, id),
                    child: ExcludeSemantics(
                      child: TeamFaces(
                        ['maya', ...crew.roomOf(id).members],
                        size: 26,
                        gap: 4,
                        face: (who) => _Face(who, size: 26),
                        more: (count) => _Face.more(count, size: 26),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 30,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 5,
                    children: [meter, hours],
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [
                Text(c.projectName(id), style: text.row),
                meter,
                Wrap(
                  spacing: 6,
                  children: [
                    Text(stage, style: text.quiet),
                    hours,
                  ],
                ),
              ],
            ),
      trailing: SizedBox(
        width: wide ? 34 : null,
        child: unread > 0
            ? Align(
                widthFactor: 1,
                alignment: AlignmentDirectional.centerEnd,
                child: kit.badge(unread, w.waitingForYou(unread)),
              )
            : null,
      ),
    );
  }
}
