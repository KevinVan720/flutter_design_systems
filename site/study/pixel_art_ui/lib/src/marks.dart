part of '../stint_pixel_art.dart';

extension _Look on BuildContext {
  PixelThemeData get px => PixelTheme.of(this);
  PixelGrid get grid => PixelGrid.of(this);

  /// Whether a phone's line is too short for words beside a picture: in large type,
  /// or in large pixels.
  bool get isShort =>
      isPhone &&
      grid.floor(MediaQuery.sizeOf(this).width) / StintTextSize.of(this) < 150;

  /// The app round the page, as Pixel has it.
  _WorkspaceState get game => host as _WorkspaceState;
}

/// The signs the look has no icon for, on its icons' twelve pixels.
abstract final class _Glyphs {
  static const printer = PixelIconData('printer', [
    '............',
    '...######...',
    '...#....#...',
    '...#....#...',
    '.##########.',
    '.#........#.',
    '.#......#.#.',
    '.#.######.#.',
    '.###....###.',
    '...#....#...',
    '...######...',
    '............',
  ]);
  static const mic = PixelIconData('mic', [
    '....####....',
    '....#..#....',
    '....#..#....',
    '....#..#....',
    '..#.#..#.#..',
    '..#.####.#..',
    '..#......#..',
    '...######...',
    '.....##.....',
    '.....##.....',
    '...######...',
    '............',
  ]);
  static const up = PixelIconData('up', [
    '............',
    '.....##.....',
    '....####....',
    '...######...',
    '..##.##.##..',
    '.##..##..##.',
    '.....##.....',
    '.....##.....',
    '.....##.....',
    '.....##.....',
    '.....##.....',
    '............',
  ]);
  static const ring = PixelIconData('ring', [
    '............',
    '....####....',
    '..##....##..',
    '..#......#..',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '..#......#..',
    '..##....##..',
    '....####....',
    '............',
  ]);
  static const box = PixelIconData('box', [
    '............',
    '.##########.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.#........#.',
    '.##########.',
    '............',
  ]);
  static const ticked = PixelIconData('ticked', [
    '............',
    '.##########.',
    '.#........#.',
    '.#......#.#.',
    '.#.....##.#.',
    '.#.#..##..#.',
    '.#.####...#.',
    '.#..##....#.',
    '.#........#.',
    '.#........#.',
    '.##########.',
    '............',
  ]);
  static const map = PixelIconData('map', [
    '............',
    '.###....###.',
    '.#.######.#.',
    '.#.#....#.#.',
    '.#.#....#.#.',
    '.#.#.##.#.#.',
    '.#.#.##.#.#.',
    '.#.#....#.#.',
    '.#.#....#.#.',
    '.###....###.',
    '...######...',
    '............',
  ]);
  static const book = PixelIconData('book', [
    '............',
    '.####..####.',
    '.#...##...#.',
    '.#...##...#.',
    '.#...##...#.',
    '.#...##...#.',
    '.#...##...#.',
    '.#...##...#.',
    '.#...##...#.',
    '.####..####.',
    '.....##.....',
    '............',
  ]);
  static const leaf = PixelIconData('leaf', [
    '.........##.',
    '.....#####..',
    '...##...##..',
    '..#....#.#..',
    '..#...#..#..',
    '..#..#...#..',
    '..#.#...##..',
    '..##....#...',
    '..#.####....',
    '.##.........',
    '.#..........',
    '............',
  ]);
  static const kiln = PixelIconData('vase', [
    '............',
    '...######...',
    '....#..#....',
    '....#..#....',
    '...#....#...',
    '..#......#..',
    '..#......#..',
    '..########..',
    '..#......#..',
    '...#....#...',
    '....####....',
    '............',
  ]);

  /// What stands before the row that is chosen.
  static final cursor = PixelBitmap(const [
    '#....',
    '##...',
    '###..',
    '####.',
    '###..',
    '##...',
    '#....',
  ]);
}

