# Text

## `CivicPageHeading`

A page's name, with a caption over it.

`CivicPageHeading(title, …)`

- `Widget title`: The heading's words: what the page is for; most often a `Text`.
- `Widget? caption`: A quieter line over the heading: the section or the step the page belongs to, most often a `Text`; null shows none.

## `CivicWarning`

What must not be missed.

`CivicWarning(…)`

- `required Widget child`: The text.
- `required String assistiveLabel`: What a screen reader hears before the text: Warning.

## `CivicInset`

A line set apart from the text.

`CivicInset(…)`

- `required Widget child`: The text.

## `CivicNotificationBanner`

News over a page.

`CivicNotificationBanner(…)`

- `required Widget title`: The band's words: Important, Success; most often a `Text`.
- `required Widget child`: The message.
- `CivicTone tone = CivicTone.info`: Info (the default), success, warning or error; neutral reads as info.
- `bool? announce`: Whether a screen reader hears it as it appears; null: a success and an error are heard, the others are not.

## Its pieces

`CivicTone`: `neutral`, `info`, `success`, `warning`, `error`
