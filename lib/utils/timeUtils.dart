import 'package:intl/intl.dart';

String formatDateTime(String dateTimeStr) {
  DateTime now = DateTime.now();
  DateTime dateTime = DateTime.parse(dateTimeStr);

  Duration difference = now.difference(dateTime);

  if (difference.inDays == 0) {
    return "Today";
  } else if (difference.inDays == 1) {
    return "1 day ago";
  } else if (difference.inDays < 7) {
    return "${difference.inDays} days ago";
  } else if (difference.inDays < 30) {
    int weeks = (difference.inDays / 7).floor();
    return weeks == 1 ? "1 week ago" : "$weeks weeks ago";
  } else if (difference.inDays < 365) {
    int months = (difference.inDays / 30).floor();
    return months == 1 ? "1 month ago" : "$months months ago";
  } else {
    int years = (difference.inDays / 365).floor();
    return years == 1 ? "1 year ago" : "$years years ago";
  }
}

String timeAgo(String dateTimeStr) {
  DateTime now = DateTime.now();
  DateFormat dateFormat = DateFormat("yyyy-MM-dd hh:mm a");
  DateTime dateTime = dateFormat.parse(dateTimeStr);

  Duration difference = now.difference(dateTime);

  if (difference.inMinutes < 1) {
    return "Just now";
  } else if (difference.inMinutes == 1) {
    return "1 min ago";
  } else if (difference.inMinutes < 60) {
    return "${difference.inMinutes} mins ago";
  } else if (difference.inHours == 1) {
    return "1 hr ago";
  } else if (difference.inHours < 24) {
    return "${difference.inHours} hrs ago";
  } else if (difference.inDays == 1) {
    return "1 day ago";
  } else if (difference.inDays < 7) {
    return "${difference.inDays} days ago";
  } else if (difference.inDays < 30) {
    int weeks = (difference.inDays / 7).floor();
    return weeks == 1 ? "1 week ago" : "$weeks weeks ago";
  } else if (difference.inDays < 365) {
    int months = (difference.inDays / 30).floor();
    return months == 1 ? "1 month ago" : "$months months ago";
  } else {
    int years = (difference.inDays / 365).floor();
    return years == 1 ? "1 year ago" : "$years years ago";
  }
}
