part of '../stint_we_design.dart';

/// Each teammate's colour, from WeUI's palette.
const _tints = <String, Color>{
  'maya': Color(0xFFFA9D3B),
  'sam': Color(0xFF6467F0),
  'noor': Color(0xFFD8A100),
  'inez': Color(0xFF1485EE),
  'leo': Color(0xFF74A800),
  'quill': Color(0xFF10AEFF),
  'tally': Color(0xFF07C160),
  'pin': Color(0xFFFA5151),
};

const _agentIcons = <String, WeIconData>{
  'quill': WeIcons.pencilFilled,
  'tally': WeIcons.chart,
  'pin': WeIcons.pin,
};

const _projectIcons = [
  WeIcons.palette,
  WeIcons.noteFilled,
  WeIcons.shopFilled,
  WeIcons.locationFilled,
  WeIcons.albumFilled,
];

/// The signs a new project can have.
const _newProjectIcons = [
  WeIcons.discoverFilled,
  WeIcons.cameraFilled,
  WeIcons.palette,
  WeIcons.bellringOnFilled,
  WeIcons.shopFilled,
  WeIcons.homeFilled,
  WeIcons.starFilled,
  WeIcons.likeFilled,
];

const _projectTints = [
  Color(0xFF07C160),
  Color(0xFF1485EE),
  Color(0xFFFA9D3B),
  Color(0xFF6467F0),
  Color(0xFFFA5151),
];

(WeIconData, Color) _projectLook(BuildContext context, String project) {
  if (context.crew.signOf(project) case (:final sign, :final hue)) {
    return (
      _newProjectIcons[sign],
      _projectTints[hue.hashCode.abs() % _projectTints.length],
    );
  }
  final i = math.max(0, everyProject.indexWhere((p) => p.id == project));
  return (_projectIcons[i], _projectTints[i]);
}

const _white = Color(0xFFFFFFFF);

/// A sign in white on a colour of its own.
class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.color, {required this.size, this.round = false});

  final WeIconData icon;
  final Color color;
  final double size;
  final bool round;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(round ? size / 2 : size / 9),
      ),
      child: Center(
        child: WeIcon(
          icon,
          size: size * .6,
          color: _white,
          applyTextScaling: false,
        ),
      ),
    ),
  );
}

/// A teammate's picture, as a chat app has them: a person's initials on a square
/// with small corners, an agent's sign in a circle, as its small programs have.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = nameOnFace(context, who, more: more), icon = _agentIcons[who];
    if (icon != null) {
      return Semantics(
        label: name,
        image: true,
        child: ExcludeSemantics(
          child: _Tile(icon, _tints[who]!, size: size, round: true),
        ),
      );
    }
    return WeAvatar(
      size: size,
      semanticLabel: name,
      initials: initialsOf(context.words.avatarName(name)),
      style: WeStyle(
        backgroundColor: WidgetStatePropertyAll(
          _tints[who] ?? context.colors.fill,
        ),
        foregroundColor: WidgetStatePropertyAll(
          more > 0
              ? context.colors.inkHalf
              : lettersOn(_tints[who]!, dark: const Color(0xE6000000)),
        ),
        borderRadius: WidgetStatePropertyAll(BorderRadius.circular(size / 9)),
      ),
    );
  }
}

/// A circle that waits to be ticked.
class _Circle extends StatelessWidget {
  const _Circle({this.size, this.color});

  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size ?? 24,
    child: Padding(
      padding: EdgeInsets.all((size ?? 24) / 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: color ?? IconTheme.of(context).color ?? context.colors.ink,
            width: 1.5,
          ),
        ),
      ),
    ),
  );
}

/// A sign for its words, which stand beside it under a pointer.
class _Tool extends StatelessWidget {
  const _Tool(
    this.icon, {
    super.key,
    required this.label,
    required this.onPressed,
    this.hint,
    this.chosen = false,
    this.inRail = false,
  });

  final WeIconData icon;

  /// Whether it stands in the bar at the side, among others over each other.
  final bool inRail;

