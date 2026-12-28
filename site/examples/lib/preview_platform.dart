import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

/// The platform an example is drawn for, from its address's [query]: "width"
/// is what the documentation page's Desktop and Phone buttons set, 390 for a
/// phone and 1440 for a computer. An address with a width of its own can say
/// "device", phone, tablet or desktop, instead, as Stint's does.
///
/// A reader who sits at the kind of device they ask for keeps their own.
/// Otherwise a phone or a tablet is Apple's, or an Android one where the look
/// comes from Android ([android]), and a computer is a Mac. An address that names neither
/// is the reader's own device.
TargetPlatform previewPlatform(
  Map<String, String> query, {
  bool android = false,
}) {
  final own = defaultTargetPlatform;
  final onPhone = _isPhone(own);
  return switch (query['device'] ?? query['width']) {
    'phone' || 'tablet' || '390' when !onPhone =>
      android ? TargetPlatform.android : TargetPlatform.iOS,
    'desktop' || '1440' when onPhone => TargetPlatform.macOS,
    _ => own,
  };
}

bool _isPhone(TargetPlatform platform) => switch (platform) {
  TargetPlatform.iOS ||
  TargetPlatform.android ||
  TargetPlatform.fuchsia => true,
  TargetPlatform.macOS ||
  TargetPlatform.windows ||
  TargetPlatform.linux => false,
};

/// The density of a look's theme on the platform in force. Such a theme takes
/// its density, [own], from the reader's device, [compact] on a computer and
/// [standard] on a phone, unless its style sets one. [fixed] says that the
/// style does where that can't be seen: it sets one of these two.
T previewDensity<T>(
  BuildContext context,
  T own, {
  required T compact,
  required T standard,
  bool fixed = false,
}) {
  T on(TargetPlatform platform) => _isPhone(platform) ? standard : compact;
  return fixed || own != on(defaultTargetPlatform)
      ? own
      : on(RawPlatformScope.of(context));
}

/// Puts [platform] in force for the app below, whatever device the reader
/// sits at: its theme, its pages and what opens over them. A change keeps the
/// app's state.
class PreviewPlatform extends StatelessWidget {
  const PreviewPlatform({
    required this.platform,
    required this.child,
    super.key,
  });

  final TargetPlatform platform;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RawPlatformScope(platform: platform, child: child);
}

/// The scrolling of the platform in force for the pages of a look's app:
/// stands in the app's `builder`. Most looks scroll by the reader's device
/// there; one that follows the platform itself keeps its own.
class PreviewScrolling extends StatelessWidget {
  const PreviewScrolling({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final platform = RawPlatformScope.of(context);
    final look = ScrollConfiguration.of(context);
    return ScrollConfiguration(
      behavior: look.getPlatform(context) == platform
          ? look
          : _PlatformScrollBehavior(look, platform),
      child: child,
    );
  }
}

/// [look]'s scrolling as it is on [platform], a Mac or an iPhone.
class _PlatformScrollBehavior extends ScrollBehavior {
  const _PlatformScrollBehavior(this.look, this.platform);

  final ScrollBehavior look;
  final TargetPlatform platform;

  @override
  TargetPlatform getPlatform(BuildContext context) => platform;

  @override
  Set<PointerDeviceKind> get dragDevices => look.dragDevices;

  @override
  Set<LogicalKeyboardKey> get pointerAxisModifiers => look.pointerAxisModifiers;

  /// The platform's, unless the look has its own on every device.
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    final own = look.getScrollPhysics(context);
    return own == const ScrollBehavior().getScrollPhysics(context)
        ? super.getScrollPhysics(context)
        : own;
  }

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) =>
      _isPhone(platform) ? child : look.buildScrollbar(context, child, details);

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  bool shouldNotify(_PlatformScrollBehavior oldDelegate) =>
      oldDelegate.platform != platform ||
      oldDelegate.look.runtimeType != look.runtimeType ||
      look.shouldNotify(oldDelegate.look);
}