/// Words set on the art grid.
Widget _set(String text, TextStyle style, {int? lines, TextAlign? align}) =>
    PixelText(
      text,
      style: style,
      maxLines: lines,
      textAlign: align,
      overflow: lines == null ? null : TextOverflow.ellipsis,
    );

/// [style] at the smallest its letters go: one art pixel to each of theirs.
TextStyle _small(BuildContext context, TextStyle style) {
  final face = PixelFace.ofFamily(style.fontFamily) ?? PixelFace.ten;
  final size = style.fontSize ?? 0, least = face.em * context.grid.unit;
  return style.copyWith(fontSize: math.min(size, least));
}

/// A teammate. A person has their letters on a disc, an agent is a companion: a
/// creature with a face of its own.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36});

  final String who;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = context.crew.c.personName(who);
    // A grid of larger pixels has fewer of them for the same face.
    final art = context.grid.round(size);
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: agentOf(who) == null
            ? PixelAvatar(
                initials: initialsOf(context.words.avatarName(name)),
                size: art,
                tone: math.max(0, everybody.indexOf(who)),
                // A face is a picture: it keeps its size beside large type.
                style: PixelStyle(
                  textStyle: WidgetStatePropertyAll(
                    _small(context, context.px.textTheme.label),
                  ),
                ),
              )
            : _Companion(who, art: art),
      ),
    );
  }
}

/// Whose part of a bar it is.
Color _toneOf(BuildContext context, String who) {
  final c = context.px.colors;
  final tones = [
    c.fill.face,
    c.success.face,
    c.warning.light,
    c.danger.light,
    c.info.light,
    c.info.face,
    c.warning.face,
    c.danger.face,
  ];
  return tones[math.max(0, everybody.indexOf(who)) % tones.length];
}

/// A sign in a slot, as a thing one carries.
class _Slot extends StatelessWidget {
  const _Slot(this.icon, {this.art = 18, this.ramp});

  final PixelIconData icon;
  final int art;

  /// The colours of its ground; a well's when null.
  final PixelRamp? ramp;

  @override
  Widget build(BuildContext context) {
    final t = context.px, c = t.colors, ramp = this.ramp;
    return PixelPaint(
      size: (art, art),
      painter: (canvas) => ramp == null
          ? canvas.well(
              colors: c,
              effects: t.relief,
              corner: PixelCorners.small,
            )
          : canvas.key(
              ramp,
              colors: c,
              effects: t.relief,
              corner: PixelCorners.small,
              front: 1,
            ),
      child: Center(child: PixelIcon(icon, color: ramp?.onFace ?? c.text)),
    );
  }
}

const _projectIcons = [
  PixelIcons.home,
  _Glyphs.book,
  _Glyphs.kiln,
  PixelIcons.flag,
  _Glyphs.printer,
];

/// The signs a new project can have.
const _projectSigns = [
  _Glyphs.leaf,
  _Glyphs.map,
  PixelIcons.image,
  PixelIcons.edit,
  PixelIcons.heart,
  PixelIcons.star,
  PixelIcons.bell,
  PixelIcons.home,
];

/// A project: its sign on a tile of its own colour.
class _Emblem extends StatelessWidget {
  const _Emblem(this.project, {this.art = 20});

  final String project;
  final int art;

  @override
  Widget build(BuildContext context) {
    final c = context.px.colors;
    final at = math.max(0, everyProject.indexWhere((p) => p.id == project));
    final ramps = [c.success, c.fill, c.warning, c.danger, c.info];
    final (icon, ramp) = switch (context.crew.signOf(project)) {
      (:final sign, :final hue)? => (
        _projectSigns[sign],
        ramps[hue % ramps.length],
      ),
      null => (
        _projectIcons[at % _projectIcons.length],
        ramps[at % ramps.length],
      ),
    };
    return _Slot(icon, art: art, ramp: ramp);
  }
}

