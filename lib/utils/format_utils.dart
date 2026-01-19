import 'package:intl/intl.dart';

/// --------------------------------------
/// FORMAT UTILITIES – định dạng dữ liệu
/// --------------------------------------

/// Format giá tiền thành: 1.200.000đ
String formatPrice(dynamic price) {
  if (price == null) return "";
  int value;

  if (price is int) {
    value = price;
  } else if (price is double) {
    value = price.toInt();
  } else if (price is String) {
    final cleaned = price.replaceAll(RegExp(r'[^0-9]'), '');
    value = int.tryParse(cleaned) ?? 0;
  } else {
    return "";
  }

  return "${NumberFormat('#,###').format(value).replaceAll(",", ".")}đ";
}

/// Format ngày DateTime → dd/MM/yyyy
String formatDate(DateTime? date) {
  if (date == null) return "";
  return DateFormat('dd/MM/yyyy').format(date);
}

/// Format ngày ISO string → dd/MM/yyyy
String formatDateFromString(String? dateString) {
  if (dateString == null || dateString.isEmpty) return "";
  try {
    final date = DateTime.parse(dateString);
    return DateFormat('dd/MM/yyyy').format(date);
  } catch (_) {
    return "";
  }
}

/// Format giờ → HH:mm
String formatTime(String time) {
  if (time.length >= 5) return time.substring(0, 5);
  return time;
}

/// Format DateTime → HH:mm
String formatTimeFromDate(DateTime date) {
  return DateFormat('HH:mm').format(date);
}

/// Format ngày giờ đầy đủ dd/MM/yyyy HH:mm
String formatDateTime(DateTime? dt) {
  if (dt == null) return "";
  return DateFormat('dd/MM/yyyy HH:mm').format(dt);
}

/// Xóa dấu tiếng Việt (dùng cho search không dấu)
String removeVietnameseTones(String input) {
  if (input.isEmpty) return input;

  const withDiacritics =
      "àáạảãâầấậẩẫăằắặẳẵ"
      "èéẹẻẽêềếệểễ"
      "ìíịỉĩ"
      "òóọỏõôồốộổỗơờớợởỡ"
      "ùúụủũưừứựửữ"
      "ỳýỵỷỹ"
      "đ"
      "ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴ"
      "ÈÉẸẺẼÊỀẾỆỂỄ"
      "ÌÍỊỈĨ"
      "ÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠ"
      "ÙÚỤỦŨƯỪỨỰỬỮ"
      "ỲÝỴỶỸ"
      "Đ";

  const withoutDiacritics =
      "aaaaaaaaaaaaaaaaa"
      "eeeeeeeeeee"
      "iiiii"
      "ooooooooooooooooo"
      "uuuuuuuuuuu"
      "yyyyy"
      "d"
      "AAAAAAAAAAAAAAAAA"
      "EEEEEEEEEEE"
      "IIIII"
      "OOOOOOOOOOOOOOOOO"
      "UUUUUUUUUUU"
      "YYYYY"
      "D";

  return input
      .split("")
      .map((c) {
    final index = withDiacritics.indexOf(c);
    return index != -1 ? withoutDiacritics[index] : c;
  })
      .join()
      .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), '');
}

/// =========================================
/// CLASS FormatUtils – bổ sung hàm toDateString
/// =========================================
class FormatUtils {
  /// Convert DateTime → yyyy-MM-dd (chuẩn để gửi API)
  static String toDateString(DateTime date) {
    return "${date.year.toString().padLeft(4, '0')}-"
        "${date.month.toString().padLeft(2, '0')}-"
        "${date.day.toString().padLeft(2, '0')}";
  }
}
