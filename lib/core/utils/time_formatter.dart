class TimeFormatter {
  TimeFormatter._();

  /// Converts a raw DateTime object into a clean, scannable relative time-ago string segment
  static String formatTimeToAgo(DateTime timestamp) {
    final Duration delta = DateTime.now().difference(timestamp);

    if (delta.inSeconds < 60) {
      return "Just now";
    } else if (delta.inMinutes < 60) {
      return "${delta.inMinutes}m ago";
    } else if (delta.inHours < 24) {
      return "${delta.inHours}h ago";
    } else if (delta.inDays == 1) {
      return "Yesterday";
    } else if (delta.inDays < 7) {
      return "${delta.inDays} days ago";
    } else {
      // Standard absolute date format string template projection fallback block
      return "${timestamp.day}/${timestamp.month}/${timestamp.year}";
    }
  }
}
