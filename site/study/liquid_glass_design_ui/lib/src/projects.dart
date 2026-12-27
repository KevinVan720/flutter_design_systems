part of '../stint_liquid_glass_design.dart';

extension _Projects on _WorkspaceState {
  /// The projects as Reminders lists its lists, or the team.
  Widget overview() {
    final team = c.projectView == ProjectView.team;
    return _Page(
      title: w.projects,
      most: 760,
      acts: [_SignKey(StudioSign.add, label: w.newProject, onPressed: newProject), ?searchAct],
      body: WhenReady(
        this,
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            kit.views(
              context,
              StudioViews(
                label: w.projects,
                names: [w.projects, w.team],
                open: c.projectView.index,
                onChanged: (i) => c.showProjects(ProjectView.values[i]),
              ),
              wide: context.isPhone,
            ),
            if (team) const TeamList() else const _ProjectList(),
          ],
        ),
      ),
    );
  }
}

class _ProjectList extends StatelessWidget {
  const _ProjectList();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
    final plans = [for (final project in c.everyProject) ?c.data.plans[project.id]];
    if (plans.isEmpty) {
      return kit.empty(context, title: w.nothingHere, act: w.newProject, sign: StudioSign.projects, onAct: context.host.newProject);
    }
    final under = plans.where((plan) => !plan.delivered).toList(), delivered = plans.where((plan) => plan.delivered).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        kit.list(context, rows: [for (final plan in under) _ProjectLine(plan)]),
        if (delivered.isNotEmpty) kit.list(context, title: w.stageName(ProjectStage.delivered), rows: [for (final plan in delivered) ProjectRow(plan)]),
      ],
    );
  }
}

/// A project in the list: whose it is and how far, its hours against its budget in a thin bar, and how much in it waits for Maya.
class _ProjectLine extends StatelessWidget {
  const _ProjectLine(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final (_, hue) = _projectSign(context, id);
    return GlassListRow(
      leading: kit.projectMark(context, id),
      title: Row(
        spacing: 8,
        children: [
          Expanded(child: Text(c.projectName(id))),
          if (needs > 0) _Count(needs, label: w.waitingForYou(needs)),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 7,
        children: [
          Text(w.metaLine([w.stageName(plan.stage), w.usedOfBudget(used, plan.budget)])),
          ExcludeSemantics(
            child: SizedBox(
              height: 4,
              child: CustomPaint(
                painter: _Share(plan.budget == 0 ? 0 : used / plan.budget, _Ink.fill.at(context), (used > plan.budget ? _Ink.red : hue).at(context), Directionality.of(context)),
              ),
            ),
          ),
        ],
      ),
      accessory: GlassRowAccessory.chevron,
      onTap: () => context.host.openRoom(id),
      semanticLabel: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
    );
  }
}

/// How much of something is used, as a thin line.
class _Share extends CustomPainter {
  const _Share(this.share, this.track, this.ink, this.way);

  final double share;
  final Color track, ink;
  final TextDirection way;

  @override
  void paint(Canvas canvas, Size size) {
    final all = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2)), wide = math.max(size.height, size.width * share.clamp(0, 1));
    canvas.drawRRect(all, Paint()..color = track);
    if (share <= 0) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(way == TextDirection.rtl ? size.width - wide : 0, 0, wide, size.height), Radius.circular(size.height / 2)),
      Paint()..color = ink,
    );
  }

  @override
  bool shouldRepaint(_Share old) => old.share != share || old.ink != ink || old.track != track || old.way != way;
}
