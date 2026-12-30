part of '../stint_streamline.dart';

/// The signs Streamline has none of, drawn as its own are.
abstract final class _Glyphs {
  static const palette = StreamlineIconData(
    'M12 3a9 9 0 1 0 0 18c1.8 0 2.2-1.4 1.4-2.5-.8-1.2.1-2.7 1.6-2.7H17a4 4 0 0 0 4-4C21 6.700 17 3 12 3ZM7.500 11.500v.1M10 7.500v.1M14.500 7.500v.1',
  );
  static const brush = StreamlineIconData(
    'M20 4c-5 2-9 6-11 10l2 2c4-2 8-6 9-12ZM8.500 14.500c-3 0-3 3-5 4.500 3 2 7.500 1 7.500-2.500',
  );
  static const signpost = StreamlineIconData(
    'M12 3v18M5 5h11l3 3-3 3H5ZM8 21h8',
  );
  static const map = StreamlineIconData(
    'M9 4 3 6v14l6-2 6 2 6-2V4l-6 2ZM9 4v14M15 6v14',
  );
  static const globe = StreamlineIconData(
    'M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0ZM3 12h18M12 3c3.500 3 3.500 15 0 18M12 3c-3.500 3-3.500 15 0 18',
  );
  static const shop = StreamlineIconData(
    'M4 10v10h16V10M3 10l2-6h14l2 6ZM10 20v-6h4v6',
  );
  static const puzzle = StreamlineIconData(
    'M4 8h5a2.500 2.500 0 1 1 5 0h5v5a2.500 2.500 0 1 0 0 5v2H4Z',
  );
  static const mic = StreamlineIconData(
    'M9 6a3 3 0 0 1 6 0v6a3 3 0 0 1-6 0ZM5 11a7 7 0 0 0 14 0M12 18v3',
  );

  /// The express itself, from the front.
  static const train = StreamlineIconData(
    'M8 3h8a3 3 0 0 1 3 3v8a4 4 0 0 1-4 4H9a4 4 0 0 1-4-4V6a3 3 0 0 1 3-3ZM5 10h14M9 14v.1M15 14v.1M8 18l-2 3M16 18l2 3',
  );
}

/// The studio's own projects: a sign and a colour each.
const _projectSigns = [
  _Glyphs.palette,
  StreamlineIcons.book,
  _Glyphs.brush,
  _Glyphs.signpost,
  StreamlineIcons.image,
];

/// The signs a new project can have.
const _newProjectSigns = [
  StreamlineIcons.star,
  _Glyphs.globe,
  _Glyphs.shop,
  StreamlineIcons.bell,
  _Glyphs.puzzle,
  StreamlineIcons.calendar,
  _Glyphs.map,
  StreamlineIcons.grid,
];

/// The enamels of the railway's lines: one set for cream plates, one for navy.
/// The accent is none of them: it is the train's own.
const _lineEnamels = [
  Color(0xFF1F6F66),
  Color(0xFF2F5E94),
  Color(0xFF9A6A12),
  Color(0xFF6B4A86),
  Color(0xFF4F6B2C),
  Color(0xFFA2502A),
  Color(0xFF5A6470),
  Color(0xFF8A3D62),
];
const _lineLights = [
  Color(0xFF7CC7B6),
  Color(0xFF8DB9EA),
  Color(0xFFE9C46A),
  Color(0xFFC3A4E0),
  Color(0xFFAFCB82),
  Color(0xFFEBA27C),
  Color(0xFFB4C0CE),
  Color(0xFFE59CBD),
];

Color _enamelAt(BuildContext context, int at) =>
    (context.isDark ? _lineLights : _lineEnamels)[at % _lineEnamels.length];

const _faceEnamels = {
  'maya': 0,
  'sam': 5,
  'noor': 3,
  'inez': 4,
  'leo': 1,
  'quill': 6,
  'tally': 2,
  'pin': 7,
};

Color _faceColor(BuildContext context, String who) =>
    _enamelAt(context, _faceEnamels[who]!);

