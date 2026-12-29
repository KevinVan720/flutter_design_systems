part of '../stint_studio.dart';

/// The sizes of the words are those of Studio's own scale, the running text a step
/// smaller; nothing on a page is outside them.
///
/// The clock 32, 52 on a phone; a page's title and a figure 24, its unit six tenths of
/// that; what a recorder has 20; the name of a thing, a
/// sheet's title and a phone's 17; a row, a key, a field and running words 15; the line
/// under a name and the name over a field 14; what is small 13: a date, a count, a head's
/// other end; a legend 12: the head over a list, the word under a key of the bar.
StudioThemeData _sized(StudioThemeData theme) {
  final type = theme.textTheme;
  final title = StudioStyle(
    textStyle: WidgetStatePropertyAll(
      TextStyle(fontSize: type.title.fontSize, height: type.title.height),
    ),
  );
  return theme.copyWith(
    textTheme: type.copyWith(
      body: type.body.copyWith(fontSize: 15, height: 22 / 15),
    ),
    components: theme.components.copyWith(
      dialog: title.merge(theme.components.dialog),
      bottomSheet: title.merge(theme.components.bottomSheet),
    ),
  );
}

/// What every pane and panel keeps free round what is on it.
const _inset = 16.0;

/// What the marks of a list take: the words after them begin on one line.
const _markWidth = 28.0;

/// What is small: a date, a count beside a head.
TextStyle _small(StudioThemeData t) => t.textTheme.caption.copyWith(
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// What stands at the end of a list's head.
Widget? _aside(StudioThemeData t, Widget? trailing) =>
    trailing is Text && trailing.data != null
    ? Text(
        trailing.data!,
        semanticsLabel: trailing.semanticsLabel,
        style: _small(t).copyWith(color: t.colors.legendMuted),
      )
    : trailing;

/// The cap of a key in [states], [lit] from behind where it is chosen.
StudioDecoration _keyFace(
  StudioThemeData t,
  Set<WidgetState> states, {
  bool lit = false,
}) => t.colors.keyDecoration
    .copyWith(
      radius: t.radiusKey,
      travel: lit || states.contains(WidgetState.pressed) ? 1 : 0,
      focus: states.contains(WidgetState.focused) ? t.colors.focusRing : null,
    )
    .backlitIf(t.colors, lit);

/// The slot a row sinks into: whole while it is pressed or [chosen], faint under
/// a pointer.
StudioDecoration _slot(
  StudioThemeData t,
  Set<WidgetState> states, {
  bool chosen = false,
  double? radius,
}) {
  final c = t.colors;
  final focused = states.contains(WidgetState.focused);
  return StudioDecoration(
    fill: Color.lerp(c.displayLow, c.shadow, 0.06)!,
    fillLow: Color.lerp(c.display, c.shadow, 0.03)!,
    depth: StudioDepth.sunk,
    radius: radius ?? t.radiusDisplay - StudioMetrics.recessInset,
    foreground: c.onDisplay,
    focus: c.focusRing.withValues(alpha: focused ? 1 : 0),
    presence: chosen || states.contains(WidgetState.pressed)
        ? 1
        : states.contains(WidgetState.hovered)
        ? 0.5
        : 0,
  );
}

// How loud somebody is at [seconds], as a voice comes and goes.
double _loudness(double seconds, double seed) =>
    (0.5 +
            0.2 * math.sin(seconds * 2.3 + seed) +
            0.16 * math.sin(seconds * 5.3 + seed * 1.7) +
            0.12 * math.sin(seconds * 9.1 + seed * 2.9))
        .clamp(0.06, 0.96);

double _seedOf(String who) =>
    who.codeUnits.fold(0, (sum, unit) => (sum * 7 + unit) % 97).toDouble();

/// The clock of all that moves on the desk: a dozen beats a second while
/// something moves, none while nothing does.
class _Beat extends ChangeNotifier {
  static final it = _Beat();

  static const every = Duration(milliseconds: 80);

  double seconds = 1;
  Timer? _timer;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _timer ??= Timer.periodic(every, (_) {
      seconds += every.inMilliseconds / 1000;
      notifyListeners();
    });
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners) return;
    _timer?.cancel();
    _timer = null;
    seconds = 1;
  }
}

/// Builds with the time that has gone by, again and again while [on], where the
/// page is in view and the device does not ask for less motion.
class _Live extends StatelessWidget {
  const _Live({required this.on, required this.builder});

