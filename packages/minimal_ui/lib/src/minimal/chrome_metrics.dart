/// Minimal's fixed sizes and durations: bars, rows, controls, sheets and page
/// transitions. Colours, typefaces and corners belong to the theme.
abstract final class MinimalChromeMetrics {
  // ── Page ──

  /// The page margin at each side, for text and bars.
  static const double gutter = 18;

  /// The largest text scale that [MinimalHost] allows.
  static const double maxTextScale = 2.0;

  /// The width of Minimal's own focus ring; [MinimalThemeData.focusWidth] is
  /// the one that is drawn.
  static const double focusRing = 2;

  // ── Top bar ──

  /// The top bar's height, with the line under it.
  static const double barHeight = 52;

  /// The top bar's padding at the start: the page margin.
  static const double barInsetStart = gutter;

  /// The top bar's padding at the end: the page margin.
  static const double barInsetEnd = gutter;

  /// The size of an icon button in the top bar.
  static const double barControl = 32;

  /// The gap between two actions in the top bar.
  static const double barActionGap = 6;

  /// The gap between the title and the text beside it.
  static const double barTitleGap = 8;

  /// The gap between the back button and the breadcrumb of a pushed page.
  static const double barCrumbGap = 8;

  /// The font size of a first page's title.
  static const double barTitle = 17;

  /// The side padding of the small label in a sheet's header.
  static const double sheetPillPad = 7;

  /// The corner radius of the small label in a sheet's header.
  static const double pillRadius = 6;

  // ── Tab bar ──

  /// The bottom bar's height above the safe area, with the line over it.
  static const double tabHeight = 56;

  /// The size of a tab's icon.
  static const double tabIcon = 20;

  /// The font size of a tab's label.
  static const double tabLabel = 11;

  /// The gap between a tab's icon and its label.
  static const double tabLabelGap = 3;

  /// The line height of a tab's label, as a multiple of [tabLabel].
  static const double tabLabelLeading = 1.2;

  /// The size of the main action in the app shell's bottom bar.
  static const double tabAction = 36;

  /// The width kept for the main action in the app shell's bottom bar.
  static const double tabActionSlot = 64;

  /// The height of the strip above the app shell's bottom bar, with the line
  /// over it.
  static const double accessoryHeight = 44;

  // ── Rows and controls ──

  /// The height of a list row at [MinimalDensity.standard].
  static const double row = 44;

  /// The height of a dense list row at [MinimalDensity.standard].
  static const double rowCompact = 36;

  /// The height of a button or a field at [MinimalDensity.standard].
  static const double control = 32;

  /// The height of a small button or field at [MinimalDensity.standard].
  static const double controlSm = 28;

  /// The height of a large button or field at [MinimalDensity.standard].
  static const double controlLg = 40;

  /// The side padding of a small button.
  static const double buttonPadSm = 10;

  /// The gap between a control's icon and its label.
  static const double iconGap = 6;

  /// The gap between a row's icon, its text and what stands at its end.
  static const double rowIconGap = 10;

  /// The side padding of a field.
  static const double fieldInset = 10;

  // ── Pills ──

  /// The corner radius of a property or filter pill.
  static const double propertyPillRadius = 7;

  /// The side padding of a filter pill.
  static const double filterPad = 10;

  // ── Action bar ──

  /// The padding above and below the actions of a floating action bar.
  static const double actionBarPad = 10;

  /// The text scale from which an action bar puts its summary above the action.
  static const double actionBarStackScale = 1.2;

  /// The text scale from which a list row puts its end below the title.
  static const double rowStackScale = 1.6;

  // ── Sheet ──

  /// The gap between a floating sheet and the sides and bottom of the screen.
  static const double sheetInset = gutter;

  /// The padding inside a sheet.
  static const double sheetPad = 14;

  /// The least space left above a sheet.
  static const double sheetTopGap = 24;

  // ── Floating and transient chrome ──

  /// The height kept above the bottom safe area for a page's `floating:`
  /// widget.
  static const double floatingAllowance = 64;

  /// The gap below a floating control or a toast.
  static const double floatingGap = 12;

  /// The padding above and below a toast's message.
  static const double toastPad = 10;

  /// The padding above and below the label of a toast's action.
  static const double toastActionPad = 6;

  // ── Render states ──

  /// The widest the text of an empty, loading or failed page gets.
  static const double stateMeasure = 280;

  // ── Motion ──

  /// How long a page takes to open.
  static const Duration push = Duration(milliseconds: 160);

  /// How long a page takes to close.
  static const Duration pop = Duration(milliseconds: 120);

  /// How far a page moves as it fades in.
  static const double pushSlide = 8;

  /// How long a page that replaces another takes to fade in.
  static const Duration fadeIn = Duration(milliseconds: 120);

  /// How long the replaced page takes to fade out.
  static const Duration fadeOut = Duration(milliseconds: 100);

  /// How long a sheet takes to open.
  static const Duration sheetIn = Duration(milliseconds: 180);

  /// How long a sheet takes to close.
  static const Duration sheetOut = Duration(milliseconds: 120);

  /// The damping ratio of the spring that opens sheets and dialogs; 1 never
  /// goes past its end.
  static const double routeDamping = 1;

  /// The stiffness of a sheet's spring: it settles in about [sheetIn].
  static const double sheetStiffness = 1111;

  /// The stiffness of a dialog's spring: it settles in about [fadeIn].
  static const double dialogStiffness = 2500;

  /// How long the bottom bar takes to leave when a page is pushed.
  static const Duration barExit = Duration(milliseconds: 120);

  /// How long a stepper is held before it repeats.
  static const Duration holdDelay = Duration(milliseconds: 400);

  /// The time between two repeats of a held stepper.
  static const Duration holdRepeat = Duration(milliseconds: 90);

  /// How long a toast without an action stays.
  static const Duration toast = Duration(milliseconds: 4000);

  /// How long a toast with an action stays.
  static const Duration toastWithAction = Duration(milliseconds: 10000);
}
