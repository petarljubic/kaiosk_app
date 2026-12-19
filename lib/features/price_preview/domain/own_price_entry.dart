import 'package:kaiosk/features/price_preview/domain/money.dart';

final _entry = RegExp(r'^(\d{1,5})(?:[.,](\d{1,2}))?$');

Money? parseOwnPrice(String entry) {
  final match = _entry.firstMatch(entry);
  final euros = int.tryParse(match?.group(1) ?? '');
  final cents = int.tryParse((match?.group(2) ?? '0').padRight(2, '0'));
  if (euros == null || cents == null) return null;
  final price = Money.cents(euros * 100 + cents);
  return price.isZero ? null : price;
}
