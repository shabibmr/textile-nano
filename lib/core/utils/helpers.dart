import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// Generic helper class with commonly used utility functions
/// All methods are static and can be called from anywhere
class Helpers {
  // Private constructor to prevent instantiation
  Helpers._();

  // ============================================
  // Date & Time Helpers
  // ============================================

  /// Format date to readable string (e.g., "Dec 20, 2025")
  static String formatDate(DateTime date, {String? format}) {
    final dateFormat = format != null ? DateFormat(format) : DateFormat.yMMMd();
    return dateFormat.format(date);
  }

  /// Format date and time (e.g., "Dec 20, 2025 1:30 PM")
  static String formatDateTime(DateTime dateTime, {String? format}) {
    final dateFormat = format != null
        ? DateFormat(format)
        : DateFormat.yMMMd().add_jm();
    return dateFormat.format(dateTime);
  }

  /// Format time only (e.g., "1:30 PM")
  static String formatTime(DateTime time, {bool use24Hour = false}) {
    final timeFormat = use24Hour ? DateFormat.Hm() : DateFormat.jm();
    return timeFormat.format(time);
  }

  /// Get time difference from now (e.g., "2 hours ago", "in 3 days")
  static String getTimeDifference(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.isNegative) {
      final futureDiff = dateTime.difference(now);
      if (futureDiff.inDays > 0) {
        return 'in ${futureDiff.inDays} ${futureDiff.inDays == 1 ? 'day' : 'days'}';
      } else if (futureDiff.inHours > 0) {
        return 'in ${futureDiff.inHours} ${futureDiff.inHours == 1 ? 'hour' : 'hours'}';
      } else if (futureDiff.inMinutes > 0) {
        return 'in ${futureDiff.inMinutes} ${futureDiff.inMinutes == 1 ? 'minute' : 'minutes'}';
      } else {
        return 'in a moment';
      }
    }

