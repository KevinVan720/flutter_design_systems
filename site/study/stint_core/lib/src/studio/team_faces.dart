import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../stint_core.dart';
import 'studio.dart';

/// Who is on a project, on one line at every width: as many faces as have room, and
/// after them how many more there are, on a face of its own.
class TeamFaces extends StatelessWidget {
  /// The faces of [who].
  const TeamFaces(
    this.who, {
    super.key,
    required this.size,
    this.height,
    this.gap = 4,
    required this.face,
    required this.more,
  });

  final List<String> who;

  /// How wide each is, beside words of every size: people and agents are of one.
  final double size;

  /// How high each is; [size] when null.
  final double? height;

  /// What stands free between two of them. Below zero each lies over the next.
  final double gap;

  /// The face of a teammate.
  final Widget Function(String who) face;

  /// The face for so many more.
  final Widget Function(int count) more;

  double _widthOf(int faces) => faces * (size + gap) - gap;

  /// How many faces stand in a line [room] wide, the one for the rest among them.
  int _facesIn(double room) {
    if (!room.isFinite) return who.length;
    // Half a pixel is no reason to leave one out.
    final fit = ((room + gap + .5) / (size + gap)).floor();
    return math.min(who.length, math.max(2, fit));
  }

  /// How wide a line of [faces] is, or of all where they are fewer.
  double widthFor(int faces) => _widthOf(math.min(faces, who.length));

  @override
  Widget build(BuildContext context) => _TeamRoom(
    least: widthFor(2),
    most: widthFor(who.length),
    height: height ?? size,
    child: LayoutBuilder(
      builder: (context, box) {
        final faces = _facesIn(box.maxWidth);
        final shown = faces < who.length ? faces - 1 : faces;
        final rest = who.skip(shown);
        final line = [
          for (final one in who.take(shown)) face(one),
          if (rest.isNotEmpty)
            Semantics(
              image: true,
              label: rest
                  .map(context.crew.c.personName)
                  .join(context.words.listSeparator),
              child: ExcludeSemantics(child: more(rest.length)),
            ),
        ];
        return SizedBox(
          width: _widthOf(line.length),
          height: height ?? size,
          child: Stack(
            children: [
              // The first lies over the next.
              for (final (i, one) in line.indexed.toList().reversed)
                PositionedDirectional(
                  start: i * (size + gap),
                  top: 0,
                  bottom: 0,
                  width: size,
                  child: FittedBox(fit: BoxFit.scaleDown, child: one),
                ),
            ],
          ),
        );
      },
    ),
  );
}

/// [words], and at the end of their line a project's [team]: as many faces as the
/// words leave room for.
class WordsAndTeam extends MultiChildRenderObjectWidget {
  WordsAndTeam({
    super.key,
    required Widget words,
    required TeamFaces team,
    this.spacing = 12,
    this.atFoot = false,
  }) : super(children: [words, team]);

  /// What stands free between them at least.
  final double spacing;

  /// Whether the faces stand at the foot of the words rather than in their middle.
  final bool atFoot;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWordsAndTeam(spacing, atFoot, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderWordsAndTeam)
        ..spacing = spacing
        ..atFoot = atFoot
        ..direction = Directionality.of(context)
        ..markNeedsLayout();
}

class _BesideParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderWordsAndTeam extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BesideParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BesideParentData> {
  _RenderWordsAndTeam(this.spacing, this.atFoot, this.direction);

  double spacing;
  bool atFoot;
  TextDirection direction;

  RenderBox get _words => firstChild!;
  RenderBox get _team => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BesideParentData) {
      child.parentData = _BesideParentData();
    }
  }

  (Size, Size) _sizes(double width, ChildLayouter layout) {
    final least = _team.getMinIntrinsicWidth(double.infinity);
    final words = layout(
      _words,
      BoxConstraints(maxWidth: math.max(0, width - spacing - least)),
    );
    final team = layout(
      _team,
      BoxConstraints(maxWidth: math.max(least, width - spacing - words.width)),
    );
    return (words, team);
  }

  Size _whole(BoxConstraints constraints, Size words, Size team) =>
      constraints.constrain(
        Size(
          constraints.hasBoundedWidth
              ? constraints.maxWidth
              : words.width + spacing + team.width,
          math.max(words.height, team.height),
        ),
      );

  @override
  void performLayout() {
    final (words, team) = _sizes(
      constraints.maxWidth,
      ChildLayoutHelper.layoutChild,
    );
    size = _whole(constraints, words, team);
    final ltr = direction == TextDirection.ltr;
    double top(Size of) => (size.height - of.height) / (atFoot ? 1 : 2);
    (_words.parentData! as _BesideParentData).offset = Offset(
      ltr ? 0 : size.width - words.width,
      top(words),
    );
    (_team.parentData! as _BesideParentData).offset = Offset(
      ltr ? size.width - team.width : 0,
      top(team),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (words, team) = _sizes(
      constraints.maxWidth,
      ChildLayoutHelper.dryLayoutChild,
    );
    return _whole(constraints, words, team);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _words.getMinIntrinsicWidth(double.infinity) +
      spacing +
      _team.getMinIntrinsicWidth(double.infinity);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _words.getMaxIntrinsicWidth(double.infinity) +
      spacing +
      _team.getMaxIntrinsicWidth(double.infinity);

  double _heightAt(double width) => math.max(
    _words.getMaxIntrinsicHeight(
      math.max(
        0,
        width - spacing - _team.getMinIntrinsicWidth(double.infinity),
      ),
    ),
    _team.getMaxIntrinsicHeight(double.infinity),
  );

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

/// How many people and agents are on [project], which the words of its card end with:
/// all their names would be a long wait, and stand in the project itself.
String teamWords(BuildContext context, String project) {
  final members = context.crew.roomOf(project).members;
  final helpers = members.where((who) => agentOf(who) != null).length;
  // Maya is on every one of her projects.
  return context.words.teamCount(1 + members.length - helpers, helpers);
}

/// What stands on a face: the name of [who], or how many [more] there are, in two
/// words as a name is, for the first letters of both.
String nameOnFace(BuildContext context, String who, {int more = 0}) => more > 0
    ? '+ ${context.words.number(more)}'
    : context.crew.c.personName(who);

/// Tells the cards that are as high as the highest beside them how much room a line
/// of faces wants: it is of one height at every width.
class _TeamRoom extends SingleChildRenderObjectWidget {
  const _TeamRoom({
    required this.least,
    required this.most,
    required this.height,
    required super.child,
  });

  final double least, most, height;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTeamRoom(least, most, height);

  @override
  void updateRenderObject(BuildContext context, _RenderTeamRoom renderObject) {
    if (renderObject.least == least &&
        renderObject.most == most &&
        renderObject.height == height) {
      return;
    }
    renderObject
      ..least = least
      ..most = most
      ..height = height
      ..markNeedsLayout();
  }
}

class _RenderTeamRoom extends RenderProxyBox {
  _RenderTeamRoom(this.least, this.most, this.height);

  double least, most, height;

  @override
  double computeMinIntrinsicWidth(double height) => least;

  @override
  double computeMaxIntrinsicWidth(double height) => most;

  @override
  double computeMinIntrinsicHeight(double width) => height;

  @override
  double computeMaxIntrinsicHeight(double width) => height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(Size(most, height));

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;
}
