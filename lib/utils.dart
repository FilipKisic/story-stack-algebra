import 'package:intl/intl.dart';

extension DateTimeFormatter on int {
  String toDateTimeFormat() {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(this * 1000);
    return DateFormat('dd MMM yyyy').format(dateTime);
  }

  String toTimePassed() {
    final currentTime = DateTime.now().millisecondsSinceEpoch;
    final commentDateTime = DateTime.fromMillisecondsSinceEpoch(this * 1000);
    final passedTime = currentTime - (this * 1000); // this -> comment.time
    final passedDateTime = DateTime.fromMillisecondsSinceEpoch(passedTime);
    print("passedTime: $passedTime");
    print("passedDateTime: ${passedDateTime.toIso8601String()}");

    if (passedDateTime.hour < 24) {
      return "${commentDateTime.hour.toString()}h";
    }
    if (passedDateTime.day < 7) {
      return "${commentDateTime.day.toString()}d";
    }
    if (passedDateTime.month < 30) {
      return "${commentDateTime.day.toString()}d";
    }
    return "";
    // if (time passed < 30d) show months
    // if (time passed < 365d) show years
  }
}
