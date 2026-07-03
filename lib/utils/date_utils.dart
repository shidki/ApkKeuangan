/// Utilitas perhitungan rentang tanggal untuk laporan.
class DateRange {
  final DateTime start;
  final DateTime end; // eksklusif

  const DateRange(this.start, this.end);
}

class AppDateUtils {
  /// Tengah malam pada hari yang sama.
  static DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Minggu mulai Senin 00:00 sampai Senin berikutnya (eksklusif).
  static DateRange week(DateTime anchor) {
    final day = startOfDay(anchor);
    final monday = day.subtract(Duration(days: day.weekday - 1));
    return DateRange(monday, monday.add(const Duration(days: 7)));
  }

  /// Satu bulan penuh dari tanggal 1 sampai awal bulan berikutnya.
  static DateRange month(DateTime anchor) {
    final start = DateTime(anchor.year, anchor.month, 1);
    final end = DateTime(anchor.year, anchor.month + 1, 1);
    return DateRange(start, end);
  }

  /// Daftar 7 hari (Senin..Minggu) dalam minggu [anchor].
  static List<DateTime> daysInWeek(DateTime anchor) {
    final w = week(anchor);
    return List.generate(7, (i) => w.start.add(Duration(days: i)));
  }
}
