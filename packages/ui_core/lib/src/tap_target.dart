import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'backdrop_blur.dart';
import 'internal/face_scope.dart';
import 'internal/line_target.dart';
import 'platform.dart';

/// Whether controls are used with a finger or with a pointer, such as a mouse.
///
/// {@category Accessibility}
enum RawInput {
  /// A finger: tap targets are at least [RawTapTargets.touch].
  touch,

  /// A mouse, trackpad or pen: tap targets are at least
  /// [RawTapTargets.pointer].
  pointer;

  /// The input of [platform]: [touch] on Android, iOS and Fuchsia, [pointer] on
  /// macOS, Windows and Linux.
  static RawInput forPlatform(TargetPlatform platform) => switch (platform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.fuchsia => touch,
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => pointer,
  };
}

/// The smallest tap targets: 40 by 40 for a finger and 24 by 24 for a pointer,
/// unless a [RawTapTargetScope] sets others.
///
/// 24 is the least that WCAG 2.2 asks for (level AA). Use [material] (48) or
/// [cupertino] (44) to meet a platform's own guideline. [RawTapTargetPadding]
/// gives a control this size, and `DesignTapTargetCheck` in
/// `package:ui_core_test` tests a screen for it. A [RawDensity] never makes a
/// target smaller.
///
/// ```dart
/// RawTapTargetScope(targets: RawTapTargets.material, child: app)
/// ```
///
/// {@category Accessibility}
@immutable
class RawTapTargets with Diagnosticable {
  /// The smallest targets for [touch] and [pointer]. A null [input] follows the
  /// platform.
  const RawTapTargets({
    this.touch = const Size.square(40),
    this.pointer = const Size.square(24),
    this.input,
  }) : _outOfLine = null;

  // These in a line of words, and what they were outside it.
  const RawTapTargets._(
    this._outOfLine, {
    required this.touch,
    required this.pointer,
    required this.input,
  });

  // The targets [inLine] was asked of; null out of a line.
  final RawTapTargets? _outOfLine;

  /// 40 by 40 for a finger, 24 by 24 for a pointer.
  static const RawTapTargets fallback = RawTapTargets();

  /// The size Android and Material ask for: 48 by 48 for a finger, 24 by 24 for
  /// a pointer.
  static const RawTapTargets material = RawTapTargets(touch: Size.square(48));

  /// The size Apple asks for on iOS and iPadOS: 44 by 44 for a finger, 24 by 24
  /// for a pointer.
  static const RawTapTargets cupertino = RawTapTargets(touch: Size.square(44));

  /// The smallest target for a finger.
  final Size touch;

  /// The smallest target for a pointer.
  final Size pointer;

  /// What the controls are used with; null follows the platform
  /// ([RawInput.forPlatform]).
  final RawInput? input;

  /// What the controls are used with on [platform], or on the current one when
  /// null.
  RawInput inputOn([TargetPlatform? platform]) =>
      input ??
      RawInput.forPlatform(platform ?? _platform ?? defaultTargetPlatform);

  // The platform a RawPlatformScope gave [of], for an input left to the
  // platform; null: the device's.
  TargetPlatform? get _platform => null;

  /// The smallest target for [input].
  Size sizeFor(RawInput input) => switch (input) {
    RawInput.touch => touch,
    RawInput.pointer => pointer,
  };

  /// The smallest target on [platform], or on the current one when null.
  Size sizeOn([TargetPlatform? platform]) => sizeFor(inputOn(platform));

  /// How wide the area is that takes a control's taps on [platform], or on the
  /// current one when null. It is the width of [sizeOn], and for controls in a
  /// line of text ([inLine]) the width they would have outside it.
  double reachOn([TargetPlatform? platform]) =>
      (_outOfLine ?? this).sizeFor(inputOn(platform)).width;

  /// The old name of [sizeFor].
  @Deprecated('Use sizeFor. This was renamed in ui_core 3.1.0.')
  Size floorFor(RawInput input) => sizeFor(input);