/// Each agent's sign for what it does.
const _agentSigns = {
  'quill': StreamlineIcons.edit,
  'tally': StreamlineIcons.timer,
  'pin': _Glyphs.signpost,
};

int _indexOf(String project) =>
    math.max(0, everyProject.indexWhere((p) => p.id == project));

Color _projectColor(BuildContext context, String project) =>
    _enamelAt(context, context.crew.signOf(project)?.hue ?? _indexOf(project));

/// A corner of [own], less where the theme's round ends are cut under 24.
double _along(BuildContext context, double own) =>
    own * math.min(1, (context.look.shapes.fullMaxRadius ?? 24) / 24);

/// A sign inlaid in enamel, as a line's number is on a station's wall.
class _Inlay extends StatelessWidget {
  const _Inlay(this.icon, {required this.color, required this.size});

  final StreamlineIconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    return SizedBox.square(
      dimension: size,
      child: StreamlinePaint(
        painter: _InlayPainter(color, _along(context, size * .28)),
        child: Center(
          child: StreamlineIcon(
            icon,
            size: size * .58,
            color: dark ? context.colors.page : const Color(0xFFFFF8E8),
          ),
        ),
      ),
    );
  }
}

class _InlayPainter extends CustomPainter {
  const _InlayPainter(this.color, this.corner);

  final Color color;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) {
    final tile = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(corner),
    );
    StreamlineCanvas(canvas)
      ..shadow(
        tile,
        const BoxShadow(color: Color(0x40000000), offset: Offset(0, 1)),
      )
      ..box(
        tile,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(color, const Color(0xFFFFFFFF), .16)!,
            Color.lerp(color, const Color(0xFF000000), .10)!,
          ],
        ),
      );
  }

  @override
  bool shouldRepaint(_InlayPainter old) =>
      color != old.color || corner != old.corner;
}

/// A project's sign in the enamel of its line.
class _ProjectTile extends StatelessWidget {
  const _ProjectTile(this.project, {this.size = 27});

  final String project;
  final double size;

  @override
  Widget build(BuildContext context) => _Inlay(
    switch (context.crew.signOf(project)) {
      (:final sign, hue: _)? => _newProjectSigns[sign],
      null => _projectSigns[_indexOf(project)],
    },
    color: _projectColor(context, project),
    size: size,
  );
}

/// The colour of a part of a bar: a teammate's, a project's or the next one.
Color _shadeOf(BuildContext context, StudioShare share, int at) =>
    switch (share) {
      StudioShare(:final who?) => _faceColor(context, who),
      StudioShare(:final project?) => _projectColor(context, project),
      _ => _enamelAt(context, at),
    };

/// A teammate's picture: a person's initials on a lit disc, an agent's sign on a
/// dial.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = context.crew.c.personName(who), sign = _agentSigns[who];
    if (sign == null) {
      return StreamlineAvatar(
        size: size,
        semanticLabel: name,
        initials: initialsOf(context.words.avatarName(name)),
      );
    }
    // Round, however little room it has.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: StreamlineAvatar(
        size: _grown(context, size),
        semanticLabel: name,
        child: StreamlineIcon(
          sign,
          size: _grown(context, size) * .5,
          color: _faceColor(context, who),
        ),
      ),
    );
  }
}

/// A small lamp of coloured glass: lit it glows, unlit its glass is dark.
class _Lamp extends StatelessWidget {
  const _Lamp({
    required this.size,
    required this.color,
    required this.lit,
    this.glows = true,
  });

  final double size;
  final Color color;
  final bool lit, glows;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: lit ? 1 : 0),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260),
    builder: (context, lit, _) => StreamlinePaint(
      size: Size.square(size),
      painter: _LampPainter(color, lit, glows ? .55 * lit : 0),
    ),
  );
}

class _LampPainter extends CustomPainter {
  const _LampPainter(this.color, this.lit, this.glow);

  final Color color;

  /// How far it is lit, and how strong its glow is.
  final double lit, glow;

