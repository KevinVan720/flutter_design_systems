part of '../stint_cyberdeck.dart';

/// Who is wired to which project at this moment. Everybody at work has a wire to
/// what they are at: a person's is whole, an agent's is dashed, and each step
/// that an agent gets done runs along it as a packet. Maya's own is the timer:
/// starting it plugs her in, stopping it pulls the plug.
class _Net extends StatefulWidget {
  const _Net({required this.wide});

  /// Whether the projects have room for their signs.
  final bool wide;

  @override
  State<_Net> createState() => _NetState();
}

class _NetState extends State<_Net> with TickerProviderStateMixin {
  late final _plug = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final _packet = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );

  /// Maya's task, and the project her wire last ran to.
  String? _task, _ranTo;
  bool _begun = false;

  /// How many steps each agent has done, and who has just done one.
  final _done = <String, int>{};
  final _sending = <String>{};
  StintCrew? _crew;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final crew = context.crew, c = crew.c, still = rawReduceMotionOf(context);
    if (crew != _crew) {
      _crew?.pictures.removeListener(_send);
      _crew = crew..pictures.addListener(_send);
    }
    final task = c.data.timer?.taskId;
    if (!_begun || task != _task) {
      if (task != null) {
        _ranTo = c.data.tasks.where((t) => t.id == task).firstOrNull?.project;
        _begun && !still ? _plug.forward(from: 0) : _plug.value = 1;
      } else {
        _begun && !still ? _plug.reverse() : _plug.value = 0;
      }
      _task = task;
    }
    _send();
    _begun = true;
  }

  // Sends a packet for whoever has got further.
  void _send() {
    final sending = <String>{};
    for (final now in _crew!.atWork) {
      final done = now.done;
      if (done == null) continue;
      if (_begun && done > (_done[now.who] ?? 0)) sending.add(now.who);
      _done[now.who] = done;
    }
    if (sending.isNotEmpty && !rawReduceMotionOf(context)) {
      _sending
        ..clear()
        ..addAll(sending);
      _packet.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _crew?.pictures.removeListener(_send);
    _plug.dispose();
    _packet.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, wide = widget.wide;
    final tasks = {for (final task in c.data.tasks) task.id: task};
    final others = [
      for (final now in crew.atWork)
        if (now.who != 'maya' && tasks[now.task] != null) now,
    ];
    final mine = crew.atWork.where((now) => now.who == 'maya').firstOrNull;
    final projects = [for (final project in c.projects) project.id];
    // What is wired to a project that is not among those under way stands too.
    for (final now in others) {
      final project = tasks[now.task]!.project;
      if (!projects.contains(project)) projects.add(project);
    }
    final scale = math.max(1.0, MediaQuery.textScalerOf(context).scale(1));
    final row = (wide ? 52.0 : 50.0) * scale, node = 54.0 * scale;
    final rows = 1 + others.length;
    final height = math.max(rows * row, projects.length * node);
    final lit = {
      if (mine != null) tasks[mine.task]!.project,
      for (final now in others) tasks[now.task]!.project,
    };
    return LayoutBuilder(
      builder: (context, box) {
        final people = wide
            ? math.min(330.0, box.maxWidth * .44)
            : box.maxWidth * .56;
        final plates = wide ? math.min(220.0, box.maxWidth * .3) : 104.0;
        final gap = box.maxWidth - people - plates;
        // The rows keep their places as somebody comes or goes, and the
        // projects share the height.
        return TweenAnimationBuilder<double>(
          tween: Tween(end: height),
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          builder: (context, height, _) {
            final first = (height - rows * row) / 2;
            double atRow(int i) => first + (i + .5) * row;
            final pitch = height / math.max(1, projects.length);
            double atNode(String project) =>
                (projects.indexOf(project) + .5) * pitch;
            final wires = _Wires(
              gap: gap,
              ends: [
                if (_ranTo case final to? when projects.contains(to))
                  _End('maya', to, atRow(0), atNode(to)),
                for (final (i, now) in others.indexed)
                  if (tasks[now.task]!.project case final to)
                    _End(now.who, to, atRow(i + 1), atNode(to)),
              ],
            );
            return SizedBox(
              height: height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: people,
                    child: Stack(
                      children: [
                        for (final (i, now) in [mine, ...others].indexed)
                          Positioned(
                            key: ValueKey(now?.who ?? 'maya'),
                            top: atRow(i) - row / 2,
                            left: 0,
                            right: 0,
                            height: row,
                            child: _NetRow(
                              now?.who ?? 'maya',
                              now: now,
                              wide: wide,
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: gap,
                    child: ExcludeSemantics(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _NetPainter(
                            wires,
                            plug: _plug,
                            packet: _packet,
                            sending: _sending,
                            isMine: (who) => who == 'maya',
                            isAgent: _agentSigns.containsKey,
                            mine: context.lit,
                            loose: context.colors.edge,
                            ground: context.colors.surface,
                            packetColor: context.colors.text,
                            glows: context.isDark,
                            colors: {
                              for (final project in projects)
                                project: _projectColor(context, project),
                            },
                            direction: Directionality.of(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: plates,
                    child: Column(
                      children: [
                        for (final project in projects)
                          Expanded(
                            child: Center(
                              child: _Node(
                                project,
                                lit: lit.contains(project),
                                wide: wide,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Where a wire begins and ends.
class _End {
  const _End(this.who, this.project, this.from, this.to);

  final String who, project;
  final double from, to;

  @override
  bool operator ==(Object other) =>
      other is _End &&
      who == other.who &&
      project == other.project &&
      from == other.from &&
      to == other.to;

  @override
  int get hashCode => Object.hash(who, project, from, to);
}

/// The ways of the wires, as a board has them: along, at 45 degrees into a lane
/// that all wires of a project share, and out of it to the project. The lanes
/// stand so that the fewest wires cross.
class _Wires {
  _Wires({required this.gap, required this.ends});

  final double gap;
  final List<_End> ends;

  late final Map<String, double> _lanes = _laneOf();

  Map<String, double> _laneOf() {
    final projects = {for (final end in ends) end.project}.toList();
    var best = projects, least = double.infinity;
    void tryAll(List<String> taken, List<String> left) {
      if (left.isEmpty) {
        final cost = _crossings(taken);
        if (cost < least) {
          least = cost;
          best = taken;
        }
        return;
      }
      for (final next in left) {
        tryAll(
          [...taken, next],
          [
            for (final other in left)
              if (other != next) other,
          ],
        );
      }
    }

    // Beyond six their order is left as it is.
    if (projects.length <= 6) tryAll(const [], projects);
    return {
      for (final (i, project) in best.indexed)
        project: gap * (i + 1) / (best.length + 1),
    };
  }

  double _crossings(List<String> order) {
    var cost = 0.0;
    for (final end in ends) {
      final lane = order.indexOf(end.project);
      for (final (i, other) in order.indexed) {
        if (i == lane) continue;
        final run = [
          for (final e in ends)
            if (e.project == other) ...[e.from, e.to],
        ];
        final top = run.reduce(math.min), foot = run.reduce(math.max);
        final y = i < lane ? end.from : end.to;
        if (y > top + 1 && y < foot - 1) cost += 1;
        // Two on one line would be taken for one.
        if (i < lane) {
          for (final e in ends) {
            if (e.project == other && (e.to - end.from).abs() < 6) cost += 10;
          }
        }
      }
    }
    return cost;
  }

  _Way wayOf(_End end) {
    final down = end.to - end.from;
    if (down.abs() < 1) return _Way([Offset(0, end.from), Offset(gap, end.to)]);
    final lane = _lanes[end.project]!;
    final cut = math.min(down.abs() / 2, gap / (_lanes.length + 1) * .8);
    final way = down.sign * cut;
    return _Way([
      Offset(0, end.from),
      Offset(lane - cut, end.from),
      Offset(lane, end.from + way),
      Offset(lane, end.to - way),
      Offset(lane + cut, end.to),
      Offset(gap, end.to),
    ]);
  }
}

/// A way of straight pieces. It is drawn in lines and dots: a path the browser
/// would draw on the processor, anew for every place it is scrolled to.
class _Way {
  const _Way(this.corners);

  final List<Offset> corners;

  double get length {
    var length = 0.0;
    for (var i = 1; i < corners.length; i++) {
      length += (corners[i] - corners[i - 1]).distance;
    }
    return length;
  }

  /// The place [along] it.
  Offset placeOf(double along) {
    for (var i = 1; i < corners.length; i++) {
      final piece = corners[i] - corners[i - 1];
      if (along <= piece.distance && piece.distance > 0) {
        return corners[i - 1] + piece * (along / piece.distance);
      }
      along -= piece.distance;
    }
    return corners.last;
  }

  /// Draws it [from] one place along it [to] another.
  void draw(
    Canvas canvas,
    Color color,
    double width, {
    double from = 0,
    double to = double.infinity,
  }) {
    final line = Paint()
      ..color = color
      ..strokeWidth = width;
    var gone = 0.0;
    for (var i = 1; i < corners.length; i++) {
      final piece = corners[i] - corners[i - 1], long = piece.distance;
      final start = math.max(from - gone, 0.0), end = math.min(to - gone, long);
      if (long > 0 && end > start) {
        canvas.drawLine(
          corners[i - 1] + piece * (start / long),
          corners[i - 1] + piece * (end / long),
          line,
        );
        // The corner to the next piece.
        if (end == long && i < corners.length - 1 && to > gone + long) {
          canvas.drawCircle(corners[i], width / 2, Paint()..color = color);
        }
      }
      gone += long;
    }
  }
}

class _NetPainter extends CustomPainter {
  _NetPainter(
    this.wires, {
    required this.plug,
    required this.packet,
    required this.sending,
    required this.isMine,
    required this.isAgent,
    required this.mine,
    required this.loose,
    required this.ground,
    required this.packetColor,
    required this.glows,
    required this.colors,
    required this.direction,
  }) : super(repaint: Listenable.merge([plug, packet]));

  final _Wires wires;
  final Animation<double> plug, packet;
  final Set<String> sending;
  final bool Function(String who) isMine, isAgent;
  final Color mine, loose, ground, packetColor;
  final bool glows;
  final Map<String, Color> colors;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    // A project's wires meet; where two of different ones cross, the one over
    // the other keeps clear of it.
    final others = <String, List<_End>>{};
    for (final end in wires.ends) {
      if (!isMine(end.who)) (others[end.project] ??= []).add(end);
    }
    for (final MapEntry(key: project, value: ends) in others.entries) {
      for (final end in ends) {
        wires.wayOf(end).draw(canvas, ground, 6);
      }
      for (final end in ends) {
        _wire(canvas, end, colors[project]!);
      }
    }
    for (final end in wires.ends) {
      if (isMine(end.who)) _own(canvas, end, others[end.project] ?? const []);
    }
    for (final end in wires.ends) {
      if (sending.contains(end.who) && packet.value < 1) {
        final way = wires.wayOf(end), at = way.length * packet.value;
        way.draw(canvas, packetColor, 4, from: at - 18, to: at);
      }
    }
  }

  /// A teammate's wire, whole, or an agent's in dashes. These are counted from
  /// the project, so that those of two in one lane fall together.
  void _wire(Canvas canvas, _End end, Color color) {
    final way = wires.wayOf(end);
    if (isAgent(end.who)) {
      for (var at = way.length; at > 0; at -= 9) {
        way.draw(canvas, color, 2, from: at - 5, to: at);
      }
    } else {
      way.draw(canvas, color, 2);
    }
    _diamond(canvas, Offset(2, end.from), 4, color);
    _diamond(canvas, Offset(wires.gap - 2, end.to), 4.5, color);
  }

  /// Maya's own wire as far as it is plugged in, over those it [meets].
  void _own(Canvas canvas, _End end, List<_End> meets) {
    final way = wires.wayOf(end);
    final until = way.length * Curves.easeInOutCubic.transform(plug.value);
    if (until > 0) {
      way.draw(canvas, ground, 8, to: until);
      for (final other in meets) {
        _wire(canvas, other, colors[other.project]!);
      }
      if (glows) {
        canvas.saveLayer(
          Rect.fromLTRB(
            0,
            math.min(end.from, end.to),
            wires.gap,
            math.max(end.from, end.to),
          ).inflate(20),
          Paint()
            ..color = const Color(0x66000000)
            ..imageFilter = ImageFilter.blur(
              sigmaX: 5,
              sigmaY: 5,
              tileMode: TileMode.decal,
            ),
        );
        way.draw(canvas, mine, 7, to: until);
        canvas.restore();
      }
      way.draw(canvas, mine, 3, to: until);
    }
    if (plug.value < 1) {
      // The plug, at the end of what has run so far.
      final short = until < 14;
      final at = short ? Offset(14, end.from) : way.placeOf(until);
      if (short) {
        canvas.drawLine(
          Offset(0, end.from),
          at,
          Paint()
            ..color = loose
            ..strokeWidth = 2,
        );
      }
      _diamond(canvas, at, 5, short ? loose : mine, hollow: true);
    } else {
      _diamond(canvas, Offset(wires.gap - 2, end.to), 4.5, mine);
    }
    _diamond(canvas, Offset(2, end.from), 4, plug.value == 0 ? loose : mine);
  }

  /// A square on its corner, [r] from its middle to each.
  void _diamond(
    Canvas canvas,
    Offset at,
    double r,
    Color color, {
    bool hollow = false,
  }) {
    void square(double r, Color color) => canvas.drawRect(
      Rect.fromCircle(center: Offset.zero, radius: r * math.sqrt1_2),
      Paint()..color = color,
    );
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(math.pi / 4);
    // Its line is 2 wide, half of it outside.
    square(hollow ? r + math.sqrt2 : r, color);
    if (hollow) square(r - math.sqrt2, ground);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NetPainter old) =>
      wires.gap != old.wires.gap ||
      !listEquals(wires.ends, old.wires.ends) ||
      sending != old.sending ||
      mine != old.mine ||
      loose != old.loose ||
      ground != old.ground ||
      packetColor != old.packetColor ||
      glows != old.glows ||
      !mapEquals(colors, old.colors) ||
      direction != old.direction;
}

/// Somebody at work, and at what; a press opens it. Maya stands here too while
/// she is at nothing.
class _NetRow extends StatelessWidget {
  const _NetRow(this.who, {required this.now, required this.wide});

  final String who;
  final AtWork? now;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, kit = context.kit;
    final now = this.now, type = context.look.textTheme;
    final task = c.data.tasks.where((t) => t.id == now?.task).firstOrNull;
    Widget row(BuildContext context) {
      final since = now == null
          ? null
          : w.duration(math.max(1, crew.now.difference(now.since).inMinutes));
      final what = task == null ? w.stoppedTimer : w.text(task.title);
      final steps = switch (now) {
        AtWork(:final done?, :final of?) => w.countOf(done, of),
        _ => null,
      };
      return RawButton(
        onPressed: task == null ? null : () => context.host.open(task),
        semanticLabel: [
          crew.shortName(who),
          what,
          if (task != null) c.projectName(task.project),
          ?steps,
          ?since,
        ].join(w.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) => _Lit(
          states,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: Row(
              spacing: wide ? 12 : 10,
              children: [
                kit.face(context, who, size: wide ? 36 : 30),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: Text(
                              crew.shortName(who),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: type.bodyStrong,
                            ),
                          ),
                          if (steps ?? since case final said?)
                            Text(
                              said,
                              maxLines: 1,
                              style: type.secondary.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                        ],
                      ),
                      Text(
                        what,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.secondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SaysHowFar(
      now?.task ?? '',
      builder: (context) => ValueListenableBuilder(
        valueListenable: crew.seconds,
        builder: (context, _, _) => row(context),
      ),
    );
  }
}

/// A project of the net, lit while somebody is wired to it; a press opens its
/// room.
class _Node extends StatelessWidget {
  const _Node(this.project, {required this.lit, required this.wide});

  final String project;
  final bool lit, wide;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = context.colors, w = context.words;
    final name = crew.c.projectName(project), needs = crew.needsIn(project);
    final color = _projectColor(context, project);
    final style = context.look.textTheme.caption.copyWith(
      color: lit ? c.text : c.textMuted,
      letterSpacing: .4,
      height: 14 / 12,
    );
    return RawButton(
      onPressed: () => context.host.openRoom(project),
      semanticLabel: [
        name,
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
      excludeSemantics: true,
      builder: (context, states, _) {
        final near =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        final plate = DecoratedBox(
          decoration: ShapeDecoration(
            color: Color.alphaBlend(
              color.withValues(alpha: (lit ? .12 : 0) + (near ? .1 : 0)),
              c.surface,
            ),
            shape: _cut(context, 8).copyWith(
              side: BorderSide(
                color: states.contains(WidgetState.focused)
                    ? c.focusMark
                    : lit
                    ? color
                    : c.rule,
                width: lit ? 1.5 : 1,
              ),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 40 * math.max(1, MediaQuery.textScalerOf(context).scale(1)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: Row(
                spacing: 9,
                children: [
                  if (wide) _ProjectTile(project, size: 24),
                  Expanded(
                    child: Text(
                      context.capitals(name),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        return needs == 0
            ? plate
            : _Counted(w.number(needs), out: 5, child: plate);
      },
    );
  }
}

/// What needs Maya, breaking in: one striped frame round all of it. When there
/// is nothing it falls quiet.
class _Alert extends StatelessWidget {
  const _Alert({required this.title, required this.child, this.count});

  final String title;
  final Widget? count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, look = context.look;
    final type = look.textTheme;
    final count = this.count;
    const inner = 16.0;
    final head = Row(
      spacing: 10,
      children: [
        if (count != null)
          Icon(LucideIcons.triangleAlert, size: 20, color: c.mark),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              context.capitals(title),
              semanticsLabel: title,
              style: type.label.copyWith(
                fontWeight: FontWeight.w800,
                color: count == null ? c.textMuted : c.mark,
              ),
            ),
          ),
        ),
        if (count != null)
          DefaultTextStyle.merge(
            style: type.label.copyWith(color: c.mark),
            child: count,
          ),
      ],
    );
    return _Plate(
      edge: count == null ? c.rule : c.mark,
      weight: count == null ? null : look.stroke * 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (count != null && look.effects.hazardStripes)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: SizedBox(height: 8, child: CyberdeckHazard(color: c.mark)),
            ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              inner,
              12,
              inner,
              count == null ? 2 : 12,
            ),
            child: head,
          ),
          // It hears a press beside a sign that ends on the edge.
          StintRoom(
            padding: const EdgeInsets.fromLTRB(inner, 0, inner, 14),
            child: _On(_Ground.card, child: child),
          ),
        ],
      ),
    );
  }
}
