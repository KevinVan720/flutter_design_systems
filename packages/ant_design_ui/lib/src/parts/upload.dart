import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'progress.dart';
import 'spin.dart';

/// How far a file of an [AntUploadList] has come.
///
/// {@category Inputs}
enum AntUploadStatus {
  /// It is there.
  done,

  /// It is on its way.
  uploading,

  /// It did not arrive.
  error,
}

/// A place in dashes where files are dropped, or chosen with a press.
///
/// What opens the files and what drops them is the app's (a plugin): the app
/// says through [isDropTarget] that some are held over it.
///
/// ```dart
/// AntUploadZone(
///   title: 'Click or drag a file here',
///   hint: 'Up to 20 MB each',
///   isDropTarget: dragging,
///   onPressed: choose,
/// )
/// ```
///
/// {@category Inputs}
class AntUploadZone extends StatelessWidget {
  /// A place that says [title].
  const AntUploadZone({
    super.key,
    required this.title,
    this.hint,
    this.icon = const AntIcon(AntIcons.inboxOutlined),
    required this.onPressed,
    this.isDropTarget = false,
    this.focusNode,
    this.style,
  });

  /// What to do.
  final String title;

  /// More about it, in grey.
  final String? hint;

  /// A sign over the words.
  final Widget icon;

  /// Opens the files; null turns it off.
  final VoidCallback? onPressed;