  /// The old name of [sizeOn].
  @Deprecated('Use sizeOn. This was renamed in ui_core 3.1.0.')
  Size floorOn([TargetPlatform? platform]) => sizeOn(platform);

  /// The smallest targets at [context]: those of the nearest
  /// [RawTapTargetScope], or [fallback]. Without an [input] of their own they
  /// follow [RawPlatformScope.of].
  static RawTapTargets of(BuildContext context) {
    final targets = maybeOf(context) ?? fallback;
    final platform = RawPlatformScope.maybeOf(context);
    if (platform == null || targets.input != null) return targets;
    return _PlatformTapTargets(targets, platform);
  }

  /// Those of the nearest [RawTapTargetScope]; null without one.
  static RawTapTargets? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawTapTargetScope>()?.targets;

  /// The targets for controls in a line of text, such as breadcrumbs or the
  /// fields of a date: as high as before but only as wide as their text, so
  /// that no gap stands round a short word. A tap beside a short word still
  /// counts, up to halfway to the next one.
  ///
  /// Put a [RawTapTargetScope] with these round the line:
  ///
  /// ```dart
  /// RawTapTargetScope(
  ///   targets: RawTapTargets.of(context).inLine,
  ///   child: const Text('Files / A / Drafts'),
  /// )
  /// ```
  RawTapTargets get inLine => RawTapTargets._(
    _outOfLine ?? this,
    touch: Size(0, touch.height),
    pointer: Size(0, pointer.height),
    input: input,
  );

  /// A copy with the given fields replaced.
  RawTapTargets copyWith({Size? touch, Size? pointer, RawInput? input}) {
    return RawTapTargets._(
      _outOfLine,
      touch: touch ?? this.touch,
      pointer: pointer ?? this.pointer,
      input: input ?? this.input,
    );
  }

  /// Targets between [a] and [b]. Sizes blend and are never negative; [input]
  /// switches halfway.
  static RawTapTargets lerp(RawTapTargets a, RawTapTargets b, double t) {
    if (identical(a, b)) return a;
    Size between(Size x, Size y) {
      final size = Size.lerp(x, y, t)!;
      return Size(math.max(0, size.width), math.max(0, size.height));
    }

    return RawTapTargets(
      touch: between(a.touch, b.touch),
      pointer: between(a.pointer, b.pointer),
      input: t < 0.5 ? a.input : b.input,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RawTapTargets &&
      other.touch == touch &&
      other.pointer == pointer &&
      other.input == input &&
      other._outOfLine == _outOfLine &&
      other._platform == _platform;

  @override
  int get hashCode => Object.hash(touch, pointer, input, _outOfLine, _platform);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Size>('touch', touch, defaultValue: fallback.touch),
      )
      ..add(
        DiagnosticsProperty<Size>(
          'pointer',
          pointer,
          defaultValue: fallback.pointer,
        ),
      )
      ..add(EnumProperty<RawInput>('input', input, defaultValue: null));
  }
}

// Targets that leave the input to the platform, read under a
// RawPlatformScope: the scope's platform stands for the device's.
class _PlatformTapTargets extends RawTapTargets {
  _PlatformTapTargets(RawTapTargets targets, this._platform)
    : super._(
        targets._outOfLine,
        touch: targets.touch,
        pointer: targets.pointer,
        input: null,
      );

  @override
  final TargetPlatform _platform;

  @override
  RawTapTargets get inLine => _PlatformTapTargets(super.inLine, _platform);

  @override
  RawTapTargets copyWith({Size? touch, Size? pointer, RawInput? input}) {
    final changed = super.copyWith(
      touch: touch,
      pointer: pointer,
      input: input,
    );
    return input != null ? changed : _PlatformTapTargets(changed, _platform);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<TargetPlatform>('platform', _platform));
  }
}

/// Sets the smallest tap [targets] for the controls below it.
///
/// ```dart
/// RawTapTargetScope(
///   targets: RawTapTargets.material,
///   child: const Text('App'),
/// )
/// ```
///
/// {@category Accessibility}
class RawTapTargetScope extends InheritedTheme {
  /// Sets [targets] for [child].
  const RawTapTargetScope({
    super.key,
    required this.targets,
    required super.child,
  });

