---
name: flutter-conventions
description: The Flutter and Dart conventions the reviewers require in kAIosk - folder layout, state and rebuilds, theming, localisation, data that changes, null safety and test style. Use when writing or reviewing any file in lib/ or test/, and before finishing a change.
---

# Flutter conventions

These rules come from code review. Most are enforced by `flutter analyze` (the `kaiosk_lints` analyzer plugin in `packages/kaiosk_lints/`) and `flutter test test/architecture`. Run both before finishing. Do not weaken `test/architecture/layer_rules.dart` or a `kaiosk_lints` rule to land a change.

## Folder layout

- A feature lives in `lib/features/<feature>/{domain,data,view}`.
- `view/logic/` holds cubits and their states (`*_cubit.dart`, `*_state.dart`).
- `view/pages/` holds pages (`*_page.dart`). A page picks which screen to show.
- `view/widgets/` holds every other widget and view helper.
- Shared app setup lives in `lib/core/`: `di/` for get_it, `router/` for the go_router typed routes, `theme/` for the theme and its extensions, `l10n/` for the `.arb` files.
- Every screen is a `@TypedGoRoute` in `lib/core/router/app_router.dart`. Regenerate `app_router.g.dart` with `dart run build_runner build`.
- Import files of this package as `package:kaiosk/...`, never with a relative path. Enforced by the `always_use_package_imports` lint.
- Enforced by `layer_rules.dart`.

## Data that changes

- Do not hardcode values that change without a release: rates, prices, limits and lists the owner edits.
- Put an interface in `domain` (for example `TariffRepository`), the implementation in `data`, and register both in `lib/core/di/`. The cubit gets the data through get_it, never through a literal.
- Money is a `Money` value in integer cents, never a `double`. A `double` cannot hold 0,10 € exactly, and rounding errors then reach the amount to pay.
- Enforced: `Money.cents(<non-zero literal>)` is allowed only in `data/`.

## State and rebuilds

- Do not pass cubit state into a widget as a constructor parameter. Read it where it is shown with `BlocBuilder`, `BlocSelector` or `BlocConsumer`, so the widget rebuilds when the state changes.
- `context.read<Cubit>()` is only for callbacks such as `onPressed`. It does not rebuild.
- Keep the language, the "showing guests" flag and other screen state in the cubit state. Keep domain types free of Flutter types. Use `Locale` for a language in the view, not a home-made enum.

## Domain types

- Value types extend `Equatable`. Do not write `operator ==` and `hashCode` by hand.
- A copy method is named `copyWith`. A nullable field gets a `T? Function()?` parameter so it can be set to null.
- Do not split one concept into many tiny classes. A class must earn its name. Prefer one type with fields over a sealed family whose members only hold a number.
- Name a type after what it is for. If its name needs explaining, rename it.

## Null safety and parsing

- Do not use the `!` null assertion in `lib/`. Use a null-check pattern (`case final value?`), `??`, an early return or a non-nullable type.
- Use `int.tryParse` and the other `tryParse` methods and handle null. `parse` throws on bad input and crashes the app.
- Enforced by `kaiosk_lints`. Generated code in `generated/` folders and `*.g.dart` files is excluded.

## Theme

- Text styles come from the theme. Shared custom styles are a `ThemeExtension` in `lib/core/theme/` (for example `PriceStyles`). A widget does not call `copyWith` on a style and does not build a `TextStyle`.
- Spacing that repeats comes from the `Spacing` theme extension through `context.spacing`. Do not write numbers in `EdgeInsets`, `SizedBox` or `Wrap.spacing`.
- A screen with its own look (the guest view) gets its own `ThemeData` from `AppTheme`, not overrides inside its widgets.
- Enforced by `kaiosk_lints` for `view/pages` and `view/widgets`.

## Localisation and formatting

- User-facing text lives in `lib/core/l10n/app_<locale>.arb` and is read with `context.wording`. Plurals and choices use ICU `plural` and `select` messages, not hand-written plural rules.
- Show part of a screen in another language with `Localizations.override`.
- Format money with `intl` `NumberFormat`, not a hand-written formatter.
- Enforced: a literal string in `Text(...)` or in a `labelText`, `errorText` or similar field fails `kaiosk_lints`.

## Collections

- Build a list from another collection with `.map(...).toList()` or `.expand(...)`, not with a collection `for` (`[for (...) ...]`). A `for` statement is fine for side effects such as test loops.
- Enforced by `kaiosk_lints` in `lib/` and `test/`.

## Tests

- Every `expect` has a `reason:` that says what was expected, so a failure explains itself. Enforced by `kaiosk_lints`.
- One `expect` checks one fact. Do not compare a long list in one `expect`. Check each row on its own, for example with `expectInOrder` from `test/utils/pump_app.dart`.
- Helpers that several tests share live in a `utils/` folder: `test/utils/` for the whole app, `test/features/<feature>/utils/` for one feature. Do not copy a helper into a second test file. Enforced by `kaiosk_lints`.
- Widget tests pump through `pumpApp`, so they use the real theme and localisations.

## When a rule can become a check

If a reviewer asks for a rule that the code shape can show, first look for an existing Dart lint and enable it in `analysis_options.yaml`. Otherwise add a `KaioskRule` to `packages/kaiosk_lints/lib/rules.dart` with a rejecting and an allowing case in `packages/kaiosk_lints/test/rules_test.dart`, and list it here.
