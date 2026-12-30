/// Dates without a time.
library;

/// [d] at midnight, local time.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
