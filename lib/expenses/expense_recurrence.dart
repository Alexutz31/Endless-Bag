enum ExpenseFrequency {
  weekly,
  monthly,
  yearly;

  DateTime occurrence(DateTime start, int index) {
    if (this == weekly) {
      return DateTime(start.year, start.month, start.day + 7 * index);
    }
    final monthOffset = this == monthly ? index : index * 12;
    final daysInMonth = DateTime(
      start.year,
      start.month + monthOffset + 1,
      0,
    ).day;
    return DateTime(
      start.year,
      start.month + monthOffset,
      start.day.clamp(1, daysInMonth),
    );
  }
}
