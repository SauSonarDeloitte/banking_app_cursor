/// App-wide date/time formatting helpers.
class DateHelper {
  DateHelper._();

  static String formatDate(DateTime date) {
    return '${date.year}-${_pad(date.month)}-${_pad(date.day)}';
  }

  static String formatDateTime(DateTime dateTime) {
    return '${formatDate(dateTime)} ${_pad(dateTime.hour)}:${_pad(dateTime.minute)}';
  }

  static String _pad(int n) => n.toString().padLeft(2, '0');
}