  /// Whether files are held over it.
  final bool isDropTarget;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its look over [AntThemeData.uploadStyle]: the ground, the dashes, the
  /// corner, the padding, the icon and the words.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).uploadStyle];
    final more = hint;
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      semanticLabel: title,
      semanticHint: hint,
      excludeSemantics: true,
      mouseCursor: AntPart.cursor(layers, enabled: onPressed != null),
      builder: (context, states, _) {
        final part = AntPart(context, layers, {
          ...states,
          if (isDropTarget) WidgetState.hovered,
        });
        final c = part.colors;
        final off = part.isDisabled;
        final active = !off && (part.isHovered || part.isPressed);
        return part.surface(
          AntFace(
            fill: c.fillQuaternary,
            line: active ? c.primary.hover : c.border,
            dashed: true,
            radius: part.corners.lg,
          ),
          child: Padding(
            padding: part.padding(EdgeInsets.all(part.metrics.base)),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconTheme.merge(
                    data: IconThemeData(
                      size: part.look.iconSize ?? 48,
                      color: part.iconInk(
                        off ? c.textQuaternary : c.primary.base,
                      ),
                    ),
                    child: icon,
                  ),
                  SizedBox(height: part.metrics.base),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: part.text(part.type.large, part.ink(part.inkOwn)),
                  ),
                  if (more != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      more,
                      textAlign: TextAlign.center,
                      style: part.type.base.copyWith(
                        color: off ? c.textQuaternary : c.textTertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', title))
      ..add(FlagProperty('isDropTarget', value: isDropTarget, ifTrue: 'target'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// One file of an [AntUploadList] or one picture of an [AntUploadPictures].
///
/// {@category Inputs}
@immutable
class AntUploadFile {
  /// The file [name].
  const AntUploadFile({
    required this.name,
    this.status = AntUploadStatus.done,
    this.progress,
    this.picture,
    this.onPressed,
    this.onRemove,
  });

  /// Its name.
  final String name;

  /// How far it has come.
  final AntUploadStatus status;

  /// How much of it is there, from 0 to 1, while it is on its way.
  final double? progress;

  /// The picture itself, small.
  final Widget? picture;

  /// Opens it.
  final VoidCallback? onPressed;

  /// Takes it away: a button at its end when given.
  final VoidCallback? onRemove;
}

/// The files an app has taken, by name: on their way, there, or failed.
///
/// ```dart
/// AntUploadList(
///   files: [
///     AntUploadFile(name: 'Script.pdf', onRemove: remove),
///     const AntUploadFile(
///       name: 'Harbour.mov',
///       status: AntUploadStatus.uploading,
///       progress: 0.4,
///     ),
///   ],
/// )
/// ```
///
/// {@category Inputs}
class AntUploadList extends StatelessWidget {
  /// The rows of [files].
  const AntUploadList({super.key, required this.files, this.style});

  /// The files.
  final List<AntUploadFile> files;

  /// Its look over [AntThemeData.uploadStyle]: the names and their icons.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [for (final file in files) _FileRow(file: file, style: style)],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('files', files.length))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

class _FileRow extends StatefulWidget {
  const _FileRow({required this.file, required this.style});

  final AntUploadFile file;
  final AntStyle? style;

  @override
  State<_FileRow> createState() => _FileRowState();
}

class _FileRowState extends State<_FileRow> {
  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final file = widget.file;
    final part = AntPart(
      context,
      [
        antInnerStyle([widget.style, AntTheme.of(context).uploadStyle]),
      ],
      {
        if (_over) WidgetState.hovered,
        if (file.status == AntUploadStatus.error) WidgetState.error,
      },
    );
    final c = part.colors;
    final bad = part.isError;
    final open = file.onPressed, remove = file.onRemove;
    final done = file.progress;
    final line = part.type.base.fontSize! * part.type.base.height!;
    final name = Text(
      file.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: part.text(
        part.type.base,
        part.ink(
          bad
              ? c.error.base
              : open == null
              ? c.text
              : c.link.base,
        ),
      ),
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: Padding(
        padding: EdgeInsets.only(top: part.metrics.xs),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            part.surface(
              AntFace(
                fill: c.fillTertiary.withValues(alpha: _over ? null : 0),
                radius: 0,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.textScalerOf(context).scale(line),
                ),
                child: Row(
                  children: [
                    if (file.status == AntUploadStatus.uploading)
                      IconTheme.merge(
                        data: IconThemeData(
                          color: c.textTertiary,
                          size: part.type.base.fontSize,
                        ),
                        child: const ExcludeSemantics(child: AntLoadingIcon()),
                      )
                    else
                      AntIcon(
                        AntIcons.paperClipOutlined,
                        size: part.type.base.fontSize,
                        color: part.iconInk(
                          bad ? c.error.base : c.textTertiary,
                        ),
                      ),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: part.metrics.xs,
                        ),
                        child: open == null
                            ? name
                            : Align(
                                alignment: AlignmentDirectional.centerStart,
                                heightFactor: 1,
                                child: RawButton(
                                  onPressed: open,
                                  mouseCursor: SystemMouseCursors.click,
                                  builder: (context, states, _) =>
                                      AntPart(
                                        context,
                                        const [],
                                        states,
                                      ).surface(
                                        AntFace(
                                          fill: c.container.withValues(
                                            alpha: 0,
                                          ),
                                          radius: part.corners.sm,
                                        ),
                                        child: name,
                                      ),
                                ),
                              ),
                      ),
                    ),
                    if (remove != null)
                      _Remove(
                        name: file.name,
                        // Under a finger it always shows.
                        shown: _over || bad || part.isMobile,
                        isBad: bad,
                        onPressed: remove,
                      ),
                  ],
                ),
              ),
            ),
            if (file.status == AntUploadStatus.uploading && done != null)
              PositionedDirectional(
                start: part.type.base.fontSize! + part.metrics.xs,
                end: 0,
                bottom: -5,
                child: AntProgress(
                  value: done,
                  showInfo: false,
                  thickness: 2,
                  semanticLabel: file.name,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Remove extends StatelessWidget {
  const _Remove({
    required this.name,
    required this.shown,
    required this.isBad,
    required this.onPressed,
  });

  final String name;
  final bool shown, isBad;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel:
        '${RawWidgetsLocalizations.of(context).deleteButtonTooltip}, $name',
    mouseCursor: SystemMouseCursors.click,
    builder: (context, states, _) {
      final part = AntPart(context, const [], states);
      final c = part.colors;
      return AntPressable(
        child: AnimatedOpacity(
          opacity: shown || part.isFocused ? 1 : 0,
          duration: rawReduceMotionOf(context) ? Duration.zero : antFast,
          child: part.surface(
            AntFace(
              fill: part.pick(
                c.fillTertiary.withValues(alpha: 0),
                c.fillTertiary,
                c.fill,
              ),
              radius: part.corners.sm,
            ),
            child: SizedBox.square(
              dimension: 20,
              child: Center(
                child: AntIcon(
                  AntIcons.deleteOutlined,
                  size: 14,
                  color: isBad
                      ? c.error.base
                      : part.isHovered
                      ? c.text
                      : c.textTertiary,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// The pictures an app has taken, in small squares, and a square with a plus
/// for more.
///
/// ```dart
/// AntUploadPictures(
///   files: [AntUploadFile(name: 'Harbour', picture: small, onRemove: remove)],
///   onAdd: choose,
///   addLabel: 'Add a picture',
/// )
/// ```
///
/// {@category Inputs}
class AntUploadPictures extends StatelessWidget {
  /// The squares of [files].
  const AntUploadPictures({
    super.key,
    required this.files,
    this.onAdd,
    this.addLabel,
    this.maxCount,
    this.style,
  }) : assert(onAdd == null || addLabel != null, 'the plus needs an addLabel');

  /// The pictures.
  final List<AntUploadFile> files;

  /// Opens the files for one more; there is no plus when null.
  final VoidCallback? onAdd;

  /// What the plus says: under it on a computer, to a screen reader on a phone.
  final String? addLabel;

  /// How many there can be: the plus goes with the last.
  final int? maxCount;

  /// Its look over [AntThemeData.uploadStyle]: the corner and the least size of
  /// a square, and the ground of the plus.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final phone = AntTheme.of(context).isMobile;
    final gap = phone ? 12.0 : AntTheme.of(context).metrics.xs;
    final add = onAdd;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final file in files) _Square(file: file, style: style),
        if (add != null && (maxCount == null || files.length < maxCount!))
          RawButton(
            onPressed: add,
            semanticLabel: addLabel,
            excludeSemantics: true,
            mouseCursor: SystemMouseCursors.click,
            builder: (context, states, _) {
              final part = _partOf(context, style, states);
              final c = part.colors;
              return AntPressable(
                child: part.surface(
                  AntFace(
                    fill: phone ? c.fillTertiary : c.fillQuaternary,
                    line: phone
                        ? null
                        : part.isHovered || part.isPressed
                        ? c.primary.base
                        : c.border,
                    dashed: true,
                    radius: phone ? part.corner(4) : part.corners.lg,
                    veil: phone && part.isPressed ? antVeil : null,
                  ),
                  child: SizedBox.square(
                    dimension: _sideOf(part),
                    child: phone
                        ? Center(
                            child: AntIcon(
                              AntMarks.add,
                              size: 32,
                              color: c.textTertiary,
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: part.metrics.xs,
                            children: [
                              AntIcon(
                                AntIcons.plusOutlined,
                                size: 14,
                                color: c.text,
                              ),
                              Flexible(
                                child: Text(
                                  addLabel!,
                                  textAlign: TextAlign.center,
                                  style: part.type.base.copyWith(color: c.text),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('files', files.length))
      ..add(IntProperty('maxCount', maxCount, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

AntPart _partOf(
  BuildContext context,
  AntStyle? style,
  Set<WidgetState> states,
) => AntPart(context, [style, AntTheme.of(context).uploadStyle], states);

double _sideOf(AntPart part) =>
    part.look.minimumSize?.width ??
    (part.isMobile ? 80 : part.metrics.controlHeightLarge * 2.55);

class _Square extends StatefulWidget {
  const _Square({required this.file, required this.style});

  final AntUploadFile file;
  final AntStyle? style;

  @override
  State<_Square> createState() => _SquareState();
}

class _SquareState extends State<_Square> {
  static const Color _white = Color(0xFFFFFFFF);

  bool _over = false;

  @override
  Widget build(BuildContext context) {
    final file = widget.file;
    final part = _partOf(context, widget.style, {
      if (file.status == AntUploadStatus.error) WidgetState.error,
    });
    final c = part.colors;
    final phone = part.isMobile;
    final bad = part.isError, busy = file.status == AntUploadStatus.uploading;
    final done = file.progress;
    final remove = file.onRemove, open = file.onPressed;
    final radius = phone ? part.corner(4) : part.corners.lg;
    final words = RawWidgetsLocalizations.of(context);
    final picture = file.picture;
    Widget tool(AntIconData icon, String label, VoidCallback press) =>
        RawButton(
          onPressed: press,
          semanticLabel: '$label, ${file.name}',
          mouseCursor: SystemMouseCursors.click,
          builder: (context, states, _) {
            final own = AntPart(context, const [], states);
            return AntPressable(
              child: own.surface(
                AntFace(
                  fill: _white.withValues(alpha: 0),
                  radius: own.corners.sm,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: AntIcon(
                    icon,
                    size: 16,
                    color: _white.withValues(alpha: own.isHovered ? 1 : 0.65),
                  ),
                ),
              ),
            );
          },
        );
    return MouseRegion(
      onEnter: (_) => setState(() => _over = true),
      onExit: (_) => setState(() => _over = false),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: file.name,
        child: SizedBox.square(
          dimension: _sideOf(part),
          child: Stack(
            fit: StackFit.expand,
            children: [
              part.surface(
                AntFace(
                  fill: c.container.withValues(alpha: 0),
                  line: bad
                      ? c.error.base
                      : phone
                      ? null
                      : c.border,
                  dashed: busy,
                  radius: radius,
                ),
                child: Padding(
                  padding: phone
                      ? EdgeInsets.zero
                      : EdgeInsets.all(part.metrics.xs + 1),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      phone ? part.corner(4) : 0,
                    ),
                    child: GestureDetector(
                      onTap: open,
                      excludeFromSemantics: true,
                      child: busy && !phone
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              spacing: 4,
                              children: [
                                Flexible(
                                  child: Text(
                                    file.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: part.type.base.copyWith(
                                      color: c.textTertiary,
                                    ),
                                  ),
                                ),
                                AntProgress(
                                  value: done,
                                  showInfo: false,
                                  thickness: 2,
                                  semanticLabel: file.name,
                                ),
                              ],
                            )
                          : picture ??
                                (busy
                                    // The veil over it would hide the words.
                                    ? const SizedBox.expand()
                                    : Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        spacing: phone ? 4 : 15,
                                        children: [
                                          AntIcon(
                                            AntIcons.pictureOutlined,
                                            size: phone
                                                ? 24
                                                : part.type.heading2.fontSize,
                                            color: bad
                                                ? c.error.base
                                                : c.textQuaternary,
                                          ),
                                          Flexible(
                                            child: Text(
                                              file.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: part.type.base.copyWith(
                                                color: bad
                                                    ? c.error.base
                                                    : c.textTertiary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )),
                    ),
                  ),
                ),
              ),
              if (phone && busy)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xE0323233),
                    borderRadius: BorderRadius.circular(part.corner(4)),
                  ),
                  child: const Center(
                    child: AntSpin(
                      style: AntStyle(
                        iconColor: WidgetStatePropertyAll(_white),
                      ),
                    ),
                  ),
                ),
              if (!phone && !busy && (open != null || remove != null))
                Padding(
                  padding: EdgeInsets.all(part.metrics.xs + 1),
                  child: _Focused(
                    builder: (context, focused) => AnimatedOpacity(
                      opacity: _over || focused ? 1 : 0,
                      duration: rawReduceMotionOf(context)
                          ? Duration.zero
                          : antSlow,
                      child: ColoredBox(
                        color: c.mask,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (open != null)
                              tool(AntIcons.eyeOutlined, file.name, open),
                            if (remove != null)
                              tool(
                                AntIcons.deleteOutlined,
                                words.deleteButtonTooltip,
                                remove,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (phone && remove != null)
                PositionedDirectional(
                  top: 0,
                  end: 0,
                  child: RawButton(
                    onPressed: remove,
                    semanticLabel: '${words.deleteButtonTooltip}, ${file.name}',
                    builder: (context, states, _) => SizedBox.square(
                      dimension: 32,
                      child: Align(
                        alignment: AlignmentDirectional.topEnd,
                        child: AntPart(context, const [], states).surface(
                          AntFace(radius: part.corner(4)),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xB3000000),
                              borderRadius: BorderRadiusDirectional.only(
                                topEnd: Radius.circular(part.corner(4)),
                                bottomStart: Radius.circular(part.corner(12)),
                              ),
                            ),
                            child: const Padding(
                              padding: EdgeInsetsDirectional.fromSTEB(
                                4,
                                3,
                                2,
                                3,
                              ),
                              child: AntIcon(
                                AntIcons.closeOutlined,
                                size: 8,
                                color: _white,
                                applyTextScaling: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Says whether the keyboard is on something in it.
class _Focused extends StatefulWidget {
  const _Focused({required this.builder});

  final Widget Function(BuildContext context, bool focused) builder;

  @override
  State<_Focused> createState() => _FocusedState();
}

class _FocusedState extends State<_Focused> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: (focused) => setState(() => _focused = focused),
    child: widget.builder(context, _focused),
  );
}
