import 'package:intl/intl.dart';

// Chuyển đổi thời gian UTC từ Server sang giờ địa phương của thiết bị (NFR-19)
class AppDateUtils {
  AppDateUtils._();

  static String formatTime(DateTime utcTime) {
    return DateFormat('HH:mm').format(utcTime.toLocal());
  }

  static String formatDate(DateTime utcTime) {
    return DateFormat('dd/MM/yyyy').format(utcTime.toLocal());
  }

  static String formatDateTime(DateTime utcTime) {
    return DateFormat('dd/MM/yyyy • HH:mm').format(utcTime.toLocal());
  }

  static String timeAgo(DateTime utcTime) {
    final diff = DateTime.now().difference(utcTime.toLocal());
    if (diff.inSeconds < 60) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays < 7) return '${diff.inDays} ngày trước';
    return formatDate(utcTime);
  }

  static String formatCountdown(int remainingSeconds) {
    if (remainingSeconds <= 0) return 'Đã kết thúc';
    final hours = remainingSeconds ~/ 3600;
    final minutes = (remainingSeconds % 3600) ~/ 60;
    if (hours > 0) return 'Còn ${hours}g ${minutes}p';
    return 'Còn $minutes phút';
  }
}