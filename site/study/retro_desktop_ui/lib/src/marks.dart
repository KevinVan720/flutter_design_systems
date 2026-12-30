part of '../stint_retro_desktop.dart';

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// A teammate. A person has their letters, an agent is a small computer with
/// its trade on the screen: nobody takes one for the other.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = nameOnFace(context, who, more: more), sign = _agentSigns[who];
    if (sign == null) {
      final t = context.desk, c = t.colors;
      final letters = math.max(14.0, (size * .5).roundToDouble());
      return Semantics(
        image: true,
        label: name,
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: size,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.platinumLight,
                border: Border.all(color: c.outline),
              ),
              // Two wide letters reach over a small face's line: cut to its room,
              // an O was a C.
              child: OverflowBox(
                minWidth: 0,
                maxWidth: double.infinity,
                minHeight: 0,
                child: MediaQuery.withNoTextScaling(
                  child: Text(
                    initialsOf(context.words.avatarName(name)),
                    maxLines: 1,
                    softWrap: false,
                    style: t.textTheme.pixel(letters, letters, color: c.text),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(child: _Machine(sign, size: size)),
    );
  }
}

/// An agent's computer: its screen, the slot under it and its foot.
class _Machine extends StatelessWidget {
  const _Machine(this.sign, {required this.size});

  final IconData sign;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.desk.colors;
    final foot = math.max(2.0, (size / 12).roundToDouble());
    final rim = math.max(2.0, (size / 11).roundToDouble());
    final chin = math.max(3.0, (size / 5).roundToDouble());
    return SizedBox.square(
      dimension: size,
      child: Column(
        children: [
          Expanded(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: size >= 30 ? 2 : 1),
              decoration: BoxDecoration(
                color: c.platinumLight,
                border: Border.all(color: c.outline),
              ),
              padding: EdgeInsets.fromLTRB(rim, rim, rim, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ColoredBox(
                      color: c.highlight,
                      child: LayoutBuilder(
                        builder: (context, box) => Icon(
                          sign,
                          size: math.max(0, box.biggest.shortestSide - 2),
                          color: c.onHighlight,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: chin - 1,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: SizedBox(
                        width: size * .28,
                        height: 1,
                        child: ColoredBox(color: c.outline),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: size * .62,
            height: foot,
            decoration: BoxDecoration(
              color: c.platinumDark,
              border: Border(
                left: BorderSide(color: c.outline),
                right: BorderSide(color: c.outline),
                bottom: BorderSide(color: c.outline),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Whose part of a bar it is: the tones the machine's charts are drawn in.
Color _toneOf(BuildContext context, String who) {
  final tones = context.desk.colors.chartTones;
  return tones[math.max(0, everybody.indexOf(who)) % tones.length];
}

/// The machine's colour, faint. In one bit there is none between ink and paper.
Color _tintOf(RetroDesktopColors c) =>
    c.highlightContainer == c.iconLine ? c.paper : c.highlightContainer;

/// The line round that tint. On a chosen row one bit has only its words' ink.
Color _lineOf(RetroDesktopColors c) =>
    _tintOf(c) == c.iconLine ? c.text : c.iconLine;

/// A small lamp: something in there is new.
class _Lamp extends StatelessWidget {
  const _Lamp({this.on});

  final Color? on;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 7,
    child: ColoredBox(color: on ?? context.desk.colors.highlight),
  );
}

/// A part of a bar in one ink: the hatch the machine's meter draws its [at]th part
/// in.
class _Hatch extends StatelessWidget {
  const _Hatch(this.at);

  final int at;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 20,
    height: 12,
    child: CustomPaint(painter: _HatchPainter(at % 5, context.desk.colors)),
  );
}

class _HatchPainter extends CustomPainter {
  const _HatchPainter(this.kind, this.colors);

  final int kind;
  final RetroDesktopColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    final box = Offset.zero & size;
    final paper = Paint()
      ..color = colors.paper
      ..strokeWidth = 1;
    canvas
      ..save()
      ..clipRect(box)
      ..drawRect(box, Paint()..color = colors.chartTones.first);
    switch (kind) {
      // Rising, falling, upright and level lines; the first is solid.
      case 1:
        for (var x = -height; x < width; x += 6) {
          canvas.drawLine(Offset(x, height), Offset(x + height, 0), paper);
        }
      case 2:
        for (var x = 0.0; x < width + height; x += 6) {
          canvas.drawLine(Offset(x, height), Offset(x - height, 0), paper);
        }
      case 3:
        for (var x = 3.0; x < width; x += 6) {
          canvas.drawLine(Offset(x, 0), Offset(x, height), paper);
        }
      case 4:
        for (var y = 3.0; y < height; y += 6) {
          canvas.drawLine(Offset(0, y), Offset(width, y), paper);
        }
    }
    canvas
      ..restore()
      ..drawRect(
        box.deflate(.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = colors.outline,
      );
  }

  @override
  bool shouldRepaint(_HatchPainter old) =>
      old.kind != kind || old.colors != colors;
}

/// A sign on a plate of the machine.
class _Tile extends StatelessWidget {
  const _Tile(this.icon, {this.size = 36});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.desk.colors;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.iconPage,
          border: Border.all(color: c.outline),
        ),
        child: Icon(
          icon,
          size: (size * .54).roundToDouble(),
          color: c.iconLine,
        ),
      ),
    );
  }
}

const _projectIcons = [
  LucideIcons.panelsTopLeft,
  LucideIcons.bookOpen,
  LucideIcons.shapes,
  LucideIcons.signpost,
  LucideIcons.printer,
];

/// The signs a new project can have.
const _projectSigns = [
  LucideIcons.leaf,
  LucideIcons.map,
  LucideIcons.camera,
  LucideIcons.palette,
  LucideIcons.bird,
  LucideIcons.trees,
  LucideIcons.megaphone,
  LucideIcons.store,
];

IconData _iconOf(BuildContext context, String project) => switch (context.crew
    .signOf(project)) {
  (:final sign, hue: _)? => _projectSigns[sign],
  null =>
    _projectIcons[math.max(0, everyProject.indexWhere((p) => p.id == project))],
};

/// A project: a folder with its sign on it.
class _FolderMark extends StatelessWidget {
  const _FolderMark(this.project, {this.size = 38});

  final String project;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.desk.colors;
    return SizedBox(
      width: size,
      height: (size * .84).roundToDouble(),
      child: CustomPaint(
        painter: _FolderPainter(c),
        child: Padding(
          padding: EdgeInsets.only(top: size * .16),
          child: Center(
            child: Icon(
              _iconOf(context, project),
              size: (size * .46).roundToDouble(),
              color: _lineOf(c),
            ),
          ),
        ),
      ),
    );
  }
}

class _FolderPainter extends CustomPainter {
  const _FolderPainter(this.colors);

  final RetroDesktopColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final tab = (size.height * .18).roundToDouble();
    final path = Path()
      ..moveTo(.5, size.height - .5)
      ..lineTo(.5, 2.5)
      ..lineTo(2.5, .5)
      ..lineTo((size.width * .38).roundToDouble() + .5, .5)
      ..lineTo((size.width * .38).roundToDouble() + tab + .5, tab + .5)
      ..lineTo(size.width - .5, tab + .5)
      ..lineTo(size.width - .5, size.height - .5)
      ..close();
    canvas
      ..drawPath(path, Paint()..color = _tintOf(colors))
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = _lineOf(colors),
      );
  }

  @override
  bool shouldRepaint(_FolderPainter old) => old.colors != colors;
}

/// A key with a sign for its words, which stand beside it under a pointer. A
/// [bare] one is flat: at a row's end, beside a heading.
class _IconAct extends StatelessWidget {
  const _IconAct({
    required this.icon,
    required this.label,
    required this.act,
    this.hint,
    this.bare = false,
    this.badge,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final VoidCallback? act;
  final bool bare;
  final (int, String)? badge;

  @override
  Widget build(BuildContext context) => RetroDesktopTooltip(
    message: hint ?? label,
    child: bare
        ? RetroDesktopPressable(
            onPressed: act,
            label: label,
            child: SizedBox.square(
              dimension: context.inHand ? 40 : 30,
              child: Icon(icon, size: 18, color: context.desk.colors.text),
            ),
          )
        : RetroDesktopIconButton(
            Icon(icon),
            semanticLabel: label,
            badgeLabel: switch (badge) {
              (final count, _) when count > 0 => context.words.number(count),
              _ => null,
            },
            onPressed: act,
          ),
  );
}

/// How much is new, small enough for the end of a row's line.
class _Count extends StatelessWidget {
  const _Count(this.count, {this.label});

  final int count;

  /// The same in words.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final t = context.desk, c = t.colors;
    return Semantics(
      label: label,
      excludeSemantics: label != null,
      child: Container(
        constraints: BoxConstraints(
          minWidth: MediaQuery.textScalerOf(context).scale(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        color: c.text,
        child: Text(
          context.words.number(count),
          textAlign: TextAlign.center,
          style: t.textTheme.caption.copyWith(color: c.paper),
        ),
      ),
    );
  }
}

/// The line between two rows.
class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: ColoredBox(color: context.desk.colors.divider),
  );
}

/// A title over a part of a page, and what stands at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    spacing: 12,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: context.desk.textTheme.sub),
        ),
      ),
      if (end case final end?)
        DefaultTextStyle.merge(
          style: context.kit.text(context).quiet,
          child: end,
        ),
    ],
  );
}