/// A key with a sign for its words, which stand beside it under a pointer. A
/// [flat] one has no key under it: at a row's end, beside a heading.
class _IconAct extends StatelessWidget {
  const _IconAct({
    required this.icon,
    required this.label,
    required this.act,
    this.hint,
    this.flat = false,
    this.badge,
  });

  final PixelIconData icon;
  final String label;
  final String? hint;
  final VoidCallback? act;
  final bool flat;
  final (int, String)? badge;

  @override
  Widget build(BuildContext context) {
    final sign = PixelIcon(icon);
    final key = PixelTooltip(
      message: hint ?? label,
      child: PixelIconButton(
        icon: switch (badge) {
          (final count, _) when count > 0 => PixelBadge(
            label: context.words.number(count),
            child: sign,
          ),
          _ => sign,
        },
        semanticLabel: label,
        flat: flat,
        onPressed: act,
      ),
    );
    // A sign alone ends where the line does, and the room round it past that.
    return flat ? _Past(by: context.grid.art(3), child: key) : key;
  }
}

/// Ends [child] [by] past its own end, over the room there: a sign whose drawn edge
/// stands on the line, not the room round it. The [_Reach] round both hears a
/// press there.
class _Past extends SingleChildRenderObjectWidget {
  const _Past({required this.by, required Widget super.child});

  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPast(by, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderPast renderObject) =>
      renderObject
        ..by = by
        ..direction = Directionality.of(context);
}

class _RenderPast extends RenderShiftedBox {
  _RenderPast(this._by, this._direction) : super(null);

  double _by;
  set by(double value) {
    if (value == _by) return;
    _by = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  _RenderReach? _reach;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var above = parent;
    while (above != null && above is! _RenderReach) {
      above = above.parent;
    }
    _reach = above as _RenderReach?;
    _reach?._past.add(this);
  }

  @override
  void detach() {
    _reach?._past.remove(this);
    _reach = null;
    super.detach();
  }

  Size _sized(Size child) => Size(math.max(0, child.width - _by), child.height);

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(0, super.computeMinIntrinsicWidth(height) - _by);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(0, super.computeMaxIntrinsicWidth(height) - _by);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_sized(child!.getDryLayout(constraints.loosen())));

  @override
  void performLayout() {
    child!.layout(constraints.loosen(), parentUsesSize: true);
    size = constraints.constrain(_sized(child!.size));
    (child!.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.rtl ? size.width - child!.size.width : 0,
      0,
    );
  }

  bool _hitPast(BoxHitTestResult result, Offset position, RenderBox reach) =>
      result.addWithPaintTransform(
        transform: getTransformTo(reach),
        position: position,
        hitTest: (result, position) =>
            !size.contains(position) &&
            super.hitTestChildren(result, position: position),
      );
}

