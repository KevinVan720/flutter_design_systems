part of '../stint_comic.dart';

extension _Projects on _WorkspaceState {
  /// The projects as covers on a rack, or the team.
  Widget overview() => _Page(
    title: w.projects,
    acts: [
      if (context.isPhone)
        _IconAct(icon: LucideIcons.plus, label: w.newProject, act: newProject)
      else
        ComicButton(
          icon: const Icon(LucideIcons.plus),
          onPressed: newProject,
          child: Text(w.newProject),
        ),
      ?searchAct,
    ],
    under: ComicTabBar(
      key: projectTabs,
      semanticLabel: w.projects,
      selectedIndex: c.projectView.index,
      onTap: (i) => c.showProjects(ProjectView.values[i]),
      tabs: [w.projects, w.team],
    ),
    body: WhenReady(
      this,
      builder: (_) =>
          c.projectView == ProjectView.team ? const TeamList() : const _Rack(),
    ),
  );
}

/// The projects under way as covers, the ones delivered in a list under them.
class _Rack extends StatelessWidget {
  const _Rack();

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
          spacing: ComicSpace.gap,
          children: [
            // A tier fills the page's width, however many covers are in it.
            for (var i = 0; i < under.length; i += across)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: ComicSpace.gap,
                  children: [
                    for (final plan in under.skip(i).take(across))
                      Expanded(child: _Cover(plan)),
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

/// A project as an issue's cover: its sign on a print of its ink, how far it is
/// in the caption, its name as the title, and what waits for Maya as a burst.
class _Cover extends StatelessWidget {
  const _Cover(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, text = context.kit.text(context);
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final (icon, color) = _projectOf(context, id);
    final name = c.projectName(id);
    return ComicPanel(
      bleed: true,
      onPressed: () => context.host.openRoom(id),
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
          children: [
            _Print(
              color: color,
              child: SizedBox(
                height: 116,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: _Star(
                        size: 92,
                        fill: t.colors.paper,
                        child: Icon(icon, size: 40, color: t.colors.onPaper),
                      ),
                    ),
                    PositionedDirectional(
                      top: 0,
                      start: 0,
                      child: ComicCaption(Text(w.stageName(plan.stage))),
                    ),
                    if (needs > 0)
                      PositionedDirectional(
                        top: ComicSpace.close,
                        end: ComicSpace.close,
                        child: ComicPop(w.number(needs)),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(ComicSpace.gap),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ComicSpace.near,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: _lettered(context, name, 24)),
                      Facts([c.clientName(plan.client), w.shortDate(plan.end)]),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ComicSpace.tight,
                    children: [
                      ComicBar(
                        value: used,
                        of: math.max(1, plan.budget),
                        height: 18,
                      ),
                      Text(
                        w.usedOfBudget(used, plan.budget),
                        style: used > plan.budget
                            ? text.small.copyWith(color: text.bad)
                            : text.small,
                      ),
                    ],
                  ),
                  TeamFaces(
                    ['maya', ...crew.roomOf(id).members],
                    size: 28,
                    gap: ComicSpace.tight,
                    face: (who) => _Face(who, size: 28),
                    more: (count) => _Face.more(count, size: 28),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