  /// The smallest tap targets below this widget.
  final RawTapTargets targets;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      RawTapTargetScope(targets: targets, child: child);

  @override
  bool updateShouldNotify(RawTapTargetScope oldWidget) =>
      targets != oldWidget.targets;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<RawTapTargets>('targets', targets));
  }
}

/// Gives [child] a tap target of at least [minSize]: a tap anywhere in it goes
/// to the child's centre, and a screen reader outlines all of it.
///
/// The extra space counts in the layout. [alignment] says where the child
/// stands in it; use [AlignmentDirectional.centerStart] to keep a small
/// checkbox in line with the text above it.
///
/// It doesn't make what is drawn any larger; give a control its own height for
/// that. Set [mergeSemantics] to false when the child holds several controls.
///
/// ```dart
/// RawTapTargetPadding(
///   child: RawButton(onPressed: onPressed, builder: face),
/// )
/// ```
///
/// A checkbox at the start of a column:
///
/// ```dart
/// RawTapTargetPadding(
///   alignment: AlignmentDirectional.centerStart,
///   child: RawButton(onPressed: onPressed, builder: face),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Accessibility}
class RawTapTargetPadding extends SingleChildRenderObjectWidget {
  /// Gives [child] at least [minSize], placed by [alignment].
  const RawTapTargetPadding({
    super.key,
    this.minSize,
    this.alignment = AlignmentDirectional.center,
    this.mergeSemantics = true,
    required Widget super.child,
  });

  /// The smallest size; null uses the nearest [RawTapTargetScope]'s
  /// ([RawTapTargets.sizeOn]).
  final Size? minSize;

  /// Where the child stands in its target.
  final AlignmentGeometry alignment;

  /// Whether a screen reader reads the child as one control. Set it to false
  /// for a child that holds several.
  final bool mergeSemantics;

  Size _floor(BuildContext context) =>
      minSize ?? RawTapTargets.of(context).sizeOn();

  // In a line of words, with no least width: how wide a tap reaches it.
  double _reach(BuildContext context) {
    final targets = RawTapTargets.of(context);
    return targets._outOfLine == null || _floor(context).width > 0
        ? 0
        : targets.reachOn();
  }

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPadding(
    _reach(context),
    _floor(context),
    alignment: alignment,
    textDirection: Directionality.maybeOf(context),
    devicePixelRatio: _ratio(context),
    mergeSemantics: mergeSemantics,
  ).._merged = FaceScope.isIn(context);

  static double _ratio(BuildContext context) =>
      MediaQuery.maybeDevicePixelRatioOf(context) ??
      View.maybeOf(context)?.devicePixelRatio ??
      1;

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTapTargetPadding renderObject,
  ) {
    if (renderObject is _RenderPadding) {
      renderObject.reachWidth = _reach(context);
    }
    renderObject
      ..minSize = _floor(context)
      ..alignment = alignment
      ..textDirection = Directionality.maybeOf(context)
      ..devicePixelRatio = _ratio(context)
      ..mergeSemantics = mergeSemantics
      .._mergeInto(face: FaceScope.isIn(context));
    // Flutter keeps, for each semantics node, the place on the screen of the
    // nodes under it, and works it out again only for what was laid out
    // since. A target built again on a page a dialog covers can be read with
    // that place out of date, and `PipelineOwner.flushSemantics` throws a
    // null check (https://github.com/flutter/flutter/issues/195316). Laid out
    // again, the target has Flutter work out its control's place afresh. A
    // semantics update alone is not enough: it throws the same way in a
    // merged row. Only while a screen reader is on, and only the target: its
    // child keeps its layout.
    // TODO(wenkaifan0720): remove once the least Flutter ui_core takes has
    // https://github.com/flutter/flutter/pull/192724.
    if (renderObject.owner?.semanticsOwner != null) {
      renderObject.markNeedsLayout();
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Size>('minSize', minSize, defaultValue: null))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: AlignmentDirectional.center,
        ),
      )
      ..add(
        FlagProperty(
          'mergeSemantics',
          value: mergeSemantics,
          ifFalse: 'parts heard apart',
        ),
      );
  }
}

