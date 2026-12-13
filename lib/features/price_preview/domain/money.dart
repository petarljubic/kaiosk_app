import 'package:equatable/equatable.dart';

final class Money extends Equatable implements Comparable<Money> {
  const Money.cents(this.cents);

  static const zero = Money.cents(0);

  final int cents;

  bool get isZero => cents == 0;

  bool get isNegative => cents < 0;

  Money get absolute => Money.cents(cents.abs());

  Money operator +(Money other) => Money.cents(cents + other.cents);

  Money operator -(Money other) => Money.cents(cents - other.cents);

  bool operator >(Money other) => cents > other.cents;

  Money times(int factor) => Money.cents(cents * factor);

  @override
  int compareTo(Money other) => cents.compareTo(other.cents);

  @override
  List<Object> get props => [cents];
}
