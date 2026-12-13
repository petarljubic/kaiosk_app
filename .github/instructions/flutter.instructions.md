---
applyTo: "lib/**,test/**"
---

Follow `.github/skills/flutter-conventions/SKILL.md`. Cubits go in `view/logic`, pages in `view/pages`, widgets in `view/widgets`. Read state with `BlocBuilder`, never as a constructor parameter. No `!` and no `parse` in `lib/`. Use `Equatable` and `copyWith`. Text, spacing and styles come from `.arb` files and theme extensions. Rates and limits come from a repository. Run `flutter test test/architecture` before finishing.