/// A part of a page under its title, on the machine's grey.
class _Section extends StatelessWidget {
  const _Section(this.title, {this.end, required this.child});

  final String title;
  final Widget? end;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ground = _InWindow.of(context) ? _GroundOf.none : _Ground.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        _Heading(title, end: end),
        switch (ground) {
          _GroundOf.none => child,
          _GroundOf.box => RetroDesktopWell(
            padding: EdgeInsets.zero,
            child: child,
          ),
          _GroundOf.plate => RetroDesktopSurface(
            padding: const EdgeInsets.all(14),
            child: child,
          ),
        },
      ],
    );
  }
}

/// A raised plate, or no more than its [child] in a window that is one already.
class _Plate extends StatelessWidget {
  const _Plate({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => _InWindow.of(context)
      ? child
      : RetroDesktopSurface(padding: padding, child: child);
}

/// What a part of a page stands on: a raised plate, a sunken box for a list, or
/// nothing where what it holds has edges of its own.
enum _GroundOf { plate, box, none }

class _Ground extends InheritedWidget {
  const _Ground(this.ground, {required super.child});

  final _GroundOf ground;

  static _GroundOf of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Ground>()?.ground ??
      _GroundOf.plate;

  @override
  bool updateShouldNotify(_Ground old) => ground != old.ground;
}

/// Round what stands in a window of its own already: its parts draw no plate.
class _InWindow extends InheritedWidget {
  const _InWindow({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InWindow>() != null;

  @override
  bool updateShouldNotify(_InWindow oldWidget) => false;
}

/// Rows in a sunken box, a line between them.
class _Box extends StatelessWidget {
  const _Box({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => RetroDesktopWell(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[if (i > 0) const _Rule(), row],
      ],
    ),
  );
}

/// A row of a box. Pressed or chosen, the whole of it is on the highlight.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    this.leading,
    this.trailing,
    this.act,
    this.selected = false,
    required this.onPressed,
    required this.child,
  });

  final Widget? leading, trailing;

  /// A key at the row's end, with its own press.
  final Widget? act;
  final bool selected;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Widget line = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        spacing: 11,
        children: [
          ?leading,
          Expanded(child: child),
          ?trailing,
          if (act != null) const StintRowSpace(),
        ],
      ),
    );
    Widget lit(bool on) => on
        ? RetroDesktopOnHighlight(
            child: ColoredBox(
              color: context.desk.colors.highlight,
              child: line,
            ),
          )
        : line;
    return StintRow(
      control: switch (act) {
        final act? => Padding(
          padding: const EdgeInsetsDirectional.only(end: 10),
          child: act,
        ),
        null => null,
      },
      row: onPressed == null
          ? MergeSemantics(child: lit(selected))
          : RetroDesktopPressable(
              onPressed: onPressed,
              selected: selected ? true : null,
              inside: true,
              alignment: AlignmentDirectional.centerStart,
              builder: (_, states) =>
                  lit(selected || states.contains(WidgetState.pressed)),
            ),
    );
  }
}

