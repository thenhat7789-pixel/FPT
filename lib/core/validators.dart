/// Chuẩn hoá và kiểm tra dữ liệu nhập của khách hàng.
String normalizePhone(String? input) {
  final digits = (input ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('84') && digits.length > 9) {
    return '0${digits.substring(2)}';
  }
  return digits;
}

String phoneLast4(String? input) {
  final normalized = normalizePhone(input);
  if (normalized.length <= 4) return normalized;
  return normalized.substring(normalized.length - 4);
}

String? validateName(String? value) {
  final name = (value ?? '').trim();
  if (name.isEmpty) return 'Vui lòng nhập họ tên';
  if (name.length < 3) return 'Họ tên quá ngắn';
  if (name.split(RegExp(r'\s+')).length < 2) {
    return 'Vui lòng nhập đầy đủ họ và tên';
  }
  return null;
}

String? validatePhone(String? value) {
  final phone = normalizePhone(value);
  if (phone.isEmpty) return 'Vui lòng nhập số điện thoại';
  if (!RegExp(r'^0\d{9}$').hasMatch(phone)) {
    return 'Số điện thoại gồm 10 số và bắt đầu bằng 0';
  }
  return null;
}

String? validateAddress(String? value) {
  final address = (value ?? '').trim();
  if (address.isEmpty) return 'Vui lòng nhập địa chỉ lắp đặt';
  if (address.length < 8) {
    return 'Ghi rõ số nhà, đường, tổ dân phố để kỹ thuật viên tìm được';
  }
  return null;
}

String? validateDescription(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Vui lòng mô tả sự cố';
  if (text.length < 15) {
    return 'Mô tả thêm ít nhất 15 ký tự để kỹ thuật viên nắm được tình trạng';
  }
  return null;
}

String? validateLookupCode(String? value, {required String prefix}) {
  final code = (value ?? '').trim().toUpperCase();
  if (code.isEmpty) return 'Vui lòng nhập mã tra cứu';
  if (!code.startsWith(prefix)) return 'Mã tra cứu phải bắt đầu bằng $prefix';
  return null;
}

String? validatePhoneLast4(String? value) {
  final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return 'Vui lòng nhập 4 số cuối điện thoại';
  if (digits.length != 4) return 'Chỉ cần 4 số cuối của số điện thoại';
  return null;
}
