final class TransactionDateRange {
  TransactionDateRange({required DateTime start, required DateTime end})
    : start = DateTime(start.year, start.month, start.day),
      end = DateTime(end.year, end.month, end.day) {
    if (this.start.isAfter(this.end)) {
      throw ArgumentError.value(
        end,
        'end',
        'Must be on or after the start date',
      );
    }
  }

  final DateTime start;
  final DateTime end;
}
