import 'package:material_ui/material_ui.dart';

import 'package:kaiosk/core/l10n/generated/app_localizations.dart';
import 'package:kaiosk/core/l10n/guest_locales.dart';
import 'package:kaiosk/core/theme/app_theme.dart';
import 'package:kaiosk/features/price_preview/domain/tariff.dart';

class CountStepper extends StatelessWidget {
  const CountStepper({
    super.key,
    required this.counter,
    required this.range,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final Counter counter;
  final CountRange range;
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: Text(label, style: context.textTheme.titleMedium)),
          IconButton.outlined(
            key: ValueKey('${counter.name}.fewer'),
            onPressed: value > range.min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: context.spacing.valueWidth,
            child: Text(
              '$value',
              key: ValueKey('${counter.name}.value'),
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge,
            ),
          ),
          IconButton.outlined(
            key: ValueKey('${counter.name}.more'),
            onPressed: value < range.max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      );
}

class Choices<T> extends StatelessWidget {
  const Choices({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.keyOf,
    required this.onSelected,
  });

  final List<T> options;
  final T? selected;
  final String Function(T option) labelOf;
  final String Function(T option) keyOf;
  final ValueChanged<T>? onSelected;

  @override
  Widget build(BuildContext context) {
    final select = onSelected;
    return Wrap(
      spacing: context.spacing.small,
      runSpacing: context.spacing.small,
      children: options
          .map((option) => ChoiceChip(
                key: ValueKey(keyOf(option)),
                label: Text(labelOf(option)),
                selected: option == selected,
                onSelected: select == null ? null : (_) => select(option),
              ))
          .toList(),
    );
  }
}

extension CounterLabel on AppLocalizations {
  String counterLabel(Counter counter) => switch (counter) {
        Counter.adults => counterAdults,
        Counter.children => counterChildren,
        Counter.smallChildren => counterSmallChildren,
        Counter.nights => counterNights,
        Counter.washes => counterWashes,
      };
}

class LanguageChoices extends StatelessWidget {
  const LanguageChoices({super.key, required this.selected, required this.onSelected});

  final Locale selected;
  final ValueChanged<Locale> onSelected;

  @override
  Widget build(BuildContext context) => Choices<Locale>(
        options: guestLocales,
        selected: selected,
        labelOf: (language) => lookupAppLocalizations(language).languageName,
        keyOf: (language) => 'language.${language.languageCode}',
        onSelected: onSelected,
      );
}