  final bool on;
  final Widget Function(BuildContext context, double seconds) builder;

  @override
  Widget build(BuildContext context) {
    final moves =
        on &&
        !rawReduceMotionOf(context) &&
        TickerMode.valuesOf(context).enabled;
    return RepaintBoundary(
      child: moves
          ? ListenableBuilder(
              listenable: _Beat.it,
              builder: (context, _) => builder(context, _Beat.it.seconds),
            )
          : Builder(builder: (context) => builder(context, 1)),
    );
  }
}

/// How much of [whole] is done, along a long bar: what has run past it stands
/// in red. Only what is counted has one; that somebody works, [_Bars] say.
class _Share extends StatelessWidget {
  const _Share(
    this.done,
    this.whole, {
    this.thickness = 10,
    this.segments = 20,
  });

  final int done, whole;
  final double thickness;
  final int segments;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: StudioMeter(
      level: (done / math.max(1, whole)).clamp(0, 1),
      clip: done > whole ? whole / done : 2,
      thickness: thickness,
      segments: segments,
    ),
  );
}

/// That somebody is at work: four bars that move while they are.
class _Bars extends StatelessWidget {
  const _Bars({required this.who, required this.size, this.label});

  final String who;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: _Live(
      on: true,
      builder: (context, seconds) => CustomPaint(
        size: Size.square(size),
        painter: _BarsPainter([
          for (var i = 0; i < 4; i++)
            _loudness(seconds * 1.3, _seedOf(who) + i * 2.1),
        ], context.studioTheme.colors.litLegend),
      ),
    ),
  );
}

class _BarsPainter extends CustomPainter {
  const _BarsPainter(this.levels, this.color);

  final List<double> levels;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / levels.length;
    final paint = Paint()..color = color;
    for (final (i, level) in levels.indexed) {
      final height = math.max(2.0, size.height * level);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            i * step + step * .16,
            size.height - height,
            step * .68,
            height,
          ),
          const Radius.circular(1),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.levels != levels || old.color != color;
}

/// A task on its track: as long as it was reckoned at, and in it what is
/// recorded so far, on the scale of the longest one, [most].
class _Clip extends StatelessWidget {
  const _Clip({
    required this.task,
    required this.recorded,
    required this.most,
    required this.running,
    this.height = 28,
  });

  final Task task;
  final int recorded, most;
  final bool running;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ink = context.studioTheme.colors;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _ClipPainter(
            seed: _seedOf(task.id).toInt(),
            planned: task.estimate / most,
            recorded: recorded / most,
            wave: running
                ? ink.litLegend
                : task.done
                ? ink.onDisplayMuted
                : ink.onDisplay,
            region: (running ? ink.litLegend : ink.onDisplay).withValues(
              alpha: running ? .16 : .09,
            ),
            line: ink.displayLine,
            head: running ? ink.danger : null,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}

class _ClipPainter extends CustomPainter {
  const _ClipPainter({
    required this.seed,
    required this.planned,
    required this.recorded,
    required this.wave,
    required this.region,
    required this.line,
    required this.head,
    required this.rtl,
  });

  final int seed;
  final double planned, recorded;
  final Color wave, region, line;

  /// The head that records, where the task runs.
  final Color? head;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final middle = size.height / 2;
    canvas.drawRect(
      Rect.fromLTWH(0, middle - .5, size.width, 1),
      Paint()..color = line,
    );
    final plan = size.width * planned.clamp(0, 1);
    final done = size.width * recorded.clamp(0, 1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, plan, size.height),
        const Radius.circular(4),
      ),
      Paint()..color = region,
    );
    // What has run past the plan stands beyond its end.
    final bar = Paint()..color = wave;
    for (var i = 0; 4 + i * 4.0 < done - 3; i++) {
      final x = 4 + i * 4.0;
      // Loud and quiet passages, the same ones each time.
      final n = math.sin((i + seed) * 12.9898) * 43758.5453;
      final swell = .55 + .45 * math.sin((i + seed) * .37).abs();
      final height = (size.height - 8) * swell * (.3 + .7 * (n - n.floor()));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x + 1, middle),
            width: 2,
            height: math.max(2, height),
          ),
          const Radius.circular(1),
        ),
        bar,
      );
    }
    if (head case final head?) {
      canvas.drawRect(
        Rect.fromLTWH(math.min(done, size.width - 2), 0, 2, size.height),
        Paint()..color = head,
      );
    }
  }

  @override
  bool shouldRepaint(_ClipPainter old) =>
      old.recorded != recorded ||
      old.planned != planned ||
      old.wave != wave ||
      old.region != region ||
      old.line != line ||
      old.head != head ||
      old.rtl != rtl;
}

