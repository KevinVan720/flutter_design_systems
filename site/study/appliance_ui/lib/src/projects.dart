part of '../stint_appliance.dart';

extension _ProjectPages on _WorkspaceState {
  /// The studio's projects, each a dial with its hours on the scale of its
  /// budget, or the team.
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
          c.projectView == ProjectView.team ? const TeamList() : const _Dials(),
    ),
  );
}

class _Dials extends StatelessWidget {
  const _Dials();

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
          spacing: ApplianceSpacing.large,
          children: [
            // Every dial as high as the highest beside it.
            for (var i = 0; i < running.length; i += across)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: ApplianceSpacing.regular,
                  children: [
                    for (var j = i; j < i + across; j++)
                      Expanded(
                        child: j < running.length
                            ? _ProjectDial(
                                running[j],
                                flat: across == 1,
                                beside: room >= 640,
                              )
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

/// A project on a plate of its own: the dial with the hours it has used of its
/// budget, who is on it and when it is due.
class _ProjectDial extends StatelessWidget {
  const _ProjectDial(this.plan, {required this.flat, required this.beside});

  final ProjectPlan plan;

  /// Whether the dial stands beside the words, over the width of a phone.
  final bool flat;

  /// Whether who is on it has room beside the words of a flat one; otherwise it
  /// stands under them.
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    final t = context.applianceTheme, text = kit.text(context);
    final id = plan.project, used = c.minutesOn(id), unread = crew.needsIn(id);
    final over = used > plan.budget;
    final wide = !context.isPhone && !largeText(context);
    final dial = applianceGlass(
      t,
      padding: const EdgeInsets.all(12),
      child: Center(child: _Dial(used, plan.budget, width: flat ? 104 : 196)),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(c.projectName(id), style: text.name)),
            if (unread > 0) kit.badge(unread, w.waitingForYou(unread)),
          ],
        ),
        Text(
          [c.clientName(plan.client), w.stageName(plan.stage)].join(w.dot),
          style: text.quiet,
        ),
        Text(
          w.usedOfBudget(used, plan.budget),
          style: text.quiet.copyWith(
            color: over ? t.colors.danger : t.colors.text,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
    // The day stands under them: beside them, the last of eight had no room.
    final foot = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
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
        Text('${w.due} ${w.shortDate(plan.end)}', style: text.small),
      ],
    );
    return MergeSemantics(
      child: RawButton(
        role: RawButtonRole.link,
        onPressed: () => context.host.openRoom(id),
        builder: (context, states, _) => AppliancePanel(
          padding: const EdgeInsets.all(6),
          child: AnimatedApplianceSurface(
            decoration: _slot(t, states, radius: t.radiusPanel - 6),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: flat
                  ? Row(
                      spacing: 14,
                      children: [
                        SizedBox(width: 128, child: dial),
                        Expanded(
                          child: wide && !beside
                              ? Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: 10,
                                  children: [words, foot],
                                )
                              : words,
                        ),
                        if (wide && beside) SizedBox(width: 280, child: foot),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        dial,
                        const SizedBox(height: 14),
                        words,
                        const Spacer(),
                        const SizedBox(height: 14),
                        foot,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A dial on the glass: [used] of [budget] minutes round an arc open at its
/// foot, a needle at the end of them. Past the budget it is red.
class _Dial extends StatelessWidget {
  const _Dial(this.used, this.budget, {required this.width});

  final int used, budget;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, c = t.colors, w = context.words;
    String hours(int minutes) => w.duration((minutes / 60).round() * 60);
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width / 1.18,
        child: CustomPaint(
          painter: _DialPainter(
            share: used / math.max(1, budget),
            ink: c.onDisplay,
            slot: applianceDisplaySlot(c),
            over: c.danger,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
          // In a small one there is no room for the hours.
          child: width > 150
              ? MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.2,
                  child: Align(
                    alignment: const Alignment(0, .34),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          hours(used),
                          style: t.textTheme.display.copyWith(
                            height: 1.1,
                            color: c.onDisplay,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(hours(budget), style: _faint(t)),
                      ],
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.share,
    required this.ink,
    required this.slot,
    required this.over,
    required this.rtl,
  });

  final double share;
  final Color ink, slot, over;
  final bool rtl;

  // From the lower left round to the lower right.
  static const _from = math.pi * .8, _round = math.pi * 1.4;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final thick = size.width * .075;
    final center = Offset(size.width / 2, size.width / 2);
    final arc = Rect.fromCircle(
      center: center,
      radius: size.width / 2 - thick / 2,
    );
    Paint line(Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thick
      ..color = color;
    canvas.drawArc(arc, _from, _round, false, line(slot));
    final full = share > 1;
    final end = share.clamp(0, 1).toDouble();
    // Past the budget the arc keeps the budget's share in ink, the rest in red.
    final planned = full ? 1 / share : end;
    canvas.drawArc(arc, _from, _round * planned, false, line(ink));
    if (full) {
      canvas.drawArc(
        arc,
        _from + _round * planned,
        _round * (1 - planned),
        false,
        line(over),
      );
    }
    // The marks of the scale, inside the arc.
    final mark = Paint()
      ..color = ink.withValues(alpha: .5)
      ..strokeWidth = 1.5;
    for (var i = 0; i <= 10; i++) {
      final angle = _from + _round * i / 10;
      final way = Offset(math.cos(angle), math.sin(angle));
      final outer = size.width / 2 - thick - 5;
      canvas.drawLine(
        center + way * outer,
        center + way * (outer - (i % 5 == 0 ? 8 : 4)),
        mark,
      );
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.share != share ||
      old.ink != ink ||
      old.slot != slot ||
      old.over != over ||
      old.rtl != rtl;
}