/// The render object of [RawTapTargetPadding].
///
/// {@category Accessibility}
class RenderTapTargetPadding extends RenderShiftedBox
    implements RawPaintsNothing {
  /// The old name of [visibleRectOf].
  @Deprecated('Use visibleRectOf. This was renamed in ui_core 3.1.0.')
  static Rect faceRectOf(RenderBox box) => visibleRectOf(box);

  /// Where the drawn control stands in [box], in the box's coordinates, leaving
  /// out the empty tap target round it. The whole box when it has no such
  /// target.
  static Rect visibleRectOf(RenderBox box) {
    RenderObject node = box;
    var offset = Offset.zero;
    while (true) {
      RenderObject? next;
      var count = 0;
      node.visitChildren((child) {
        next = child;
        count++;
      });
      final child = next;
      if (count != 1 || child == null) return Offset.zero & box.size;
      final data = child.parentData;
      if (data is BoxParentData) offset += data.offset;
      if (node is RenderTapTargetPadding &&
          child is RenderBox &&
          child.hasSize) {
        return offset & child.size;
      }
      node = child;
    }
  }

  /// A target of at least [minSize] with [child] placed by [alignment], on
  /// whole pixels at [devicePixelRatio].
  RenderTapTargetPadding(
    Size minSize, {
    AlignmentGeometry alignment = AlignmentDirectional.center,
    TextDirection? textDirection,
    double devicePixelRatio = 1,
    bool mergeSemantics = true,
    RenderBox? child,
  }) : assert(minSize.isFinite, 'a tap target is finite: $minSize'),
       assert(devicePixelRatio > 0, 'a pixel ratio is positive'),
       _minSize = minSize,
       // Private fields set from named parameters, which initializing
       // formals cannot be.
       // ignore: prefer_initializing_formals
       _alignment = alignment,
       // As _alignment.
       // ignore: prefer_initializing_formals
       _textDirection = textDirection,
       _devicePixelRatio = devicePixelRatio,
       // As _alignment.
       // ignore: prefer_initializing_formals
       _mergeSemantics = mergeSemantics,
       super(child);

  /// The device pixels in one logical pixel; the child is placed on whole ones.
  double get devicePixelRatio => _devicePixelRatio;
  double _devicePixelRatio;
  set devicePixelRatio(double value) {
    assert(value > 0, 'a pixel ratio is positive');
    if (_devicePixelRatio == value) return;
    _devicePixelRatio = value;
    markNeedsLayout();
  }

  // Where a child [face] large stands in a target [size] large: placed by
  // the alignment, then onto whole device pixels toward the start edge (and
  // the top). A face flush with an edge stays flush.
  Offset _place(Size size, Size face) {
    final free = size - face as Offset;
    final raw = _resolved.alongOffset(free);
    final r = devicePixelRatio;
    double down(double v) => (v * r + 1e-6).floorToDouble() / r;
    double snap(double v, double room, {required bool fromEnd}) {
      if (v <= 0 || v >= room) return v;
      return fromEnd ? room - down(room - v) : down(v);
    }

    return Offset(
      snap(raw.dx, free.dx, fromEnd: textDirection == TextDirection.rtl),
      snap(raw.dy, free.dy, fromEnd: false),
    );
  }

  /// Where the child stands in the target.
  AlignmentGeometry get alignment => _alignment;
  AlignmentGeometry _alignment;
  set alignment(AlignmentGeometry value) {
    if (_alignment == value) return;
    _alignment = value;
    markNeedsLayout();
  }

  /// The direction that [alignment] is resolved in; a directional alignment
  /// needs one.
  TextDirection? get textDirection => _textDirection;
  TextDirection? _textDirection;
  set textDirection(TextDirection? value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  Alignment get _resolved {
    final at = alignment;
    // Centred across, it reads the same either way.
    if (at is AlignmentDirectional && at.start == 0) return Alignment(0, at.y);
    assert(
      at is Alignment || textDirection != null,
      'a tap target aligned to its start or end needs a Directionality',
    );
    return at.resolve(textDirection);
  }

  /// The smallest size of the target.
  Size get minSize => _minSize;
  Size _minSize;
  set minSize(Size value) {
    assert(value.isFinite, 'a tap target is finite: $value');
    if (_minSize == value) return;
    _minSize = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(child?.getMinIntrinsicWidth(height) ?? 0, minSize.width);

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(child?.getMinIntrinsicHeight(width) ?? 0, minSize.height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(child?.getMaxIntrinsicWidth(height) ?? 0, minSize.width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(child?.getMaxIntrinsicHeight(width) ?? 0, minSize.height);

  Size _sized(BoxConstraints constraints, Size face) => constraints.constrain(
    Size(
      math.max(face.width, minSize.width),
      math.max(face.height, minSize.height),
    ),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.constrain(minSize);
    return _sized(constraints, child.getDryLayout(constraints));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final at = child.getDryBaseline(constraints, baseline);
    if (at == null) return null;
    final face = child.getDryLayout(constraints);
    return at + _place(_sized(constraints, face), face).dy;
  }

  /// Where the child stands after the last layout; null without a child or
  /// before a layout. Override it when only some of the child is drawn.
  // ignore: deprecated_member_use_from_same_package, a subclass may still override the old name.
  Rect? get visibleRect => faceRect;

  /// The old name of [visibleRect]. A subclass that overrides it still works.
  @Deprecated('Use visibleRect. This was renamed in ui_core 3.1.0.')
  Rect? get faceRect => _visibleRect;
  Rect? _visibleRect;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      _visibleRect = null;
      size = constraints.constrain(minSize);
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = _sized(constraints, child.size);
    final at = _place(size, child.size);
    (child.parentData! as BoxParentData).offset = at;
    _visibleRect = at & child.size;
  }

  /// Whether a screen reader reads the child as one control.
  bool get mergeSemantics => _mergeSemantics;
  bool _mergeSemantics;
  set mergeSemantics(bool value) {
    if (_mergeSemantics == value) return;
    _mergeSemantics = value;
    markNeedsSemanticsUpdate();
  }

  // Whether it is in the visible box of a named button, which is the node.
  bool _merged = false;
  void _mergeInto({required bool face}) {
    if (_merged == face) return;
    _merged = face;
    markNeedsSemanticsUpdate();
  }

  // The control's one node spans the target, as a Material padded
  // control's does (its Semantics stands outside its padding): what the
  // child says merges into it.
  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (child == null || _merged || !mergeSemantics) return;
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    final child = this.child;
    if (child == null || !size.contains(position)) return false;
    final centre = child.size.center(Offset.zero);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(centre),
      position: centre,
      hitTest: (result, position) => child.hitTest(result, position: centre),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Size>('minSize', minSize))
      ..add(DiagnosticsProperty<AlignmentGeometry>('alignment', alignment))
      ..add(DoubleProperty('devicePixelRatio', devicePixelRatio))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      );
  }
}