/// A reading whose signs stand on cells of one width, so that it holds still as
/// its figures change.
class _Digits extends StatelessWidget {
  const _Digits(this.value, {required this.style});

  final String value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    double widthOf(String sign) => TextPainter.computeWidth(
      text: TextSpan(text: sign, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    ).ceilToDouble();
    final signs = value.characters.toList();
    final cell = [
      for (final sign in {...signs, context.words.number(0)})
        if (sign != ':') widthOf(sign),
    ].reduce(math.max);
    // One text, each sign in the middle of its cell by the room after the one
    // before it.
    final room = [
      for (final sign in signs)
        if (sign == ':')
          (0.0, 1.0)
        else
          switch (cell - widthOf(sign)) {
            final free => (
              (free / 2).floorToDouble(),
              (free / 2).ceilToDouble(),
            ),
          },
    ];
    return Padding(
      padding: EdgeInsets.only(left: room.first.$1),
      child: Text.rich(
        TextSpan(
          children: [
            for (final (i, sign) in signs.indexed)
              TextSpan(
                text: sign,
                style: TextStyle(
                  letterSpacing:
                      room[i].$2 + (i + 1 < room.length ? room[i + 1].$1 : 0),
                ),
              ),
          ],
        ),
        style: style,
        maxLines: 1,
        softWrap: false,
        textDirection: TextDirection.ltr,
      ),
    );
  }
}

