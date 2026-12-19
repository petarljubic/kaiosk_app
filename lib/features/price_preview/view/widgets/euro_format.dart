import 'package:intl/intl.dart';

import 'package:kaiosk/features/price_preview/domain/money.dart';

final _euro = NumberFormat.currency(locale: 'de', symbol: '€', customPattern: '#,##0.00 ¤');

extension EuroFormat on Money {
  String get euro {
    final shown = _euro.format(absolute.cents / 100);
    return isNegative ? '−$shown' : shown;
  }

  String get takenOff => isZero ? euro : '−$euro';
}