/// Hears a press on what ends a little past its own place in [child].
class _Reach extends SingleChildRenderObjectWidget {
  const _Reach({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderReach();
}

class _RenderReach extends RenderProxyBox {
  final Set<_RenderPast> _past = {};

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _past.any((sign) => sign._hitPast(result, position, this)) ||
      super.hitTestChildren(result, position: position);
}

/// How much is new.
class _Count extends StatelessWidget {
  const _Count(this.count, {this.label});

  final int count;

  /// The same in words.
  final String? label;

  @override
  Widget build(BuildContext context) =>
      PixelBadge(label: context.words.number(count), semanticLabel: label);
}

/// A title over a part of a page, dots out to what stands at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final t = context.px, ink = t.colors.textFaint;
    final name = Semantics(header: true, child: _set(title, t.textTheme.title));
    if (end case final end? when context.isShort) {
      return RawBesideOrUnder(
        spacing: context.grid.art(5),
        end: DefaultTextStyle.merge(
          style: context.kit.text(context).quiet,
          child: end,
        ),
        child: name,
      );
    }
    return LayoutBuilder(
      builder: (context, box) => Row(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, room) => Row(
                children: [
                  // The title as long as it is, and dots for the rest.
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: room.maxWidth),
                    child: name,
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: context.grid.art(5),
                      ),
                      child: PixelPaint(
                        minSize: (0, 1),
                        painter: (canvas) =>
                            canvas.dots(0, 0, canvas.width, ink),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (end case final end?) ...[
            const PixelGapX(5),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * .6),
              child: DefaultTextStyle.merge(
                style: context.kit.text(context).quiet,
                child: end,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A part of a page under its title.
class _Section extends StatelessWidget {
  const _Section(this.title, {this.end, required this.child});

  final String title;
  final Widget? end;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Heading(title, end: end),
      const PixelGapY(4),
      switch (_Ground.of(context)) {
        _Ground.bare => child,
        _Ground.well => _Well(child: child),
        _Ground.window => _Plate(child: child),
      },
    ],
  );
}

/// What the parts of a page stand on: a window each, a well for a list, or nothing
/// where what they hold has edges of its own.
enum _Ground {
  window,
  well,
  bare;

  static _Ground of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_On>()?.ground ?? window;
}

/// Sets the [ground] of the parts in [child].
class _On extends InheritedWidget {
  const _On(this.ground, {required super.child});

  /// Round what stands in a window already, or needs none.
  const _On.bare({required super.child}) : ground = _Ground.bare;

  final _Ground ground;

  @override
  bool updateShouldNotify(_On old) => ground != old.ground;
}

/// A window of the game, or no more than its [child] in one already.
class _Plate extends StatelessWidget {
  const _Plate({this.padding = 7, required this.child});

  final int padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => _Ground.of(context) == _Ground.bare
      ? child
      : _Reach(
          child: PixelCard(
            padding: padding,
            child: _On.bare(child: child),
          ),
        );
}

/// A sunk ground: a list lies in it.
class _Well extends StatelessWidget {
  const _Well({this.padding = 0, required this.child});

  final int padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.px;
    return PixelPaint(
      painter: (canvas) => canvas.well(colors: t.colors, effects: t.relief),
      child: Padding(
        // Inside its line and its shade.
        padding: EdgeInsets.all(context.grid.art(2 + padding)),
        child: child,
      ),
    );
  }
}

/// Rows in a well, a dotted rule between them.
class _Box extends StatelessWidget {
  const _Box({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => _Well(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const PixelDivider(),
          row,
        ],
      ],
    ),
  );
}

/// Something to press that is no key: a row, a face, a line of a menu. The
/// pointer dithers it, a press more so, and what is chosen is lit.
class _Press extends StatelessWidget {
  const _Press({
    super.key,
    required this.onPressed,
    this.label,
    this.selected = false,
    this.checked,
    this.role = RawButtonRole.button,
    this.inside = true,
    this.expanded,
    required this.child,
  });

  final VoidCallback? onPressed;
  final String? label;
  final bool selected;
  final bool? checked, expanded;
  final RawButtonRole role;

  /// Whether its focus stands inside its edges, as a row's in a well does.
  final bool inside;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.px.colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      semanticSelected: selected ? true : null,
      checked: checked,
      expanded: expanded,
      role: role,
      excludeSemantics: label != null,
      builder: (context, states, _) => PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        gap: inside ? -3 : 1,
        child: PixelPaint(
          painter: (canvas) {
            final box = PixelShape.box(
              canvas.width,
              canvas.height,
              PixelCorners.small,
            );
            if (selected) canvas.shape(box, c.selection);
            final level = states.contains(WidgetState.pressed)
                ? 8
                : states.contains(WidgetState.hovered)
                ? 4
                : 0;
            canvas.ditherShape(box, c.key.shade, level);
          },
          child: child,
        ),
      ),
    );
  }
}

