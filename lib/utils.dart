import 'package:intl/intl.dart';

extension DateTimeFormatter on int {
  String toDateTimeFormat() {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(this * 1000);
    return DateFormat('dd MMM yyyy').format(dateTime);
  }

  String toTimePassed() {
    final currentTime = DateTime.now();
    final commentDateTime = DateTime.fromMillisecondsSinceEpoch(this * 1000);

    final passedTime = currentTime.difference(commentDateTime);

    if (passedTime.inSeconds < 60) {
      return "now";
    }
    if (passedTime.inMinutes < 60) {
      return "${passedTime.inMinutes}m";
    }
    if (passedTime.inHours < 24) {
      return "${passedTime.inHours}h";
    }
    return "${passedTime.inDays}d";
  }
}