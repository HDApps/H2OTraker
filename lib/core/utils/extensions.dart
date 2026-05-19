import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension BuildContextExt on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  Size get screenSize => MediaQuery.of(this).size;
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  EdgeInsets get padding => MediaQuery.of(this).padding;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

extension IntExt on int {
  String get mlFormatted => '$this ml';

  String get mlFormattedShort {
    if (this >= 1000) {
      final liters = this / 1000;
      return '${liters.toStringAsFixed(liters.truncateToDouble() == liters ? 0 : 1)} L';
    }
    return '$this ml';
  }
}

extension DoubleExt on double {
  String get percentFormatted => '${(this * 100).toStringAsFixed(0)}%';
  double clamp01() => clamp(0.0, 1.0).toDouble();
}

extension DateTimeExt on DateTime {
  String get formattedDate => DateFormat('MMM d, yyyy').format(this);
  String get formattedTime => DateFormat('h:mm a').format(this);
  String get formattedDateTime => DateFormat('MMM d • h:mm a').format(this);
  String get dayOfWeek => DateFormat('EEE').format(this);
  String get monthName => DateFormat('MMMM').format(this);

  bool isSameDayAs(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  bool get isToday => isSameDayAs(DateTime.now());
  bool get isYesterday => isSameDayAs(DateTime.now().subtract(const Duration(days: 1)));

  String get relativeDay {
    if (isToday) return 'Today';
    if (isYesterday) return 'Yesterday';
    return formattedDate;
  }
}

extension StringExt on String {
  String get capitalize => isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
  String get titleCase => split(' ').map((w) => w.capitalize).join(' ');
}

extension ListExt<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
  T? get lastOrNull => isEmpty ? null : last;
}