  @override
  void paint(Canvas canvas, Size size) {
    final glass = Color.lerp(color, const Color(0xFF10141A), .74 * (1 - lit))!;
    final lamp = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width / 2),
    );
    StreamlineCanvas(canvas)
      ..shadow(
        lamp,
        BoxShadow(
          color: color.withValues(alpha: glow),
          blurRadius: size.width * .7,
          spreadRadius: size.width * .08,
        ),
      )
      ..box(
        lamp,
        gradient: RadialGradient(
          center: const Alignment(-.3, -.4),
          radius: .95,
          colors: [
            Color.lerp(glass, const Color(0xFFFFFFFF), .12 + .43 * lit)!,
            glass,
            Color.lerp(glass, const Color(0xFF000000), .22)!,
          ],
          stops: const [0, .55, 1],
        ),
      );
  }

  @override
  bool shouldRepaint(_LampPainter old) =>
      color != old.color || lit != old.lit || glow != old.glow;
}

/// A dark or pale window let into a plate.
class _Well extends StatelessWidget {
  const _Well({required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? c.dial,
        borderRadius: BorderRadius.circular(context.look.shapes.field),
        border: Border.all(color: c.ink.withValues(alpha: .22)),
      ),
      child: child,
    );
  }
}

/// What is pressed without being a key: a light under a pointer and a finger, and
/// for the keyboard the lamp at its foot, as under a row of Streamline's.
class _Lit extends StatelessWidget {
  const _Lit(this.states, {required this.child, this.radius});

  final Set<WidgetState> states;
  final double? radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final focused = states.contains(WidgetState.focused);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius ?? _along(context, 10)),
        color: focused
            ? null
            : c.ink.withValues(
                alpha: states.contains(WidgetState.pressed)
                    ? .10
                    : states.contains(WidgetState.hovered)
                    ? .05
                    : 0,
              ),
        gradient: focused
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  c.lamp.withValues(alpha: 0),
                  c.lamp.withValues(alpha: .22),
                  c.lampCore.withValues(
                    alpha: c.brightness == Brightness.dark ? .5 : .9,
                  ),
                ],
                stops: const [.2, .75, 1],
              )
            : null,
      ),
      child: child,
    );
  }
}

/// A sign with a count: at its shoulder, clear of most of it, or [atEnd] of the
/// line in the side, where the sign's name follows at once.
class _Counted extends StatelessWidget {
  const _Counted(this.icon, {required this.count, required this.atEnd});

  final StreamlineIconData icon;
  final int count;
  final bool atEnd;

  /// From a place's sign to the line on which the counts of the projects and the
  /// chats under it end.
  static const _line = 198.0;

  @override
  Widget build(BuildContext context) {
    final size = IconTheme.of(context).size ?? 21;
    final label = context.words.number(count);
    return SizedBox.square(
      // As wide as the signs without one.
      dimension: size,
      child: atEnd
          ? Stack(
              clipBehavior: Clip.none,
              children: [
                StreamlineIcon(icon),
                PositionedDirectional(
                  start: 0,
                  top: -11,
                  bottom: -11,
                  width: _line,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: StreamlineBadge(label: label),
                  ),
                ),
              ],
            )
          : OverflowBox(
              maxWidth: 44,
              maxHeight: 44,
              child: StreamlineBadge(
                label: label,
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: StreamlineIcon(icon),
                ),
              ),
            ),
    );
  }
}

/// A button with a sign for its words, which stand beside it under a pointer.
class _Tool extends StatelessWidget {
  const _Tool(
    this.icon, {
    required this.label,
    required this.onPressed,
    this.hint,
    this.small = false,
  });

  final StreamlineIconData icon;
  final String label;
  final String? hint;
  final bool small;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => StreamlineTooltip(
    message: hint ?? label,
    child: StreamlineIconButton(
      flat: true,
      small: small,
      icon: StreamlineIcon(icon),
      semanticLabel: label,
      onPressed: onPressed,
    ),
  );
}

/// What is pressed in a line of words: as large as they are, underlined.
class _Word extends StatelessWidget {
  const _Word(this.word, this.onPressed);