  /// Whether what it leads to is open.
  final bool chosen;
  final String label;
  final String? hint;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => WeTooltip(
    message: hint ?? label,
    side: inRail ? WeSide.end : WeSide.below,
    child: WeIconButton(
      icon: WeIcon(icon),
      semanticLabel: label,
      onPressed: onPressed,
      style: chosen
          ? WeStyle(
              foregroundColor: WidgetStatePropertyAll(context.colors.accent),
            )
          : null,
    ),
  );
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
          final quiet = context.kit.text(context).quiet;
          return Opacity(
            opacity: states.contains(WidgetState.pressed) ? .5 : 1,
            child: WeSurface(
              face: WeFace(
                radius: context.look.corners.tag,
                focus: states.contains(WidgetState.focused),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 24),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 2,
                  children: [
                    Flexible(child: Text(label, style: quiet)),
                    WeIcon(
                      open ? WeIcons.chevronUp : WeIcons.chevronDown,
                      size: 16,
                      color: quiet.color,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// A value that opens what else it may be: its words at the end of a cell, and
/// the sign that there is more.
class _Pick extends StatelessWidget {
  const _Pick({
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final String label, value;
  final void Function(BuildContext anchor) onPressed;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (anchor) => RawButton(
      onPressed: () => onPressed(anchor),
      semanticLabel: label,
      semanticValue: value,
      excludeSemantics: true,
      builder: (context, states, _) {
        final ink = context.colors.inkMuted;
        return RawTapTargetPadding(
          alignment: AlignmentDirectional.centerEnd,
          child: Opacity(
            opacity: states.contains(WidgetState.pressed) ? .5 : 1,
            child: WeSurface(
              face: WeFace(
                radius: context.look.corners.tag,
                focus: states.contains(WidgetState.focused),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 24),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Flexible(
                      child: Text(
                        value,
                        style: context.type.body.copyWith(
                          color: states.contains(WidgetState.hovered)
                              ? context.colors.ink
                              : ink,
                        ),
                      ),
                    ),
                    // Its drawing ends on the edge.
                    SizedBox(
                      width: 10,
                      height: 16,
                      child: OverflowBox(
                        maxWidth: 16,
                        child: WeIcon(
                          WeIcons.chevronDown,
                          size: 16,
                          color: ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// The answers to a question: the foot of its notice, a cell for each, with the
/// one an agent would give in green.
class _Answers extends StatelessWidget {
  const _Answers(this.answers);

  final List<(String, VoidCallback)> answers;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, style = context.type.label;
    final side = _OnWhite.sideOf(context) ?? _side;
    final corner = Radius.circular(context.look.corners.card);
    return StintRow(
      reach: EdgeInsets.fromLTRB(side, 0, side, side),
      row: LayoutBuilder(
        builder: (context, box) {
          final each = box.maxWidth / answers.length - 24;
          final beside = answers.every(
            (answer) =>
                widthOfAll(context, [TextSpan(text: answer.$1)], style) <= each,
          );
          // The one to give stands at the end, or on top of the others.
          final order = beside ? answers.reversed.toList() : answers;
          Widget cell(int i) => _Answer(
            order[i].$1,
            order[i].$2,
            main: order[i].$1 == answers.first.$1,
            corners: BorderRadiusDirectional.only(
              bottomStart: i == 0 && beside || i == order.length - 1 && !beside
                  ? corner
                  : Radius.zero,
              bottomEnd: i == order.length - 1 ? corner : Radius.zero,
            ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, _)
                  in (beside ? [order.first] : order).indexed) ...[
                SizedBox(height: .5, child: ColoredBox(color: c.line)),
                if (!beside)
                  cell(i)
                else
                  Row(
                    children: [
                      for (final (i, _) in order.indexed) ...[
                        if (i > 0)
                          SizedBox(
                            width: .5,
                            height: 52,
                            child: ColoredBox(color: c.line),
                          ),
                        Expanded(child: cell(i)),
                      ],
                    ],
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer(
    this.label,
    this.onPressed, {
    required this.main,
    required this.corners,
  });

  final String label;
  final VoidCallback onPressed;
  final bool main;
  final BorderRadiusDirectional corners;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) {
      final c = context.colors;
      return WeSurface(
        face: WeFace(
          fill:
              states.contains(WidgetState.pressed) ||
                  states.contains(WidgetState.hovered)
              ? c.hover
              : const Color(0x00000000),
          corners: corners.resolve(Directionality.of(context)),
          focus: states.contains(WidgetState.focused),
          focusGap: -4,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Center(
              heightFactor: 1,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.type.label.copyWith(
                  color: main ? c.accent : c.ink,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
