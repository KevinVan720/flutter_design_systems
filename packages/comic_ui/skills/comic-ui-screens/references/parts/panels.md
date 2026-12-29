# Panels

## `ComicPanel`

A panel in ink, with a caption in its corner.

`ComicPanel(…)`

- `Widget? child`: Content placed inside this widget.
- `Widget? caption`: The optional narration caption.
- `Widget? captionIcon`: An optional glyph beside the narration caption.
- `ComicSpeaker captionTone = ComicSpeaker.narrator`: The caption's semantic surface treatment.
- `ComicPanelFill fill = ComicPanelFill.plain`: The background treatment behind this content.
- `bool bleed = false`: Allows content to reach the frame's inside edges.
- `EdgeInsetsGeometry? padding`: Space between the content and its boundary.
- `bool compact = false`: Uses the compact form of the composition.
- `bool shrinkWrap = false`: Hugs the content of a captionless panel, for compact control surfaces.
- `VoidCallback? onPressed`
- `String? semanticLabel`: What a screen reader says of a pressable panel.
- `bool? selected`: The selection state of a selectable panel; null omits that state.
- `FocusNode? focusNode`
- `bool autofocus = false`

## `ComicSplash`

A page's opening panel: picture, title, burst and facts.

`ComicSplash(…)`

- `required String title`: The primary heading.
- `Widget? art`: A caller-supplied illustration or image widget.
- `String? caption`: The optional narration caption.
- `Widget? captionIcon`: An optional glyph beside the narration caption.
- `String? note`: Secondary explanatory text.
- `ComicCoverBurst? burst`: The optional burst displayed beside the main content.
- `List<(String, String)> facts = const []`: Supporting facts displayed beside the main content.
- `bool factsCentred = false`: Centers the supporting facts in their available width.
- `ComicSplashLayout layout = ComicSplashLayout.titleLow`: The arrangement used by the composition.
- `Widget? figure`: The primary printed figure.
- `String? sfx`: The optional printed sound effect.
- `Widget? balloon`: Draws the text inside a speech balloon.
- `bool compact = false`: Its short form, for a page where the job comes first: a band on a phone, a lower panel on a desktop.
- `double? heroSize`: A title's size on a desktop, if the text wants less than the hero's.

## `ComicTier`

Panels side by side that become one column on a phone.

`ComicTier(…)`

- `required List<Widget> children`: Child widgets in their display order.
- `List<int>? spans`: The panels' shares from 600 up, in parts of their sum.
- `ComicTierLayout phone = ComicTierLayout.pairs`: How a tier reflows on a compact screen.
- `bool slanted = false`: Leans adjacent panels along a shared gutter.

## `ComicArtBand`

A drawn ground for a splash.

`ComicArtBand(…)`

- `int background = 1`: The background treatment behind this content.
- `Widget? leading`: An optional caller-supplied graphic.
- `double markSize = 104`: The height allocated to the mark in logical pixels.
- `String? sfx`: The optional printed sound effect.
- `double sfxSize = 22`: The sound-effect text size in logical pixels.
- `String? caption`: The optional narration caption.
- `Widget? child`: Content placed inside this widget.
- `EdgeInsetsGeometry markInset = EdgeInsets.zero`: Space around the supplied mark.

## Its pieces

`ComicCoverBurst(number, …)`

- `String number`: The number printed in the figure.
- `String? over`: The text above the main figure.
- `String? under`: The text below the main figure.

`ComicPanelFill`: `plain`, `inset`, `dots`, `currentUserDots`, `lamp`

`ComicSpeaker`: `narrator`, `fact`, `currentUser`, `group`, `plain`

`ComicSplashLayout`: `titleLow`, `titleHigh`

`ComicTierLayout`: `pairs`, `strip`, `stack`