// The target a [RawTapTargetPadding] makes, which reaches past its box in a line
// of words.
class _RenderPadding extends RenderTapTargetPadding with LineReach {
  _RenderPadding(
    this._reachWidth,
    super.minSize, {
    super.alignment,
    super.textDirection,
    super.devicePixelRatio,
    super.mergeSemantics,
  });

  @override
  double get reachWidth => _reachWidth;
  double _reachWidth;
  set reachWidth(double value) {
    if (_reachWidth == value) return;
    _reachWidth = value;
    markNeedsSemanticsUpdate();
  }

  @override
  Rect get semanticBounds =>
      _merged || !mergeSemantics ? super.semanticBounds : reach;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      super.hitTest(result, position: position) ||
      hitBeside(
        result,
        position,
        (result, position) => super.hitTest(result, position: position),
      );
}

/// How compact controls are, as Material's `VisualDensity`: [vertical] steps
/// change their height and [horizontal] steps their padding. Negative steps
/// make them smaller.
///
/// Tap targets ([RawTapTargets]) keep their size.
///
/// ```dart
/// final height = RawDensity.compact.height(44); // 36
/// ```
///
/// {@category Accessibility}
@immutable
class RawDensity with Diagnosticable {
  /// Steps from the design system's normal size: negative is smaller, positive
  /// larger.
  const RawDensity({
    this.horizontal = 0,
    this.vertical = 0,
    this.heightStep = 4,
    this.paddingStep = 2,
  }) : assert(heightStep >= 0 && paddingStep >= 0);

