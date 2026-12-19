import 'package:material_ui/material_ui.dart';

import 'package:kaiosk/core/l10n/generated/app_localizations.dart';

const ownerLocale = Locale('en');

const guestLocales = [
  Locale('en'),
  Locale('de'),
  Locale('nl'),
  Locale('fr'),
  Locale('pl'),
  Locale('tr'),
  Locale('sr'),
];

extension Wording on BuildContext {
  AppLocalizations get wording => AppLocalizations.of(this);
}
