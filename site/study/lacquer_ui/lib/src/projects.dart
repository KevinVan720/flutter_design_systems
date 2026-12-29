part of '../stint_lacquer.dart';

extension _ProjectPages on _WorkspaceState {
  /// The studio's projects, each behind its door, or the team.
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
          : const _Corridor(),
    ),
  );
}

class _Corridor extends StatelessWidget {
  const _Corridor();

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
          spacing: LacquerSpacing.large,
          children: [
            // Every door as high as the highest beside it.
            for (var i = 0; i < running.length; i += across)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: LacquerSpacing.regular,
                  children: [
                    for (var j = i; j < i + across; j++)
                      Expanded(
                        child: j < running.length
                            ? _Door(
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

/// A project's door. The rays of the window over it are lit as far as its budget
/// is used; on it stands whose it is, who is on it and when it is due.
class _Door extends StatelessWidget {
  const _Door(this.plan, {required this.flat, required this.beside});

  final ProjectPlan plan;

  /// Whether the window stands beside the words, over the width of a phone.
  final bool flat;

  /// Whether who is on it has room beside the words of a flat one; otherwise it
  /// stands under them.
  final bool beside;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    final t = context.lacquerTheme, text = kit.text(context);
    final id = plan.project, used = c.minutesOn(id), unread = crew.needsIn(id);
    final over = used > plan.budget;
    final wide = !context.isPhone && !largeText(context);
    final window = _Fanlight(used, plan.budget, width: flat ? 116 : 228);
    final align = flat ? CrossAxisAlignment.start : CrossAxisAlignment.center;
    final lines = flat ? TextAlign.start : TextAlign.center;
    final name = Text(
      c.projectName(id),
      textAlign: lines,
      style: flat ? t.textTheme.heading : t.textTheme.title,
    );
    final words = Column(
      crossAxisAlignment: align,
      spacing: 3,
      children: [
        if (unread > 0 && flat)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: name),
              kit.badge(unread, w.waitingForYou(unread)),
            ],
          )
        else
          name,
        Text(
          [c.clientName(plan.client), w.stageName(plan.stage)].join(w.dot),
          textAlign: lines,
          style: text.quiet,
        ),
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
        builder: (context, states, _) => LacquerCard(
          ornament: flat
              ? LacquerCardOrnament.single
              : LacquerCardOrnament.full,
          padding: EdgeInsets.all(flat ? 8 : 14),
          child: _RowFace(
            states,
            child: Padding(
              padding: flat
                  ? const EdgeInsets.all(12)
                  : const EdgeInsets.fromLTRB(14, 20, 14, 16),
              child: flat
                  ? Row(
                      spacing: 18,
                      children: [
                        window,
                        Expanded(
                          child: wide && !beside
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 8,
                                  children: [words, people, due],
                                )
                              : words,
                        ),
                        if (wide && beside)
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
                  : Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(child: window),
                            const SizedBox(height: 20),
                            words,
                            const SizedBox(height: 16),
                            const Center(
                              child: SizedBox(width: 132, child: _TitleRule()),
                            ),
                            const SizedBox(height: 16),
                            people,
                            const SizedBox(height: 10),
                            due,
                          ],
                        ),
                        if (unread > 0)
                          PositionedDirectional(
                            top: 0,
                            end: 0,
                            child: kit.badge(unread, w.waitingForYou(unread)),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The half-round window over a door: [used] of [budget] minutes as rays from its
/// middle, lit from the start. Past the budget they are red.
class _Fanlight extends StatelessWidget {
  const _Fanlight(this.used, this.budget, {required this.width});

  final int used, budget;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, c = t.colors, w = context.words;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width / 2 + 3,
        child: CustomPaint(
          painter: _FanlightPainter(
            share: used / math.max(1, budget),
            lit: c.metal,
            dark: c.metal.withValues(alpha: .2),
            over: c.danger,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
          // In a small one there is no room for the hours.
          child: width > 150
              ? MediaQuery.withNoTextScaling(
                  child: Align(
                    alignment: const Alignment(0, .82),
                    child: SizedBox(
                      width: width * .32,
                      child: StintTitle(
                        w.duration((used / 60).round() * 60),
                        alignment: Alignment.center,
                        style: t.textTheme.title,
                      ),
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _FanlightPainter extends CustomPainter {
  const _FanlightPainter({
    required this.share,
    required this.lit,
    required this.dark,
    required this.over,
    required this.rtl,
  });

  final double share;
  final Color lit, dark, over;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2, hub = Offset(r, r);
    final rays = size.width > 150 ? 25 : 15, step = math.pi / rays;
    // The whole fan is the budget, or what was used where that is more.
    final brink = share > 1 ? 1 / share : share;
    for (var i = 0; i < rays; i++) {
      final at = (i + .5) / rays;
      final color = at <= brink
          ? lit
          : share > 1
          ? over
          : dark;
      final a = rtl ? -i * step : math.pi + i * step;
      final b = rtl ? a - step : a + step, gap = (b - a) * .14;
      final outer = r * (i.isEven ? .94 : .86), inner = r * .42;
      Offset on(double angle, double radius) =>
          hub + Offset.fromDirection(angle, radius);
      final from = a + gap, to = b - gap;
      canvas.drawPath(
        Path()
          ..moveTo(on(from, inner).dx, on(from, inner).dy)
          ..lineTo(on(from, outer).dx, on(from, outer).dy)
          ..lineTo(on(to, outer).dx, on(to, outer).dy)
          ..lineTo(on(to, inner).dx, on(to, inner).dy)
          ..close(),
        Paint()..color = color,
      );
    }
    final frame = Paint()
      ..color = lit
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width > 150 ? 1.5 : 1;
    canvas
      ..drawArc(
        Rect.fromCircle(center: hub, radius: r - 1),
        math.pi,
        math.pi,
        false,
        frame,
      )
      ..drawArc(
        Rect.fromCircle(center: hub, radius: r * .36),
        math.pi,
        math.pi,
        false,
        frame,
      )
      ..drawLine(Offset(0, r + .75), Offset(size.width, r + .75), frame);
  }

  @override
  bool shouldRepaint(_FanlightPainter old) =>
      old.share != share ||
      old.lit != lit ||
      old.dark != dark ||
      old.over != over ||
      old.rtl != rtl;
}
