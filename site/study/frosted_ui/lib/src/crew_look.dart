part of '../stint_frosted.dart';

extension _Look on BuildContext {
  /// The app round the page, as Frosted has it.
  _WorkspaceState get frosted => host as _WorkspaceState;

  FrostedTextTheme get type => frostedTheme.textTheme;

  /// The corners of what Stint draws itself.
  RawCornerScale get corners => frostedTheme.shapeScheme.corners;

  /// One that is no step of theirs: a row's, an agent's sign.
  double cornerOf(double own) => cornerWith(corners, own);

  FrostedColorScheme get ink => frostedTheme.colorScheme;

  // One size for each of a page's words, wherever it stands: 16 for a name and
  // for what one reads, 14 for the line under it and on a key, 12 for a label.

  /// A row's own words: a task, a file, a rule.
  TextStyle get rowStyle => type.titleMedium.copyWith(color: ink.textPrimary);

  /// The line under them.
  TextStyle get quietStyle =>
      type.bodyMedium.copyWith(color: ink.textSecondary);
}

const _agentSigns = <String, IconData>{
  'quill': LucideIcons.feather,
  'tally': LucideIcons.tally5,
  'pin': LucideIcons.pin,
};

/// Each teammate's own hue, the same in every chart.
const _hues = <String, int>{
  'quill': 0,
  'tally': 6,
  'pin': 2,
  'leo': 0,
  'sam': 5,
  'noor': 3,
  'inez': 7,
  'maya': 1,
};

FrostedHue _hueOf(BuildContext context, String who) =>
    context.frostedTheme.hue(_hues[who] ?? 4);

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

/// A teammate's picture. People are round with their initials, agents a
/// coloured tile with a sign, so that nobody takes one for the other.
class _Face extends StatelessWidget {
  const _Face(this.who, {this.size = 36}) : more = 0;

  /// The face for [more] of a team, who have no room beside the others.
  const _Face.more(this.more, {this.size = 36}) : who = '';

  final String who;
  final int more;
  final double size;

  @override
  Widget build(BuildContext context) {
    final name = nameOnFace(context, who, more: more);
    final sign = _agentSigns[who];
    final hue = _hueOf(context, who);
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: sign == null
              ? FittedBox(
                  child: FrostedAvatar(
                    initialsOf(name),
                    size: FrostedAvatarSize.small,
                  ),
                )
              : DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      context.cornerOf(size * .3),
                    ),
                    gradient: RawLinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [hue.a, hue.b],
                    ),
                    border: Border.all(color: const Color(0x59FFFFFF)),
                  ),
                  child: Icon(sign, size: size * .5, color: hue.foregroundDeep),
                ),
        ),
      ),
    );
  }
}

/// A project's sign and hue.
(IconData, FrostedHue) _signOf(BuildContext context, String project) {
  final crew = context.crew, t = context.frostedTheme;
  if (crew.signOf(project) case (:final sign, :final hue)?) {
    return (_projectSigns[sign], t.hue(hue));
  }
  final i = everyProject.indexWhere((p) => p.id == project);
  return (_projectIcons[math.max(0, i)], t.hue(math.max(0, i)));
}

class _ProjectMark extends StatelessWidget {
  const _ProjectMark(this.project);

  final String project;

  @override
  Widget build(BuildContext context) {
    final (icon, hue) = _signOf(context, project);
    return FrostedIconMark(Icon(icon), hue: hue);
  }
}

/// The room inside every card that holds a list or a heading: their marks share
/// a line down the page, and so do their words.
EdgeInsets _inset(BuildContext context) =>
    EdgeInsets.all(context.isPhone ? 16 : 20);

/// A card with a heading, and a command at its end.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) => FrostedCard(
    padding: _inset(context),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: context.type.titleLarge),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );
}

class _Hairline extends StatelessWidget {
  const _Hairline();
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    child: ColoredBox(color: context.frostedTheme.colorScheme.border),
  );
}

/// A value that opens a small menu, in a quiet button with an arrow.
class _PickOne<T> extends StatelessWidget {
  const _PickOne({
    required this.value,
    required this.options,
    required this.onChanged,
    required this.label,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final chosen = options.firstWhere((o) => o.$1 == value).$2;
    // A value is a word of its row, the size of the name before it, and ends
    // where the row does.
    return Builder(
      builder: (anchor) => FrostedPressable(
        semanticLabel: '$label: $chosen',
        radius: FrostedCorners.r10,
        ringInsets: const EdgeInsets.symmetric(horizontal: -8, vertical: -6),
        onPressed: () async {
          final picked = await FrostedMenu.show<int>(
            anchor,
            semanticLabel: label,
            items: [
              for (final (i, o) in options.indexed)
                FrostedMenuItem(i, Text(o.$2), checked: o.$1 == value),
            ],
          );
          if (picked != null) onChanged(options[picked].$1);
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Flexible(
              child: Text(
                chosen,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.rowStyle.copyWith(
                  color: context.ink.textSecondary,
                ),
              ),
            ),
            Icon(
              LucideIcons.chevronDown,
              size: 16,
              color: context.ink.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// What a line of words offers: a word of it, as Undo after what was done.
class _Word extends StatelessWidget {
  const _Word(this.label, {required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FrostedPressable(
    onPressed: onPressed,
    semanticLabel: label,
    radius: FrostedCorners.r10,
    ringInsets: const EdgeInsets.symmetric(horizontal: -8, vertical: -6),
    child: Text(
      label,
      style: context.quietStyle.copyWith(
        color: context.ink.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