const _agentSigns = {
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// A teammate's picture: people round, an agent a module with a lit sign.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    if (sign == null) return StudioAvatar(name: name, size: size);
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: StudioSurface(
            decoration: t.colors.readoutDecoration.copyWith(
              radius: math.max(4, size * .2),
            ),
            child: Icon(sign, size: size * .54, color: t.colors.readoutLit),
          ),
        ),
      ),
    );
  }
}

// The lights a bar's parts have, strong and weak in turn, so that neighbours
// are told apart in one colour.
Color _light(StudioColors c, int i) => [
  c.readoutLit,
  Color.lerp(c.readoutLit, c.readout, .62)!,
  Color.lerp(c.onReadout, c.readoutLit, .3)!,
  Color.lerp(c.readoutLit, c.readout, .4)!,
  Color.lerp(c.readoutLit, c.readout, .78)!,
  Color.lerp(c.onReadout, c.readout, .35)!,
][i % 6];

Color _lightOf(BuildContext context, String who) => _light(
  context.studioTheme.colors,
  [
    for (final person in team) person.id,
    for (final agent in agents) agent.id,
  ].indexOf(who),
);

Color _projectLight(BuildContext context, String? project) => _light(
  context.studioTheme.colors,
  math.max(0, context.crew.c.projects.indexWhere((p) => p.id == project)),
);

const _projectSigns = {
  'studio': LucideIcons.panelsTopLeft,
  'guide': LucideIcons.bookOpen,
  'workshops': LucideIcons.shapes,
  'signs': LucideIcons.signpost,
  'fair': LucideIcons.printer,
};

/// A project's sign.
class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project, {this.small = false});

  final String project;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    final sign = Icon(
      _projectSigns[project] ?? LucideIcons.folder,
      size: small ? 18 : 20,
      color: small ? t.colors.legendMuted : t.colors.legend,
    );
    return ExcludeSemantics(
      child: small
          ? SizedBox(
              width: _markWidth,
              child: Center(child: sign),
            )
          : SizedBox.square(
              dimension: 40,
              child: StudioSurface(
                decoration: t.colors.displayDecoration.copyWith(
                  radius: t.radiusKey,
                ),
                child: sign,
              ),
            ),
    );
  }
}

/// A sign to press without a cap of its own, at the end of a line: its slot
/// comes under the pointer.
class _SignAct extends StatelessWidget {
  const _SignAct({required this.icon, required this.label, required this.act});

  final IconData icon;
  final String label;
  final VoidCallback? act;

  /// How far its slot runs past the sign. A sign that ends a line ends on the
  /// edge, its slot over it.
  static const over = 9.0;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    return StudioTooltip(
      message: label,
      child: RawButton(
        onPressed: act,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) => AnimatedStudioSurface(
          states: states,
          decoration: _slot(t, states, radius: t.radiusSmall),
          child: SizedBox.square(
            dimension: 34,
            child: Icon(icon, size: 18, color: t.colors.legend),
          ),
        ),
      ),
    );
  }
}

/// A row on the glass: words between what leads them and what stands at the end.
class _Track extends StatelessWidget {
  const _Track({
    super.key,
    this.leading,
    required this.words,
    this.trailing,
    this.act,
    this.selected = false,
    this.opensHere = false,
    this.onPressed,
  });

  final Widget? leading;
  final Widget words;
  final Widget? trailing;

  /// A control at its end, with a press of its own.
  final Widget? act;
  final bool selected, opensHere;
  final VoidCallback? onPressed;

  static const reach = 12.0;