/// A row of a list: a picture, words, and what stands at its end.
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
    // On a short line, what stands at the end goes under the words.
    final under = trailing != null && context.isShort;
    final line = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.grid.art(5),
        vertical: context.grid.art(4),
      ),
      child: Row(
        children: [
          if (leading case final leading?) ...[
            // Marks of any size stand on one line, and the words after them.
            ConstrainedBox(
              constraints: BoxConstraints(minWidth: context.grid.art(20)),
              child: Center(widthFactor: 1, child: leading),
            ),
            const PixelGapX(5),
          ],
          Expanded(
            child: under
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [child, const PixelGapY(2), trailing!],
                  )
                : child,
          ),
          if (trailing case final trailing? when !under) ...[
            const PixelGapX(5),
            trailing,
          ],
          if (act != null) const StintRowSpace(),
        ],
      ),
    );
    return _Reach(
      child: StintRow(
        control: switch (act) {
          final act? => Padding(
            padding: EdgeInsetsDirectional.only(end: context.grid.art(5)),
            child: act,
          ),
          null => null,
        },
        row: onPressed == null
            ? MergeSemantics(child: line)
            : _Press(onPressed: onPressed, selected: selected, child: line),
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
    this.height = 48,
    this.onPressed,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;

  /// The day that is lit.
  final int lit;

  /// How high the longest day stands, in art pixels.
  final int height;
  final ValueChanged<int>? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.px, c = t.colors, w = context.words;
    final most = math.max(1, minutes.reduce(math.max));
    // Over each column how many, or, where the columns are too narrow for it, over
    // all of them how many on the day that is lit.
    Widget bar(int i, {required bool told}) => Padding(
      padding: EdgeInsets.symmetric(vertical: context.grid.art(3)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (told && minutes[i] > 0)
            _set(
              w.duration(minutes[i]),
              t.textTheme.caption,
              align: TextAlign.center,
            ),
          const PixelGapY(2),
          PixelPaint(
            minSize: (
              0,
              minutes[i] == 0
                  ? 1
                  : math.max(5, (height * minutes[i] / most).round()),
            ),
            painter: (canvas) => minutes[i] == 0
                ? canvas.rect(0, 0, canvas.width, 1, c.textFaint)
                : canvas.key(
                    i == lit ? c.fill : c.key,
                    colors: c,
                    effects: t.relief,
                    corner: PixelCorners.small,
                    front: 0,
                  ),
          ),
          const PixelGapY(3),
          _set(
            names[i],
            t.textTheme.caption.copyWith(
              color: i == lit ? c.text : c.textMuted,
            ),
            lines: 1,
            align: TextAlign.center,
          ),
        ],
      ),
    );
    final said = [
      for (final (i, name) in names.indexed)
        [name, w.duration(minutes[i])].join(' '),
    ];
    return Semantics(
      container: true,
      label: onPressed == null ? [label, ...said].join(w.listSeparator) : label,
      excludeSemantics: onPressed == null,
      child: LayoutBuilder(
        builder: (context, box) {
          final grid = context.grid, gap = names.length > 5 ? 3 : 5;
          final wide =
              (grid.floor(box.maxWidth) - gap * (names.length - 1)) ~/
              names.length;
          final column = math.min(wide, 60);
          final told = minutes.every(
            (minutes) =>
                widthOfAll(context, [
                  TextSpan(text: w.duration(minutes)),
                ], t.textTheme.caption) <=
                grid.art(column),
          );
          final bars = Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: grid.art(gap),
            children: [
              for (var i = 0; i < names.length; i++)
                SizedBox(
                  width: grid.art(column),
                  child: onPressed == null
                      ? bar(i, told: told)
                      : _Press(
                          onPressed: () => onPressed!(i),
                          label: said[i],
                          checked: i == lit,
                          role: RawButtonRole.radio,
                          inside: false,
                          child: bar(i, told: told),
                        ),
                ),
            ],
          );
          return told
              ? bars
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExcludeSemantics(
                      child: PixelText.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: names[lit],
                              style: context.kit.text(context).quiet,
                            ),
                            TextSpan(text: ' ${w.duration(minutes[lit])}'),
                          ],
                        ),
                        style: t.textTheme.title,
                      ),
                    ),
                    const PixelGapY(3),
                    bars,
                  ],
                );
        },
      ),
    );
  }
}
