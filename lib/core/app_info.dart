import 'package:flutter/material.dart';

/// Thông tin đơn vị và nhận diện thương hiệu dùng trong toàn ứng dụng.
class AppInfo {
  const AppInfo._();

  static const String brand = 'FPT Telecom';
  static const String branch = 'Tuy Hòa';
  static const String hotline = '1900 6600 - 1800 6000';
  static const String hotlineDial = '19006600';
  static const String zalo = '0896 464 628';
  static const String zaloUrl = 'https://zalo.me/0896464628';
  static const String email = 'dongtv6@fpt.com.vn';
  static const String address =
      'A11/11A Trần Phú, Phường Tuy Hòa, tỉnh Đắk Lắk';
  static const String mapUrl =
      'https://www.google.com/maps/search/?api=1&query=A11%2F11A+Tran+Phu+Phuong+Tuy+Hoa+Dak+Lak';
  static const String openingHours = 'Thứ 2 – Thứ 7: 8:00 – 20:00';
  static const String sundayHours = 'Chủ nhật: 8:00 – 17:00';
  static const String tagline =
      'Internet – Truyền hình – Camera cho gia đình và doanh nghiệp tại Tuy Hòa';
  static const String dataNote =
      'Giá và khuyến mãi mang tính tham khảo, có thể thay đổi theo khu vực và thời điểm.';
}

class BrandColor {
  const BrandColor._();

  static const Color blue = Color(0xFF00539B);
  static const Color blueDark = Color(0xFF00305C);
  static const Color blueSoft = Color(0xFFE9F2FB);
  static const Color orange = Color(0xFFF37021);
  static const Color orangeSoft = Color(0xFFFFF1E6);
  static const Color ink = Color(0xFF102A43);
  static const Color muted = Color(0xFF5B7188);
  static const Color border = Color(0xFFDCE5EF);
  static const Color background = Color(0xFFF5F8FC);
  static const Color success = Color(0xFF12805C);
  static const Color warning = Color(0xFFB7791F);
  static const Color danger = Color(0xFFC53030);
  static const Color purple = Color(0xFF6B46C1);
}

/// Danh sách phường/xã dùng cho biểu mẫu địa chỉ.
/// Cập nhật lại theo địa giới hành chính mới nhất của Tuy Hòa.
const List<String> kTuyHoaWards = [
  'Phường Tuy Hòa',
  'Phường Bình Kiến',
  'Phường Phú Đông',
  'Phường Phú Lâm',
  'Phường Phú Thạnh',
  'Phường 1',
  'Phường 2',
  'Phường 3',
  'Phường 4',
  'Phường 5',
  'Phường 6',
  'Phường 7',
  'Phường 8',
  'Phường 9',
  'Xã Hòa Kiến',
  'Xã An Phú',
  'Khu vực khác',
];

const List<String> kAppointmentSlots = [
  'Sáng (8:00 – 12:00)',
  'Chiều (13:30 – 17:30)',
  'Tối (18:00 – 20:00)',
];