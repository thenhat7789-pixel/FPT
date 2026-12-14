import 'package:flutter/material.dart';

import '../core/app_info.dart';

T _enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}

int _asInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse('${value ?? ''}') ?? 0;
}

int? _asIntOrNull(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double? _asDoubleOrNull(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

List<String> _asStringList(Object? value) {
  if (value is List) return value.map((e) => '$e').toList();
  return const [];
}

String _asString(Object? value) => value?.toString() ?? '';

DateTime _asDate(Object? value) =>
    DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();

// ---------------------------------------------------------------------------
// Gói cước
// ---------------------------------------------------------------------------

enum PackageType { internet, combo, business, camera }

extension PackageTypeX on PackageType {
  String get label => switch (this) {
        PackageType.internet => 'Internet cá nhân',
        PackageType.combo => 'Combo Internet + Truyền hình',
        PackageType.business => 'Internet doanh nghiệp',
        PackageType.camera => 'Camera FPT',
      };

  String get shortLabel => switch (this) {
        PackageType.internet => 'Internet',
        PackageType.combo => 'Combo',
        PackageType.business => 'Doanh nghiệp',
        PackageType.camera => 'Camera',
      };

  String get description => switch (this) {
        PackageType.internet =>
          'Phù hợp hộ gia đình, học online, làm việc tại nhà và giải trí.',
        PackageType.combo =>
          'Internet tốc độ cao kèm truyền hình FPT Play, tiết kiệm hơn đăng ký riêng.',
        PackageType.business =>
          'Đường truyền riêng, ưu tiên băng thông và hỗ trợ kỹ thuật theo hợp đồng.',
        PackageType.camera =>
          'Camera IP lưu trữ cloud, xem mọi lúc trên điện thoại.',
      };

  IconData get icon => switch (this) {
        PackageType.internet => Icons.wifi_rounded,
        PackageType.combo => Icons.live_tv_rounded,
        PackageType.business => Icons.apartment_rounded,
        PackageType.camera => Icons.videocam_rounded,
      };
}

class PackageItem {
  const PackageItem({
    required this.id,
    required this.name,
    required this.type,
    required this.price,
    this.originalPrice,
    this.speed = '',
    this.channels = '',
    this.device = '',
    this.perks = const [],
    this.note = '',
    this.popular = false,
    this.active = true,
    this.sort = 0,
  });

  final String id;
  final String name;
  final PackageType type;
  final int price;
  final int? originalPrice;
  final String speed;
  final String channels;
  final String device;
  final List<String> perks;
  final String note;
  final bool popular;
  final bool active;
  final int sort;

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  PackageItem copyWith({
    String? name,
    PackageType? type,
    int? price,
    int? originalPrice,
    bool clearOriginalPrice = false,
    String? speed,
    String? channels,
    String? device,
    List<String>? perks,
    String? note,
    bool? popular,
    bool? active,
    int? sort,
  }) {
    return PackageItem(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      price: price ?? this.price,
      originalPrice:
          clearOriginalPrice ? null : (originalPrice ?? this.originalPrice),
      speed: speed ?? this.speed,
      channels: channels ?? this.channels,
      device: device ?? this.device,
      perks: perks ?? this.perks,
      note: note ?? this.note,
      popular: popular ?? this.popular,
      active: active ?? this.active,
      sort: sort ?? this.sort,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'price': price,
        'originalPrice': originalPrice,
        'speed': speed,
        'channels': channels,
        'device': device,
        'perks': perks,
        'note': note,
        'popular': popular,
        'active': active,
        'sort': sort,
      };

  factory PackageItem.fromJson(Map<String, dynamic> json) => PackageItem(
        id: _asString(json['id']),
        name: _asString(json['name']),
        type: _enumByName(
            PackageType.values, json['type'], PackageType.internet),
        price: _asInt(json['price']),
        originalPrice: _asIntOrNull(json['originalPrice']),
        speed: _asString(json['speed']),
        channels: _asString(json['channels']),
        device: _asString(json['device']),
        perks: _asStringList(json['perks']),
        note: _asString(json['note']),
        popular: json['popular'] == true,
        active: json['active'] != false,
        sort: _asInt(json['sort']),
      );
}

// ---------------------------------------------------------------------------
// Trạng thái đơn / phiếu
// ---------------------------------------------------------------------------

enum OrderStatus { moi, daLienHe, daHen, dangLap, hoanThanh, huy }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
        OrderStatus.moi => 'Mới',
        OrderStatus.daLienHe => 'Đã liên hệ',
        OrderStatus.daHen => 'Đã hẹn lắp',
        OrderStatus.dangLap => 'Đang lắp đặt',
        OrderStatus.hoanThanh => 'Hoàn thành',
        OrderStatus.huy => 'Đã huỷ',
      };

  String get hint => switch (this) {
        OrderStatus.moi => 'Đơn vừa tiếp nhận, chờ nhân viên gọi xác nhận.',
        OrderStatus.daLienHe => 'Đã gọi xác nhận với khách hàng.',
        OrderStatus.daHen => 'Đã thống nhất ngày giờ lắp đặt.',
        OrderStatus.dangLap => 'Kỹ thuật viên đang thi công.',
        OrderStatus.hoanThanh => 'Đã lắp xong và nghiệm thu.',
        OrderStatus.huy => 'Khách huỷ hoặc không liên hệ được.',
      };

  Color get color => switch (this) {
        OrderStatus.moi => BrandColor.blue,
        OrderStatus.daLienHe => BrandColor.warning,
        OrderStatus.daHen => BrandColor.purple,
        OrderStatus.dangLap => const Color(0xFF0E7490),
        OrderStatus.hoanThanh => BrandColor.success,
        OrderStatus.huy => BrandColor.muted,
      };

  bool get isFinished => this == OrderStatus.hoanThanh || this == OrderStatus.huy;
}

enum TicketStatus { moi, dangXuLy, daXong }

extension TicketStatusX on TicketStatus {
  String get label => switch (this) {
        TicketStatus.moi => 'Mới',
        TicketStatus.dangXuLy => 'Đang xử lý',
        TicketStatus.daXong => 'Đã xong',
      };

  String get hint => switch (this) {
        TicketStatus.moi => 'Phiếu vừa tiếp nhận, chờ phân công.',
        TicketStatus.dangXuLy => 'Kỹ thuật viên đang kiểm tra, xử lý.',
        TicketStatus.daXong => 'Sự cố đã được khắc phục.',
      };

  Color get color => switch (this) {
        TicketStatus.moi => BrandColor.blue,
        TicketStatus.dangXuLy => BrandColor.warning,
        TicketStatus.daXong => BrandColor.success,
      };
}

enum TicketCategory { matMang, chamMang, truyenHinh, camera, khac }

extension TicketCategoryX on TicketCategory {
  String get label => switch (this) {
        TicketCategory.matMang => 'Mất kết nối Internet',
        TicketCategory.chamMang => 'Mạng chậm, chập chờn',
        TicketCategory.truyenHinh => 'Truyền hình / FPT Play',
        TicketCategory.camera => 'Camera FPT',
        TicketCategory.khac => 'Sự cố khác',
      };

  IconData get icon => switch (this) {
        TicketCategory.matMang => Icons.wifi_off_rounded,
        TicketCategory.chamMang => Icons.speed_rounded,
        TicketCategory.truyenHinh => Icons.live_tv_rounded,
        TicketCategory.camera => Icons.videocam_off_rounded,
        TicketCategory.khac => Icons.build_circle_outlined,
      };
}

enum StaffRole { admin, technician }

extension StaffRoleX on StaffRole {
  String get label => switch (this) {
        StaffRole.admin => 'Quản trị viên',
        StaffRole.technician => 'Kỹ thuật viên',
      };

  String get description => switch (this) {
        StaffRole.admin =>
          'Toàn quyền xử lý đơn, báo hỏng, gói cước và quản lý tài khoản.',
        StaffRole.technician =>
          'Xem và cập nhật đơn đăng ký, phiếu báo hỏng được phân công.',
      };
}

// ---------------------------------------------------------------------------
// Nhân sự
// ---------------------------------------------------------------------------

class Staff {
  const Staff({
    required this.id,
    required this.name,
    required this.username,
    required this.password,
    required this.role,
    this.email = '',
    this.phone = '',
    this.area = '',
    this.active = true,
  });

  final String id;
  final String name;
  final String username;
  final String password;
  final StaffRole role;
  final String email;
  final String phone;
  final String area;
  final bool active;

  bool get isAdmin => role == StaffRole.admin;

  Staff copyWith({
    String? name,
    String? username,
    String? password,
    StaffRole? role,
    String? email,
    String? phone,
    String? area,
    bool? active,
  }) =>
      Staff(
        id: id,
        name: name ?? this.name,
        username: username ?? this.username,
        password: password ?? this.password,
        role: role ?? this.role,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        area: area ?? this.area,
        active: active ?? this.active,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'password': password,
        'role': role.name,
        'email': email,
        'phone': phone,
        'area': area,
        'active': active,
      };

  factory Staff.fromJson(Map<String, dynamic> json) => Staff(
        id: _asString(json['id']),
        name: _asString(json['name']),
        username: _asString(json['username']),
        password: _asString(json['password']),
        role: _enumByName(StaffRole.values, json['role'], StaffRole.technician),
        email: _asString(json['email']),
        phone: _asString(json['phone']),
        area: _asString(json['area']),
        active: json['active'] != false,
      );
}

// ---------------------------------------------------------------------------
// Dòng thời gian xử lý
// ---------------------------------------------------------------------------

class TimelineEvent {
  const TimelineEvent({
    required this.label,
    required this.at,
    required this.by,
    this.note = '',
  });

  final String label;
  final String note;
  final DateTime at;
  final String by;

  Map<String, dynamic> toJson() => {
        'label': label,
        'note': note,
        'at': at.toIso8601String(),
        'by': by,
      };

  factory TimelineEvent.fromJson(Map<String, dynamic> json) => TimelineEvent(
        label: _asString(json['label']),
        note: _asString(json['note']),
        at: _asDate(json['at']),
        by: _asString(json['by']),
      );
}

// ---------------------------------------------------------------------------
// Đơn đăng ký lắp đặt
// ---------------------------------------------------------------------------

class Order {
  const Order({
    required this.code,
    required this.packageId,
    required this.packageName,
    required this.price,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.ward,
    required this.appointmentDate,
    required this.createdAt,
    this.latitude,
    this.longitude,
    this.slot = '',
    this.note = '',
    this.status = OrderStatus.moi,
    this.assignedTo,
    this.timeline = const [],
  });

  final String code;
  final String packageId;

  /// Tên và giá được lưu lại tại thời điểm đặt để đơn cũ không bị đổi theo bảng giá mới.
  final String packageName;
  final int price;
  final String customerName;
  final String phone;
  final String address;
  final String ward;
  final DateTime appointmentDate;
  final String slot;
  final String note;
  final OrderStatus status;
  final String? assignedTo;
  final DateTime createdAt;
  final List<TimelineEvent> timeline;
  final double? latitude;
  final double? longitude;

  bool get hasLocation => latitude != null && longitude != null;

  String get addressLine => ward.isEmpty ? address : '$address, $ward';

  Order copyWith({
    OrderStatus? status,
    String? assignedTo,
    bool removeAssignee = false,
    List<TimelineEvent>? timeline,
  }) {
    return Order(
      code: code,
      packageId: packageId,
      packageName: packageName,
      price: price,
      customerName: customerName,
      phone: phone,
      address: address,
      ward: ward,
      appointmentDate: appointmentDate,
      slot: slot,
      note: note,
      status: status ?? this.status,
      assignedTo: removeAssignee ? null : (assignedTo ?? this.assignedTo),
      createdAt: createdAt,
      timeline: timeline ?? this.timeline,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'packageId': packageId,
        'packageName': packageName,
        'price': price,
        'customerName': customerName,
        'phone': phone,
        'address': address,
        'ward': ward,
        'appointmentDate': appointmentDate.toIso8601String(),
        'slot': slot,
        'note': note,
        'status': status.name,
        'assignedTo': assignedTo,
        'createdAt': createdAt.toIso8601String(),
        'timeline': timeline.map((e) => e.toJson()).toList(),
        'latitude': latitude,
        'longitude': longitude,
      };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        code: _asString(json['code']),
        packageId: _asString(json['packageId']),
        packageName: _asString(json['packageName']),
        price: _asInt(json['price']),
        customerName: _asString(json['customerName']),
        phone: _asString(json['phone']),
        address: _asString(json['address']),
        ward: _asString(json['ward']),
        appointmentDate: _asDate(json['appointmentDate']),
        slot: _asString(json['slot']),
        note: _asString(json['note']),
        status: _enumByName(OrderStatus.values, json['status'], OrderStatus.moi),
        assignedTo: json['assignedTo'] == null ? null : _asString(json['assignedTo']),
        createdAt: _asDate(json['createdAt']),
        latitude: _asDoubleOrNull(json['latitude']),
        longitude: _asDoubleOrNull(json['longitude']),
        timeline: (json['timeline'] as List?)
                ?.map((e) => TimelineEvent.fromJson(
                    Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
      );
}

// ---------------------------------------------------------------------------
// Phiếu báo hỏng
// ---------------------------------------------------------------------------

class Ticket {
  const Ticket({
    required this.code,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.category,
    required this.description,
    required this.createdAt,
    this.latitude,
    this.longitude,
    this.status = TicketStatus.moi,
    this.assignedTo,
    this.timeline = const [],
  });

  final String code;
  final String customerName;
  final String phone;
  final String address;
  final TicketCategory category;
  final String description;
  final TicketStatus status;
  final String? assignedTo;
  final DateTime createdAt;
  final List<TimelineEvent> timeline;
  final double? latitude;
  final double? longitude;

  bool get hasLocation => latitude != null && longitude != null;

  Ticket copyWith({
    TicketStatus? status,
    String? assignedTo,
    bool removeAssignee = false,
    List<TimelineEvent>? timeline,
  }) {
    return Ticket(
      code: code,
      customerName: customerName,
      phone: phone,
      address: address,
      category: category,
      description: description,
      status: status ?? this.status,
      assignedTo: removeAssignee ? null : (assignedTo ?? this.assignedTo),
      createdAt: createdAt,
      timeline: timeline ?? this.timeline,
      latitude: latitude,
      longitude: longitude,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'customerName': customerName,
        'phone': phone,
        'address': address,
        'category': category.name,
        'description': description,
        'status': status.name,
        'assignedTo': assignedTo,
        'createdAt': createdAt.toIso8601String(),
        'timeline': timeline.map((e) => e.toJson()).toList(),
        'latitude': latitude,
        'longitude': longitude,
      };

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
        code: _asString(json['code']),
        customerName: _asString(json['customerName']),
        phone: _asString(json['phone']),
        address: _asString(json['address']),
        category: _enumByName(
            TicketCategory.values, json['category'], TicketCategory.khac),
        description: _asString(json['description']),
        status: _enumByName(
            TicketStatus.values, json['status'], TicketStatus.moi),
        assignedTo: json['assignedTo'] == null ? null : _asString(json['assignedTo']),
        createdAt: _asDate(json['createdAt']),
        latitude: _asDoubleOrNull(json['latitude']),
        longitude: _asDoubleOrNull(json['longitude']),
        timeline: (json['timeline'] as List?)
                ?.map((e) => TimelineEvent.fromJson(
                    Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
      );
}
