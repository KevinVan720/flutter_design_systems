/// The icons that Frosted's components use, from Lucide. Your app can use any
/// other icons. Those with a direction, such as an arrow back, are mirrored in
/// a right-to-left language.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'theme.dart';

/// An icon that the theme has for a [role], such as an arrow or a check mark
/// ([FrostedThemeData.glyphs]). Use it so that your widget follows an app's own
/// icons. Without one in the theme it is Frosted's.
///
/// ```dart
/// FrostedGlyph(RawGlyph.close, size: 18)
/// ```
class FrostedGlyph extends StatelessWidget {
  /// The icon for a [role].
  const FrostedGlyph(this.role, {super.key, this.size, this.color});

  /// What the icon is for.
  final RawGlyph role;

  /// The size; null uses that of the [IconTheme].
  final double? size;

  /// The colour; null uses that of the [IconTheme].
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theirs = FrostedTheme.maybeOf(context)?.glyphs;
    final glyphs = theirs != null && theirs.has(role)
        ? theirs
        : FrostedGlyphs.roles;
    final drawn = Builder(builder: (context) => glyphs.build(context, role));
    // Over a backdrop whose page takes another ink (FrostedPageForeground), a glyph
    // takes the ink of where it stands.
    var ink = color;
    if (FrostedPageForegroundScope.maybeOf(context) != null) {
      final given = color ?? IconTheme.of(context).color;
      if (given != null) {
        final here = FrostedPageForegroundScope.reinkColor(context, given);
        if (here != given) ink = here;
      }
    }
    if (size == null && ink == null) return drawn;
    return IconTheme.merge(
      data: IconThemeData(size: size, color: ink),
      child: drawn,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawGlyph>('role', role))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

const String _family = 'Lucide';
const String _package = 'lucide_icons_flutter';

/// The icons that Frosted uses, by their names.
///
/// ```dart
/// FrostedIconButton(Icon(FrostedGlyphs.back), semanticLabel: 'Back', onPressed: pop)
/// ```
abstract final class FrostedGlyphs {
  /// The icon for each [RawGlyph], the default of `FrostedThemeData.glyphs`.
  /// Replace single ones with `FrostedGlyphs.roles.merge(...)`.
  static const RawGlyphs roles = RawGlyphs.icons({
    RawGlyph.back: chevronLeft,
    RawGlyph.forward: LucideIcons.arrowRight,
    RawGlyph.close: close,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: more,
    RawGlyph.expand: chevronDown,
    RawGlyph.collapse: chevronUp,
    RawGlyph.dropdown: chevronDown,
    RawGlyph.chevronStart: chevronLeft,
    RawGlyph.chevronEnd: forward,
    RawGlyph.check: check,
    RawGlyph.indeterminate: remove,
    RawGlyph.search: search,
    RawGlyph.clear: clear,
    RawGlyph.calendar: calendar,
    RawGlyph.clock: clock,
    RawGlyph.reveal: show,
    RawGlyph.conceal: hide,
    RawGlyph.sortAscending: chevronUp,
    RawGlyph.sortDescending: chevronDown,
    RawGlyph.sortable: sort,
    RawGlyph.dragHandle: grip,
    RawGlyph.add: add,
    RawGlyph.remove: remove,
    RawGlyph.upload: upload,
    RawGlyph.busy: LucideIcons.loaderCircle,
    RawGlyph.info: info,
    RawGlyph.success: check,
    RawGlyph.warning: warning,
    RawGlyph.error: danger,
  });