/// A few days' minutes as columns, how many over each; an empty day is a line.
/// With [onPressed] a day can be picked.
class _DayBars extends StatelessWidget {
  const _DayBars({
    required this.label,
    required this.names,
    required this.minutes,
    required this.lit,
    this.height = 96,
    this.onPressed,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;

  /// The day that is lit.
  final int lit;
  final double height;
  final ValueChanged<int>? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.desk, c = t.colors, w = context.words;
    final most = math.max(1, minutes.reduce(math.max));
    // Where one number or name needs to be smaller, all of them are.
    double widestOf(Iterable<String> texts, TextStyle style) => [
      for (final text in texts)
        widthOfAll(context, [TextSpan(text: text)], style),
    ].reduce(math.max).ceilToDouble();
    Widget fitted(String text, double width, TextStyle style) => FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: width,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          textAlign: TextAlign.center,
          style: style,
        ),
      ),
    );
    final number = t.textTheme.caption.copyWith(color: c.text);
    final today = number.copyWith(fontWeight: FontWeight.w700);
    final hours = [for (final day in minutes) day == 0 ? '' : w.hours(day)];
    final hoursWidth = widestOf(hours, number);
    final namesWidth = widestOf(names, today);
    Widget column(int i) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        fitted(hours[i], hoursWidth, number),
        const SizedBox(height: 4),
        if (minutes[i] == 0)
          SizedBox(height: 1, child: ColoredBox(color: c.outline))
        else
          Container(
            height: math.max(6, (height * minutes[i] / most).roundToDouble()),
            decoration: BoxDecoration(
              color: i == lit ? c.highlight : _tintOf(c),
              border: Border.all(color: c.outline),
            ),
          ),
        const SizedBox(height: 4),
        fitted(names[i], namesWidth, i == lit ? today : t.textTheme.caption),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 6,
        children: [
          for (final (i, name) in names.indexed)
            Expanded(
              child: () {
                final said = w.said(name, w.duration(minutes[i]));
                return onPressed == null
                    ? Semantics(
                        container: true,
                        label: said,
                        child: ExcludeSemantics(child: column(i)),
                      )
                    : RetroDesktopPressable(
                        label: said,
                        selected: i == lit,
                        onPressed: () => onPressed!(i),
                        child: ExcludeSemantics(child: column(i)),
                      );
              }(),
            ),
        ],
      ),
    );
  }
}

/// Names and what they are, in two columns.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (name, value, onPressed) in terms)
            () {
              final Widget line = Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    SizedBox(
                      width: box.maxWidth * .4,
                      child: Text(name, style: text.quiet),
                    ),
                    Expanded(
                      child: Text(
                        value,
                        style: text.body.copyWith(
                          decoration: onPressed == null
                              ? null
                              : TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              );
              return onPressed == null
                  ? MergeSemantics(child: line)
                  : RetroDesktopPressable(
                      onPressed: onPressed,
                      label: '$name, $value',
                      alignment: AlignmentDirectional.centerStart,
                      child: ExcludeSemantics(child: line),
                    );
            }(),
        ],
      ),
    );
  }
}