  /// How far the slot of [act] runs past what is drawn in it: a face, or the dots
  /// of a menu. They end on the edge.
  static double _past(Widget? act) => switch (act) {
    GiveTo() => 4,
    StintRowMenu() || Row(children: [..., StintRowMenu()]) => _SignAct.over + 2,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    final line = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: reach,
        vertical: math.max(4, 10 + t.density.height(44) / 2 - 22),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          spacing: StudioSpacing.medium,
          children: [
            ?leading,
            Expanded(child: words),
            ?trailing,
            if (act != null) const StintRowSpace(),
          ],
        ),
      ),
    );
    return StintRow(
      reach: const EdgeInsets.symmetric(horizontal: reach),
      control: act,
      past: _past(act),
      row: onPressed == null
          ? MergeSemantics(
              child: StudioSurface(
                decoration: _slot(t, const {}, chosen: selected),
                child: line,
              ),
            )
          : MergeSemantics(
              child: RawButton(
                role: opensHere ? RawButtonRole.button : RawButtonRole.link,
                onPressed: onPressed,
                selected: selected,
                builder: (context, states, _) => AnimatedStudioSurface(
                  states: states,
                  decoration: _slot(t, states, chosen: selected),
                  child: line,
                ),
              ),
            ),
    );
  }
}

/// Whether what a section holds stands on the metal by itself: cards that have
/// an edge of their own.
class _OnMetal extends InheritedWidget {
  const _OnMetal({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OnMetal>() != null;

  @override
  bool updateShouldNotify(_OnMetal old) => false;
}

/// [rows] under each other on one pane of glass.
class _Glass extends StatelessWidget {
  const _Glass({required this.child, this.vertical = 4});

  final Widget child;

  /// What the pane leaves free over and under it.
  final double vertical;

  static Widget rows(BuildContext context, List<Widget> rows) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, row) in rows.indexed) ...[if (i > 0) const _Rule(), row],
    ],
  );

  @override
  Widget build(BuildContext context) => StudioDisplay(
    padding: EdgeInsets.zero,
    child: StintRoom(
      padding: EdgeInsets.symmetric(horizontal: _inset, vertical: vertical),
      // A row that slides away shows no edges of its own on the pane.
      child: StudioGroupPane(child: child),
    ),
  );
}

/// The line between two rows on the glass.
class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: ColoredBox(color: context.studioTheme.colors.displayLine),
  );
}

/// Names and what they are, one to a line.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme, text = context.kit.text(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (name, value, onPressed) in terms)
          () {
            final line = Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: StudioSpacing.regular,
                children: [
                  Text(name, style: text.quiet),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: text.quiet.copyWith(
                        color: onPressed == null
                            ? t.colors.legend
                            : t.colors.litLegend,
                      ),
                    ),
                  ),
                ],
              ),
            );
            return onPressed == null
                ? MergeSemantics(child: line)
                : RawButton(
                    onPressed: onPressed,
                    semanticLabel: '$name, $value',
                    excludeSemantics: true,
                    builder: (context, states, _) => AnimatedStudioSurface(
                      states: states,
                      decoration: _slot(t, states, radius: t.radiusSmall),
                      child: line,
                    ),
                  );
          }(),
      ],
    );
  }
}