  /// For going back a page. Mirrored in a right-to-left language.
  static const IconData back = IconData(
    0xE048,
    fontFamily: _family,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// For closing a sheet or a dialog.
  static const IconData close = LucideIcons.x;

  /// For the end of a row that opens a page. Mirrored in a right-to-left
  /// language.
  static const IconData forward = IconData(
    0xE06F,
    fontFamily: _family,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// For more actions.
  static const IconData more = LucideIcons.ellipsis;

  /// For a link that leaves the app.
  static const IconData external = LucideIcons.externalLink;

  /// For showing a password.
  static const IconData show = LucideIcons.eye;

  /// For hiding a password.
  static const IconData hide = LucideIcons.eyeOff;

  /// For searching.
  static const IconData search = LucideIcons.search;

  /// For clearing a field.
  static const IconData clear = LucideIcons.circleX;

  /// For information.
  static const IconData info = LucideIcons.info;

  /// For success.
  static const IconData success = LucideIcons.circleCheck;

  /// For a warning.
  static const IconData warning = LucideIcons.triangleAlert;

  /// For an error.
  static const IconData danger = LucideIcons.circleAlert;

  /// A check mark, for what is selected or done.
  static const IconData check = LucideIcons.check;

  /// For something that is waiting.
  static const IconData pending = LucideIcons.hourglass;

  /// For adding.
  static const IconData add = LucideIcons.plus;

  /// For taking one away.
  static const IconData remove = LucideIcons.minus;

  /// For deleting.
  static const IconData delete = LucideIcons.trash2;

  /// For uploading.
  static const IconData upload = LucideIcons.upload;

  /// For sharing.
  static const IconData share = LucideIcons.share;

  /// For trying or loading again.
  static const IconData refresh = LucideIcons.rotateCcw;

  /// For signing out. Mirrored in a right-to-left language.
  static const IconData signOut = IconData(
    0xE10E,
    fontFamily: _family,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// Email.
  static const IconData email = LucideIcons.mail;

  /// A phone.
  static const IconData phone = LucideIcons.phone;

  /// A lock.
  static const IconData lock = LucideIcons.lock;

  /// A key, for a passcode.
  static const IconData key = LucideIcons.keyRound;

  /// A person, for an account.
  static const IconData person = LucideIcons.user;

  /// A computer and a phone.
  static const IconData devices = LucideIcons.monitorSmartphone;

  /// For something that is verified.
  static const IconData verified = LucideIcons.badgeCheck;

  /// A pin, for a place.
  static const IconData location = LucideIcons.mapPin;

  /// A bell, for notifications.
  static const IconData notifications = LucideIcons.bell;

  /// A clock.
  static const IconData time = LucideIcons.clock;

  /// A camera.
  static const IconData camera = LucideIcons.camera;

  /// A microphone.
  static const IconData microphone = LucideIcons.mic;

  /// A contact.
  static const IconData contacts = LucideIcons.contact;

  /// A calendar.
  static const IconData calendar = LucideIcons.calendar;

  /// Pictures.
  static const IconData photos = LucideIcons.images;

  /// An arrow down.
  static const IconData arrowDown = LucideIcons.arrowDown;

  /// Two arrows, for swapping.
  static const IconData arrowLeftRight = LucideIcons.arrowLeftRight;

  /// An arrow forward. Mirrored in a right-to-left language.
  static const IconData arrowRight = IconData(
    0xE049,
    fontFamily: _family,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// A paper plane, for sending. Mirrored in a right-to-left language.
  static const IconData send = IconData(
    0xE152,
    fontFamily: _family,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// For undoing. Mirrored in a right-to-left language.
  static const IconData undo = IconData(
    0xE2A1,
    fontFamily: _family,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// For redoing. Mirrored in a right-to-left language.
  static const IconData redo = IconData(
    0xE2A0,
    fontFamily: _family,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// Two arrows, for money moved between accounts.
  static const IconData arrowRightLeft = LucideIcons.arrowRightLeft;

  /// An arrow up.
  static const IconData arrowUp = LucideIcons.arrowUp;

  /// An arrow up and to the right.
  static const IconData arrowUpRight = LucideIcons.arrowUpRight;

  /// A bell.
  static const IconData bell = LucideIcons.bell;

  /// A bicycle.
  static const IconData bike = LucideIcons.bike;

  /// A pie chart.
  static const IconData chartPie = LucideIcons.chartPie;

  /// For opening a list below.
  static const IconData chevronDown = LucideIcons.chevronDown;

  /// For closing a list, and for a column sorted in ascending order.
  static const IconData chevronUp = LucideIcons.chevronUp;

  /// For a column that can be sorted.
  static const IconData sort = LucideIcons.chevronsUpDown;

  /// The handle by which a row is dragged.
  static const IconData grip = LucideIcons.gripVertical;

  /// The handle by which a horizontal divider is dragged.
  static const IconData gripHorizontal = LucideIcons.gripHorizontal;

  /// For playing.
  static const IconData play = LucideIcons.play;

  /// For pausing.
  static const IconData pause = LucideIcons.pause;

  /// For Command in a shortcut (⌘).
  static const IconData command = LucideIcons.command;

  /// For Shift in a shortcut (⇧).
  static const IconData shift = LucideIcons.arrowBigUp;

  /// For Option in a shortcut (⌥).
  static const IconData option = LucideIcons.option;

  /// For Control in a shortcut (⌃).
  static const IconData control = LucideIcons.chevronUp;

  /// An arrow back. Mirrored in a right-to-left language.
  static const IconData chevronLeft = IconData(
    0xE06E,
    fontFamily: _family,
    fontPackage: _package,
    matchTextDirection: true,
  );

  /// A clock.
  static const IconData clock = LucideIcons.clock;

  /// A bank card.
  static const IconData creditCard = LucideIcons.creditCard;

  /// A house, for the start page.
  static const IconData house = LucideIcons.house;

  /// A bank.
  static const IconData landmark = LucideIcons.landmark;

  /// A piggy bank, for savings.
  static const IconData piggyBank = LucideIcons.piggyBank;

  /// A plane.
  static const IconData plane = LucideIcons.plane;

  /// A receipt.
  static const IconData receipt = LucideIcons.receipt;

  /// A file.
  static const IconData file = LucideIcons.file;

  /// For repeating.
  static const IconData rotateCw = LucideIcons.rotateCw;

  /// A snowflake, for a frozen card.
  static const IconData snowflake = LucideIcons.snowflake;

  /// For something new or a suggestion.
  static const IconData sparkles = LucideIcons.sparkles;

  /// For splitting.
  static const IconData split = LucideIcons.split;

  /// A square.
  static const IconData square = LucideIcons.square;

  /// A rising line.
  static const IconData trendingUp = LucideIcons.trendingUp;

  /// A triangle.
  static const IconData triangle = LucideIcons.triangle;

  /// Cutlery.
  static const IconData utensils = LucideIcons.utensils;

  /// A wallet.
  static const IconData wallet = LucideIcons.wallet;

  /// A flash.
  static const IconData zap = LucideIcons.zap;

  /// A book.
  static const IconData book = LucideIcons.bookOpen;

  /// Settings.
  static const IconData settings = LucideIcons.settings;

  /// A heart.
  static const IconData heart = LucideIcons.heart;

  /// A star.
  static const IconData star = LucideIcons.star;

  /// A pencil, for editing.
  static const IconData edit = LucideIcons.pencil;

  /// For showing a picture larger.
  static const IconData zoomIn = LucideIcons.zoomIn;

  /// For showing a picture smaller.
  static const IconData zoomOut = LucideIcons.zoomOut;
}