  final String word;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final ink = onPressed == null ? c.inkSoft : c.accent;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: word,
      excludeSemantics: true,
      builder: (context, states, _) => RawTapTargetPadding(
        child: _Lit(
          states,
          radius: _along(context, 6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            child: Text(
              word,
              style: context.kit
                  .text(context)
                  .quiet
                  .copyWith(
                    color: ink,
                    fontWeight: FontWeight.w600,
                    decoration: onPressed == null
                        ? null
                        : TextDecoration.underline,
                    decorationColor: ink,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What one may ask an agent, in the words as they are written.
class _Suggestion extends StatelessWidget {
  const _Suggestion(this.words, {this.icon, required this.onPressed});

  final String words;
  final Widget? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => StreamlineChip(
    label: words,
    icon: icon == null ? null : ExcludeSemantics(child: icon),
    onSelected: switch (onPressed) {
      final act? => (_) => act(),
      null => null,
    },
  );
}

/// A choice of a few: as wide as its page, or as its names need.
class _Segments<T> extends StatelessWidget {
  const _Segments({
    super.key,
    required this.label,
    required this.whole,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool whole;
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = options.length;
      // The keys share the bank alike: their legends are as large as lets the
      // longest stand whole.
      final room = (box.maxWidth - 12 - 4 * (n - 1)) / n - 14;
      bool fits(double size) => options.every((option) {
        final words = context.capitals(option.$2);
        final legend = context.look.textTheme.legend.copyWith(fontSize: size);
        return textWidth(
              context,
              words,
              streamlineScriptStyle(legend, words),
            ) <=
            room;
      });
      var size = _size;
      while (size > 5 && !fits(size)) {
        size -= .25;
      }
      return Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: StreamlineSegmentedButton<T>(
          semanticLabel: label,
          expanded: whole && box.maxWidth < 640,
          value: value,
          onChanged: onChanged,
          style: size == _size
              ? null
              : StreamlineStyle(
                  textStyle: WidgetStatePropertyAll(TextStyle(fontSize: size)),
                ),
          options: [
            for (final (value, name) in options)
              StreamlineToggleOption(value: value, label: name),
          ],
        ),
      );
    },
  );

  static const _size = 12.5;
}

/// A value at a row's end that opens the others.
class _Pick extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.value,
    required this.names,
    required this.onChanged,
  });

  final String label;
  final int value;
  final List<String> names;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => StreamlineMenu(
    semanticLabel: label,
    entries: [
      for (final (i, name) in names.indexed)
        StreamlineMenuEntry(
          label: name,
          checked: i == value ? true : null,
          onPressed: () => onChanged(i),
        ),
    ],
    builder: (context, anchor) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      semanticLabel: label,
      semanticValue: names[value],
      excludeSemantics: true,
      builder: (context, states, _) => RawTapTargetPadding(
        child: _Lit(
          states,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 7, 1, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Flexible(
                  child: Text(
                    names[value],
                    textAlign: TextAlign.end,
                    style: context.look.textTheme.body.copyWith(
                      color: context.colors.inkSoft,
                    ),
                  ),
                ),
                StreamlineIcon(
                  StreamlineIcons.sortable,
                  size: 16,
                  color: context.colors.inkSoft,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Names and what they are.
class _Terms extends StatelessWidget {
  const _Terms(this.terms);

  final List<(String, String, VoidCallback?)> terms;

  @override
  Widget build(BuildContext context) {
    final list = StreamlineDescriptionList(
      stacked: largeText(context),
      items: [
        for (final (name, value, onPressed) in terms)
          StreamlineDescription(
            name,
            onPressed == null
                ? Text(value)
                : StreamlineLink(onPressed: onPressed, child: Text(value)),
          ),
      ],
    );
    return _On.of(context) == null ? _Card(child: list) : list;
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

enum _Ground { card, group }

/// What a part of a page stands on already: a card, or a place in a group of
/// rows, which is a card too. One is framed twice.
class _On extends InheritedWidget {
  const _On(this.ground, {required super.child});

  final _Ground ground;

  static _Ground? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_On>()?.ground;

  @override
  bool updateShouldNotify(_On oldWidget) => ground != oldWidget.ground;
}

/// A plate that says so to what stands on it. One that is pressed lights.
class _Card extends StatelessWidget {
  const _Card({required this.child, this.states});

  final Widget child;
  final Set<WidgetState>? states;

  @override
  Widget build(BuildContext context) {
    final plate = StreamlineCard(
      padding: const EdgeInsets.symmetric(vertical: 18),
      // Its room hears a press beside a sign that ends on the edge.
      child: StintRoom(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: _On(_Ground.card, child: child),
      ),
    );
    return switch (states) {
      null => plate,
      final states => _Lit(
        states,
        radius: context.look.shapes.card,
        child: plate,
      ),
    };
  }
}

/// Rows on one plate, with an engraved line between them.
class _Group extends StatelessWidget {
  const _Group(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) =>
      _On(_Ground.group, child: StreamlineListGroup(children: rows));
}

/// A line of a group that is no row of Streamline's own.
class _Line extends StatelessWidget {
  const _Line({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: child,
  );
}

/// What is open, for a list that doesn't know it itself.
class _OpenRow extends InheritedWidget {
  const _OpenRow(this.id, {required super.child});

  final String? id;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OpenRow>()?.id;

  @override
  bool updateShouldNotify(_OpenRow old) => id != old.id;
}

/// Says to the row in it that it is the open one.
class _IsOpen extends InheritedWidget {
  const _IsOpen({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_IsOpen>() != null;

  @override
  bool updateShouldNotify(_IsOpen old) => false;
}

/// A quiet line that unfolds what is under it.
class _Fold extends StatelessWidget {
  const _Fold(this.label, {required this.open, required this.onPressed});

  final String label;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      expanded: open,
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) {
          final c = context.colors, quiet = context.kit.text(context).quiet;
          final active =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed);
          final ink = active ? c.ink : c.inkSoft;
          return _Lit(
            {if (states.contains(WidgetState.focused)) WidgetState.focused},
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Flexible(
                    child: Text(label, style: quiet.copyWith(color: ink)),
                  ),
                  StreamlineIcon(
                    open
                        ? StreamlineIcons.chevronDown
                        : StreamlineIcons.chevronEnd,
                    size: 16,
                    color: ink,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// As wide as a picture of [size] gets beside the reader's text.
double _grown(BuildContext context, double size) =>
    size * (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1, 1.4);

/// A few days as columns of glass, today's in the accent.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;

  static const double _height = 92;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, type = context.look.textTheme, w = context.words;
    final most = minutes.fold(60, math.max);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        children: [
          for (final (i, minutes) in minutes.indexed)
            Expanded(
              child: Semantics(
                container: true,
                label: names[i],
                value: w.duration(minutes),
                excludeSemantics: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    SizedBox(
                      height: _height,
                      width: 24,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.ink.withValues(alpha: .07),
                          borderRadius: BorderRadius.circular(
                            _along(context, 6),
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: _Glass(
                            i == today ? c.accent : _enamelAt(context, 0),
                            width: 24,
                            height: minutes == 0
                                ? 0
                                : math.max(8, _height * minutes / most),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      names[i],
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: type.small.copyWith(
                        color: i == today ? c.ink : c.inkSoft,
                        fontWeight: i == today ? FontWeight.w600 : null,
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

/// A rod of coloured glass standing on its end.
class _Glass extends StatelessWidget {
  const _Glass(this.color, {required this.width, required this.height});

  final Color color;
  final double width, height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: StreamlinePaint(painter: _GlassPainter(color, _along(context, 6))),
  );
}

class _GlassPainter extends CustomPainter {
  const _GlassPainter(this.color, this.corner);

  final Color color;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) => StreamlineCanvas(canvas).box(
    RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(corner)),
    gradient: LinearGradient(
      colors: [
        Color.lerp(color, const Color(0xFF000000), .12)!,
        Color.lerp(color, const Color(0xFFFFFFFF), .3)!,
        color,
        Color.lerp(color, const Color(0xFF000000), .12)!,
      ],
      stops: const [0, .35, .6, 1],
    ),
  );

  @override
  bool shouldRepaint(_GlassPainter old) =>
      color != old.color || corner != old.corner;
}