    if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'just now';
    }
  }

  /// Parse date string to DateTime
  static DateTime? parseDate(String dateString, {String? format}) {
    try {
      if (format != null) {
        return DateFormat(format).parse(dateString);
      }
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }

  // ============================================
  // String Helpers
  // ============================================

  /// Capitalize first letter
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  /// Capitalize each word
  static String capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) => capitalize(word)).join(' ');
  }

  /// Truncate string with ellipsis
  static String truncate(
    String text,
    int maxLength, {
    String ellipsis = '...',
  }) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}$ellipsis';
  }

  /// Check if string is null or empty
  static bool isNullOrEmpty(String? text) {
    return text == null || text.trim().isEmpty;
  }

  /// Check if string is not null and not empty
  static bool isNotNullOrEmpty(String? text) {
    return !isNullOrEmpty(text);
  }

  /// Remove extra whitespace
  static String removeExtraSpaces(String text) {
    return text.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  /// Convert string to slug (URL-friendly)
  static String toSlug(String text) {
    return text
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(RegExp(r'[-\s]+'), '-');
  }

  // ============================================
  // Number & Currency Helpers
  // ============================================

  /// Format number as currency
  static String formatCurrency(
    double amount, {
    String symbol = 'AED ',
    int decimalDigits = 2,
    String locale = 'en_US',
  }) {
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimalDigits,
      locale: locale,
    );
    return formatter.format(amount);
  }

  /// Format number with commas
  static String formatNumber(num number, {int? decimalDigits}) {
    if (decimalDigits != null) {
      return NumberFormat('#,##0.${'0' * decimalDigits}').format(number);
    }
    return NumberFormat('#,##0').format(number);
  }

  /// Format as percentage
  static String formatPercentage(
    double value, {
    int decimalDigits = 1,
    bool includeSymbol = true,
  }) {
    final formatted = value.toStringAsFixed(decimalDigits);
    return includeSymbol ? '$formatted%' : formatted;
  }

  /// Parse string to double
  static double? parseDouble(String? value) {
    if (value == null || value.isEmpty) return null;
    return double.tryParse(value.replaceAll(',', ''));
  }

  /// Parse string to int
  static int? parseInt(String? value) {
    if (value == null || value.isEmpty) return null;
    return int.tryParse(value.replaceAll(',', ''));
  }

  // ============================================
  // Validation Helpers
  // ============================================

  /// Validate email format
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Validate phone number (basic)
  static bool isValidPhone(String phone) {
    final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]{10,}$');
    return phoneRegex.hasMatch(phone);
  }

  /// Validate URL
  static bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  /// Check if string contains only numbers
  static bool isNumeric(String text) {
    return RegExp(r'^\d+$').hasMatch(text);
  }

  /// Check if string contains only alphabets
  static bool isAlpha(String text) {
    return RegExp(r'^[a-zA-Z]+$').hasMatch(text);
  }

  /// Check if string is alphanumeric
  static bool isAlphaNumeric(String text) {
    return RegExp(r'^[a-zA-Z0-9]+$').hasMatch(text);
  }

  // ============================================
  // Collection Helpers
  // ============================================

  /// Check if list is null or empty
  static bool isListNullOrEmpty(List? list) {
    return list == null || list.isEmpty;
  }

  /// Check if list is not null and not empty
  static bool isListNotNullOrEmpty(List? list) {
    return !isListNullOrEmpty(list);
  }

  /// Get first element or null
  static T? firstOrNull<T>(List<T>? list) {
    return isListNullOrEmpty(list) ? null : list!.first;
  }

  /// Get last element or null
  static T? lastOrNull<T>(List<T>? list) {
    return isListNullOrEmpty(list) ? null : list!.last;
  }

  /// Chunk list into smaller lists
  static List<List<T>> chunkList<T>(List<T> list, int chunkSize) {
    final chunks = <List<T>>[];
    for (var i = 0; i < list.length; i += chunkSize) {
      chunks.add(
        list.sublist(
          i,
          i + chunkSize > list.length ? list.length : i + chunkSize,
        ),
      );
    }
    return chunks;
  }

  // ============================================
  // File & Size Helpers
  // ============================================

  /// Format file size to human readable format (e.g., "1.5 MB")
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Get file extension from filename
  static String? getFileExtension(String filename) {
    final lastDot = filename.lastIndexOf('.');
    if (lastDot == -1 || lastDot == filename.length - 1) return null;
    return filename.substring(lastDot + 1).toLowerCase();
  }

  /// Get filename without extension
  static String getFilenameWithoutExtension(String filename) {
    final lastDot = filename.lastIndexOf('.');
    if (lastDot == -1) return filename;
    return filename.substring(0, lastDot);
  }

  // ============================================
  // Color Helpers
  // ============================================

  /// Convert hex color string to Color
  static Color? hexToColor(String hexString) {
    try {
      final buffer = StringBuffer();
      if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return null;
    }
  }

  /// Convert Color to hex string
  static String colorToHex(Color color, {bool includeAlpha = false}) {
    if (includeAlpha) {
      return '#${color.toARGB32().toRadixString(16).padLeft(8, '0')}';
    }
    return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
  }

  /// Lighten a color by a percentage
  static Color lightenColor(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness + amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }

  /// Darken a color by a percentage
  static Color darkenColor(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final lightness = (hsl.lightness - amount).clamp(0.0, 1.0);
    return hsl.withLightness(lightness).toColor();
  }

  // ============================================
  // Crypto & Hash Helpers
  // ============================================

  /// Generate MD5 hash
  static String md5Hash(String input) {
    return md5.convert(utf8.encode(input)).toString();
  }

  /// Generate SHA256 hash
  static String sha256Hash(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  /// Generate simple hash code for strings
  static int simpleHash(String input) {
    return input.hashCode;
  }

  // ============================================
  // Platform & Device Helpers
  // ============================================

  /// Check if running on mobile (iOS or Android)
  static bool isMobile(BuildContext context) {
    return Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.android;
  }

  /// Check if running on desktop (Windows, macOS, Linux)
  static bool isDesktop(BuildContext context) {
    return Theme.of(context).platform == TargetPlatform.windows ||
        Theme.of(context).platform == TargetPlatform.macOS ||
        Theme.of(context).platform == TargetPlatform.linux;
  }

  /// Check if running on web
  static bool isWeb(BuildContext context) {
    return kIsWeb;
  }

  // ============================================
  // Miscellaneous Helpers
  // ============================================

  /// Generate a random ID (using timestamp)
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Delay execution
  static Future<void> delay(Duration duration) {
    return Future.delayed(duration);
  }

  /// Safe division (avoid divide by zero)
  static double safeDivide(
    num numerator,
    num denominator, {
    double defaultValue = 0.0,
  }) {
    if (denominator == 0) return defaultValue;
    return numerator / denominator;
  }

  /// Clamp value between min and max
  static T clamp<T extends num>(T value, T min, T max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  /// Check if value is between min and max (inclusive)
  static bool isBetween<T extends num>(T value, T min, T max) {
    return value >= min && value <= max;
  }
}
