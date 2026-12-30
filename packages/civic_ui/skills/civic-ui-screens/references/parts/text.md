# Text

## `CivicPageHeading`

A page's name, with a caption over it.

`CivicPageHeading(title, …)`

- `Widget title`: The text, which says what the page is for.
- `Widget? caption`: A smaller text above it, such as the section or the step; null for none.

## `CivicWarning`

What must not be missed.

`CivicWarning(…)`

- `required Widget child`: The text.
- `required String assistiveLabel`: What a screen reader says before the text, such as "Warning".

## `CivicInset`

A line set apart from the text.

`CivicInset(…)`

- `required Widget child`: The text.

## `CivicNotificationBanner`

News over a page.

`CivicNotificationBanner(…)`

- `required Widget title`: The title, such as "Important" or "Success".
- `required Widget child`: The message.
- `CivicTone tone = CivicTone.info`: The kind of message, which sets the colour.
- `bool? announce`: Whether a screen reader says it when it appears; when null, only for a success or an error.

## Its pieces

`CivicTone`: `neutral`, `info`, `success`, `warning`, `error`