/// The minutes of a few days, each a column of lamps, today's lit.
class _DayMeters extends StatelessWidget {
  const _DayMeters({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme, w = context.words;
    final most = math.max(1, minutes.fold(0, math.max));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: StudioSpacing.small,
        children: [
          for (final (i, name) in names.indexed)
            Expanded(
              child: Semantics(
                label: '$name: ${w.duration(minutes[i])}',
                excludeSemantics: true,
                child: Column(
                  spacing: 6,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        minutes[i] == 0 ? '' : w.duration(minutes[i]),
                        style: t.textTheme.caption.copyWith(
                          color: t.colors.legend,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 72,
                      child: StudioMeter(
                        axis: Axis.vertical,
                        level: minutes[i] / most,
                        segments: 10,
                        clip: 2,
                        thickness: 16,
                      ),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      softWrap: false,
                      style: t.textTheme.caption.copyWith(
                        color: i == today
                            ? t.colors.litLegend
                            : t.colors.legendMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The people and what they worked on, in columns that add up both ways.
class _HoursTable extends StatelessWidget {
  const _HoursTable({
    required this.label,
    required this.projects,
    required this.rows,
  });

  final String label;
  final List<String> projects;
  final List<(String, List<int>)> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme, c = context.crew.c, w = c.words;
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    final figures = t.textTheme.label.copyWith(
      color: t.colors.onDisplay,
      fontWeight: FontWeight.w400,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget cell(Widget child, {bool end = true}) => Padding(
      padding: EdgeInsetsDirectional.only(
        start: end ? 12 : 0,
        top: 9,
        bottom: 9,
      ),
      child: Align(
        alignment: end
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    );
    Widget figure(int minutes, {bool all = false}) => cell(
      minutes == 0
          ? const SizedBox.shrink()
          : Text(
              w.duration(minutes),
              style: all
                  ? figures.copyWith(fontWeight: FontWeight.w600)
                  : figures,
            ),
    );
    Widget head(String text, {bool end = true}) => cell(
      Text(
        text,
        textAlign: end ? TextAlign.end : TextAlign.start,
        style: t.textTheme.caption,
      ),
      end: end,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: const {0: FlexColumnWidth(2)},
        border: TableBorder(
          horizontalInside: BorderSide(color: t.colors.displayLine),
        ),
        children: [
          TableRow(
            children: [
              head(w.name, end: false),
              for (final project in projects) head(c.projectName(project)),
              head(w.total),
            ],
          ),
          for (final (who, minutes) in rows)
            TableRow(
              children: [
                cell(
                  end: false,
                  Row(
                    spacing: StudioSpacing.medium,
                    children: [
                      ExcludeSemantics(child: _Face(who, size: _markWidth)),
                      Flexible(
                        child: Text(
                          c.personName(who),
                          style: t.textTheme.label.copyWith(
                            color: t.colors.onDisplay,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final minutes in minutes) figure(minutes),
                figure(sum(minutes), all: true),
              ],
            ),
          TableRow(
            children: [
              cell(
                Text(
                  w.everybody,
                  style: t.textTheme.label.copyWith(
                    color: t.colors.onDisplay,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                end: false,
              ),
              for (final (i, _) in projects.indexed)
                figure(
                  sum([for (final (_, minutes) in rows) minutes[i]]),
                  all: true,
                ),
              figure(
                sum([for (final (_, minutes) in rows) sum(minutes)]),
                all: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A value that opens a small menu: the word, and an arrow after it.
class _Pick<T> extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    final name = options.firstWhere((o) => o.$1 == value).$2;
    return _MenuOver<T>(
      label: label,
      value: value,
      items: [
        for (final (option, name) in options)
          StudioMenuEntry(value: option, label: Text(name)),
      ],
      onChosen: onChanged,
      // Its slot reaches past the line's end, where its arrow stands.
      anchorBuilder: (context, anchor) => Transform.translate(
        offset: Offset(
          Directionality.of(context) == TextDirection.rtl ? -10 : 10,
          0,
        ),
        child: RawButton(
          onPressed: anchor.toggle,
          semanticLabel: '$label: $name',
          excludeSemantics: true,
          expanded: anchor.isOpen,
          builder: (context, states, _) => AnimatedStudioSurface(
            states: states,
            decoration: _slot(
              t,
              states,
              chosen: anchor.isOpen,
              radius: t.radiusKey,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.label,
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 16,
                    color: t.colors.legendMuted,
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

/// Studio's menu, opened from [anchorBuilder].
class _MenuOver<T> extends StatelessWidget {
  const _MenuOver({
    required this.label,
    this.alignEnd = true,
    this.value,
    required this.items,
    required this.onChosen,
    required this.anchorBuilder,
  });

  final String label;
  final T? value;
  final List<StudioMenuEntry<T>> items;
  final ValueChanged<T> onChosen;
  final RawOverlayAnchorBuilder anchorBuilder;

  /// Whether it ends where its key does, as a key at the end of a line needs.
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final spring = context.studioTheme.motion.overlay;
    return RawPopover(
      semanticLabel: label,
      arrowKeyNavigation: true,
      placement: RawPopoverPlacement(
        align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
        gap: StudioSpacing.tight,
        margin: StudioSpacing.small,
        matchAnchorWidth: false,
      ),
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      anchorBuilder: anchorBuilder,
      overlayBuilder: (context, info) => FadeTransition(
        opacity: info.animation,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 200,
            maxWidth: math.min(320, info.maxSize.width),
            maxHeight: info.maxSize.height,
          ),
          child: IntrinsicWidth(
            child: StudioMenuList<T>(
              items: items,
              value: value,
              showLamps: value != null,
              onChosen: (chosen) {
                info.close();
                onChosen(chosen);
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// A field that starts with [value].
class _StartsWith extends StatefulWidget {
  const _StartsWith(this.value, {required this.builder});

  final String value;
  final Widget Function(BuildContext context, TextEditingController controller)
  builder;

  @override
  State<_StartsWith> createState() => _StartsWithState();
}

class _StartsWithState extends State<_StartsWith> {
  late final controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, controller);
}
