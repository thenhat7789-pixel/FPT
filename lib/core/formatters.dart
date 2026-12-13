/// Định dạng số, tiền tệ và ngày tháng theo kiểu Việt Nam.
String twoDigits(int value) => value.toString().padLeft(2, '0');

String formatVnd(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  return '${buffer.toString()}đ';
}

String formatDate(DateTime date) =>
    '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year}';

String formatDateTime(DateTime date) =>
    '${formatDate(date)} · ${twoDigits(date.hour)}:${twoDigits(date.minute)}';

String formatShortDate(DateTime date) =>
    '${twoDigits(date.day)}/${twoDigits(date.month)}';

/// Nhãn ngắn để hiển thị trên trục biểu đồ.
String formatDayLabel(DateTime date) =>
    '${twoDigits(date.day)}/${twoDigits(date.month)}';

String formatWeekday(DateTime date) {
  const names = [
    'Thứ 2',
    'Thứ 3',
    'Thứ 4',
    'Thứ 5',
    'Thứ 6',
    'Thứ 7',
    'Chủ nhật',
  ];
  return names[date.weekday - 1];
}

/// Sinh mã đơn dạng LH-2612-0001.
String buildCode({required String prefix, required DateTime time, required int sequence}) {
  final year = twoDigits(time.year % 100);
  final month = twoDigits(time.month);
  return '$prefix-$year$month-${sequence.toString().padLeft(4, '0')}';
}

/// Lấy dòng đầu (số nhà + tên đường) từ địa chỉ đầy đủ.
String firstAddressLine(String address) {
  final parts = address
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();
  return parts.isEmpty ? address.trim() : parts.first;
}

/// Tọa độ dạng 13.09254, 109.31872.
String formatCoords(double latitude, double longitude) =>
    '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

/// Link mở điểm trên Google Maps (dùng cho quản trị viên xem vị trí).
String googleMapsPointUrl(double latitude, double longitude) =>
    'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';

/// Link chỉ đường tới điểm (dùng cho kỹ thuật viên điều hướng).
String googleMapsDirectionsUrl(double latitude, double longitude) =>
    'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude';

/// Lấy số thứ tự cuối cùng của mã đã có để tránh trùng mã.
int sequenceFromCodes(Iterable<String> codes) {
  var max = 0;
  for (final code in codes) {
    final parts = code.split('-');
    final value = int.tryParse(parts.isEmpty ? '' : parts.last);
    if (value != null && value > max) max = value;
  }
  return max;
}