  /// The design system's normal size.
  static const RawDensity standard = RawDensity();

  /// One step smaller.
  static const RawDensity comfortable = RawDensity(
    horizontal: -1,
    vertical: -1,
  );

  /// Two steps smaller.
  static const RawDensity compact = RawDensity(horizontal: -2, vertical: -2);

  /// What [platform] expects, as in Material: [compact] on macOS, Windows and
  /// Linux, [standard] on Android, iOS and Fuchsia.
  static RawDensity defaultDensityForPlatform(TargetPlatform platform) =>
      switch (RawInput.forPlatform(platform)) {
        RawInput.touch => standard,
        RawInput.pointer => compact,
      };

  /// [defaultDensityForPlatform] for the current platform.
  static RawDensity get adaptivePlatformDensity =>
      defaultDensityForPlatform(defaultTargetPlatform);

  /// How many [paddingStep]s are added to the padding at each side; negative
  /// takes them away.
  final double horizontal;

  /// How many [heightStep]s are added to the height; negative takes them away.
  final double vertical;

  /// How much one [vertical] step adds to the height.
  final double heightStep;

  /// How much one [horizontal] step adds to the padding at each side.
  final double paddingStep;

  /// How much is added to the height.
  double get heightDelta => vertical * heightStep;

  /// How much is added to the padding at each side.
  double get paddingDelta => horizontal * paddingStep;

  /// [height] at this density, and at least [least].
  double height(double height, {double least = 0}) =>
      math.max(least, height + heightDelta);

  /// [padding] at this density. The sides change by [paddingDelta], the top and
  /// bottom by a quarter of [heightDelta]. The sides stay at least [least] and
  /// the top and bottom half of it, unless they were smaller before.
  EdgeInsets padding(EdgeInsets padding, {double least = 0}) {
    if (horizontal == 0 && vertical == 0) return padding;
    double across(double v) => math.max(math.min(least, v), v + paddingDelta);
    double down(double v) =>
        math.max(math.min(least / 2, v), v + heightDelta / 4);
    return EdgeInsets.fromLTRB(
      across(padding.left),
      down(padding.top),
      across(padding.right),
      down(padding.bottom),
    );
  }

  /// A copy with the given fields replaced.
  RawDensity copyWith({
    double? horizontal,
    double? vertical,
    double? heightStep,
    double? paddingStep,
  }) => RawDensity(
    horizontal: horizontal ?? this.horizontal,
    vertical: vertical ?? this.vertical,
    heightStep: heightStep ?? this.heightStep,
    paddingStep: paddingStep ?? this.paddingStep,
  );

  /// A density between [a] and [b].
  static RawDensity lerp(RawDensity a, RawDensity b, double t) {
    if (identical(a, b)) return a;
    double l(double x, double y) => x + (y - x) * t;
    return RawDensity(
      horizontal: l(a.horizontal, b.horizontal),
      vertical: l(a.vertical, b.vertical),
      heightStep: l(a.heightStep, b.heightStep),
      paddingStep: l(a.paddingStep, b.paddingStep),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RawDensity &&
      other.horizontal == horizontal &&
      other.vertical == vertical &&
      other.heightStep == heightStep &&
      other.paddingStep == paddingStep;

  @override
  int get hashCode =>
      Object.hash(horizontal, vertical, heightStep, paddingStep);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('horizontal', horizontal, defaultValue: 0))
      ..add(DoubleProperty('vertical', vertical, defaultValue: 0))
      ..add(DoubleProperty('heightStep', heightStep, defaultValue: 4))
      ..add(DoubleProperty('paddingStep', paddingStep, defaultValue: 2));
  }
}
