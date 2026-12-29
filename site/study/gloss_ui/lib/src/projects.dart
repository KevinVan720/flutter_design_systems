part of '../stint_gloss.dart';

extension _ProjectPages on _WorkspaceState {
  /// The studio's projects, a folder each, or the team.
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
      builder: (_) =>
          c.projectView == ProjectView.team ? const TeamList() : const _Shelf(),
    ),
  );
}

class _Shelf extends StatelessWidget {
  const _Shelf();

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
    final running = plans.where((plan) => !plan.delivered).toList();
    final delivered = plans.where((plan) => plan.delivered).toList();
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        // Three in a row, or one under the other: two would leave a hole.
        final across = room >= 880 ? 3 : 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: GlossSpacing.large,
          children: [
            // Every one as high as the highest beside it.
            for (var i = 0; i < running.length; i += across)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: GlossSpacing.regular,
                  children: [
                    for (var j = i; j < i + across; j++)
                      Expanded(
                        child: j < running.length
                            ? _Project(running[j], flat: across == 1)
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

/// A project: its folder, whose it is, how much of its budget is in the tube, who is
/// on it and when it is due.
class _Project extends StatelessWidget {
  const _Project(this.plan, {required this.flat});

  final ProjectPlan plan;

  /// Whether the folder stands beside the words, over the width of a phone.
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    final t = context.glossTheme, text = kit.text(context);
    final id = plan.project, used = c.minutesOn(id), unread = crew.needsIn(id);
    final over = used > plan.budget;
    final wide = !context.isPhone && !largeText(context);
    final align = flat ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final lines = flat ? TextAlign.start : TextAlign.center;
    final folder = Stack(
      clipBehavior: Clip.none,
      children: [
        _Folder(id, width: flat ? 74 : 132),
        if (unread > 0)
          PositionedDirectional(
            top: flat ? 0 : 6,
            end: flat ? -8 : -6,
            child: kit.badge(unread, w.waitingForYou(unread)),
          ),
      ],
    );
    final words = Column(
      crossAxisAlignment: align,
      spacing: 2,
      children: [
        Text(c.projectName(id), textAlign: lines, style: t.textTheme.title),
        Text(
          [c.clientName(plan.client), w.stageName(plan.stage)].join(w.dot),
          textAlign: lines,
          style: text.quiet,
        ),
      ],
    );
    final budget = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        _Tube(used, plan.budget),
        Text(
          w.usedOfBudget(used, plan.budget),
          textAlign: lines,
          style: text.quiet.copyWith(
            color: over ? t.colors.danger : t.colors.text,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
    final people = Semantics(
      label: teamWords(context, id),
      child: ExcludeSemantics(
        child: Align(
          alignment: flat ? AlignmentDirectional.centerStart : Alignment.center,
          heightFactor: 1,
          child: TeamFaces(
            ['maya', ...crew.roomOf(id).members],
            size: 28,
            gap: 5,
            face: (who) => _Face(who, size: 28),
            more: (count) => _Face.more(count, size: 28),
          ),
        ),
      ),
    );
    final due = Text(
      '${w.due} ${w.shortDate(plan.end)}',
      textAlign: lines,
      style: text.small,
    );
    return MergeSemantics(
      child: RawButton(
        role: RawButtonRole.link,
        onPressed: () => context.host.openRoom(id),
        builder: (context, states, _) => GlossCard(
          padding: const EdgeInsets.all(4),
          child: _RowFace(
            states,
            child: Padding(
              padding: flat
                  ? const EdgeInsets.all(12)
                  : const EdgeInsets.fromLTRB(12, 14, 12, 12),
              child: flat
                  ? Row(
                      spacing: 18,
                      children: [
                        folder,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 8,
                            children: [words, budget],
                          ),
                        ),
                        if (wide)
                          SizedBox(
                            width: 268,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 8,
                              children: [people, due],
                            ),
                          ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(child: folder),
                        const SizedBox(height: 12),
                        words,
                        const SizedBox(height: 14),
                        budget,
                        const SizedBox(height: 14),
                        people,
                        const SizedBox(height: 8),
                        due,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
