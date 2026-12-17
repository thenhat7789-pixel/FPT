import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../core/formatters.dart';
import '../core/validators.dart';
import 'models.dart';
import 'seed.dart';
import 'storage.dart';

/// Nguồn dữ liệu duy nhất của ứng dụng.
/// Mọi thao tác đều đi qua đây để dễ thay thế bằng Firebase sau này.
class Store extends ChangeNotifier {
  Store(this._storage);

  final Storage _storage;

  static const String _packagesKey = 'packages';
  static const String _ordersKey = 'orders';
  static const String _ticketsKey = 'tickets';
  static const String _staffKey = 'staff';
  static const String _orderSeqKey = 'orderSeq';
  static const String _ticketSeqKey = 'ticketSeq';
  static const String _sessionKey = 'session';

  List<PackageItem> packages = [];
  List<Order> orders = [];
  List<Ticket> tickets = [];
  List<Staff> staff = [];

  Staff? currentStaff;
  int _orderSeq = 0;
  int _ticketSeq = 0;
  bool isReady = false;
  final List<StreamSubscription<fs.QuerySnapshot<Map<String, dynamic>>>>
      _fsSubs = [];

  bool get isLoggedIn => currentStaff != null;
  bool get isAdmin => currentStaff?.isAdmin ?? false;

  Future<void> load() async {
    packages = [...(_readList(_packagesKey, PackageItem.fromJson) ?? seedPackages())];
    orders = [...(_readList(_ordersKey, Order.fromJson) ?? seedOrders())];
    tickets = [...(_readList(_ticketsKey, Ticket.fromJson) ?? seedTickets())];
    staff = [...(_readList(_staffKey, Staff.fromJson) ?? seedStaff())];

    _orderSeq = int.tryParse(_storage.read(_orderSeqKey) ?? '') ??
        sequenceFromCodes(orders.map((o) => o.code));
    _ticketSeq = int.tryParse(_storage.read(_ticketSeqKey) ?? '') ??
        sequenceFromCodes(tickets.map((t) => t.code));

    final sessionId = _storage.read(_sessionKey);
    if (sessionId != null) {
      currentStaff = _firstWhereOrNull(staff, (s) => s.id == sessionId);
    }

    if (_hasFirebase) {
      await _loadAndSubscribeFirestore();
    }

    isReady = true;
    notifyListeners();
    await _savePackages();
    await _saveOrders();
    await _saveTickets();
    await _saveStaff();
  }

  @override
  void dispose() {
    for (final sub in _fsSubs) {
      sub.cancel();
    }
    _fsSubs.clear();
    super.dispose();
  }

  // ---------------------------------------------------------------------
  // Truy vấn gói cước
  // ---------------------------------------------------------------------

  List<PackageItem> get activePackages {
    final list = packages.where((p) => p.active).toList()
      ..sort((a, b) => a.sort.compareTo(b.sort));
    return list;
  }

  List<PackageItem> packagesOf(PackageType type) =>
      activePackages.where((p) => p.type == type).toList();

  List<PackageItem> get popularPackages =>
      activePackages.where((p) => p.popular).toList();

  PackageItem? packageById(String id) =>
      _firstWhereOrNull(packages, (p) => p.id == id);

  // ---------------------------------------------------------------------
  // Truy vấn đơn / phiếu
  // ---------------------------------------------------------------------

  List<Order> get ordersSorted {
    final list = [...orders]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<Ticket> get ticketsSorted {
    final list = [...tickets]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Order? orderByCode(String code) {
    final normalized = code.trim().toUpperCase();
    return _firstWhereOrNull(
        orders, (o) => o.code.toUpperCase() == normalized);
  }

  Ticket? ticketByCode(String code) {
    final normalized = code.trim().toUpperCase();
    return _firstWhereOrNull(
        tickets, (t) => t.code.toUpperCase() == normalized);
  }

  /// Tra cứu theo mã + 4 số cuối điện thoại để không lộ dữ liệu khách khác.
  Order? lookupOrder(String code, String last4) {
    final order = orderByCode(code);
    if (order == null) return null;
    if (phoneLast4(order.phone) != last4.replaceAll(RegExp(r'\D'), '')) {
      return null;
    }
    return order;
  }

  Ticket? lookupTicket(String code, String last4) {
    final ticket = ticketByCode(code);
    if (ticket == null) return null;
    if (phoneLast4(ticket.phone) != last4.replaceAll(RegExp(r'\D'), '')) {
      return null;
    }
    return ticket;
  }

  // ---------------------------------------------------------------------
  // Nhân sự
  // ---------------------------------------------------------------------

  List<Staff> get technicians =>
      staff.where((s) => s.role == StaffRole.technician && s.active).toList();

  String staffName(String? id) {
    if (id == null || id.isEmpty) return 'Chưa phân công';
    final member = _firstWhereOrNull(staff, (s) => s.id == id);
    return member?.name ?? id;
  }

  Staff? staffById(String? id) =>
      id == null ? null : _firstWhereOrNull(staff, (s) => s.id == id);

  // ---------------------------------------------------------------------
  // Đơn đăng ký
  // ---------------------------------------------------------------------

  Future<Order> createOrder({
    required PackageItem package,
    required String customerName,
    required String phone,
    required String address,
    required String ward,
    required DateTime appointmentDate,
    required String slot,
    String note = '',
    double? latitude,
    double? longitude,
  }) async {
    final now = DateTime.now();
    _orderSeq += 1;
    final order = Order(
      code: buildCode(prefix: 'LH', time: now, sequence: _orderSeq),
      packageId: package.id,
      packageName: package.name,
      price: package.price,
      customerName: customerName.trim(),
      phone: normalizePhone(phone),
      address: address.trim(),
      ward: ward,
      appointmentDate: appointmentDate,
      slot: slot,
      note: note.trim(),
      createdAt: now,
      latitude: latitude,
      longitude: longitude,
      timeline: [
        TimelineEvent(
          label: OrderStatus.moi.label,
          note: 'Khách đăng ký trực tuyến',
          at: now,
          by: 'Hệ thống',
        ),
      ],
    );

    orders.insert(0, order);
    await _fsSet('orders', order.code, order.toJson());
    await _saveOrders();
    await _storage.write(_orderSeqKey, '$_orderSeq');
    notifyListeners();
    return order;
  }

  Future<void> updateOrderStatus(
    String code,
    OrderStatus status, {
    String note = '',
  }) async {
    final index = orders.indexWhere((o) => o.code == code);
    if (index < 0) return;

    final current = orders[index];
    final event = TimelineEvent(
      label: status.label,
      note: note.trim(),
      at: DateTime.now(),
      by: currentStaff?.name ?? 'Quản trị',
    );
    orders[index] = current.copyWith(
      status: status,
      timeline: [...current.timeline, event],
    );
    await _fsSet('orders', orders[index].code, orders[index].toJson());
    await _saveOrders();
    notifyListeners();
  }

  Future<void> assignOrder(String code, String? staffId) async {
    final index = orders.indexWhere((o) => o.code == code);
    if (index < 0) return;
    final current = orders[index];

    if (staffId == null) {
      orders[index] = current.copyWith(removeAssignee: true);
    } else {
      final event = TimelineEvent(
        label: 'Phân công kỹ thuật viên',
        note: staffName(staffId),
        at: DateTime.now(),
        by: currentStaff?.name ?? 'Quản trị',
      );
      orders[index] = current.copyWith(
        assignedTo: staffId,
        timeline: [...current.timeline, event],
      );
    }
    await _fsSet('orders', orders[index].code, orders[index].toJson());
    await _saveOrders();
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Phiếu báo hỏng
  // ---------------------------------------------------------------------

  Future<Ticket> createTicket({
    required String customerName,
    required String phone,
    required String address,
    required TicketCategory category,
    required String description,
    double? latitude,
    double? longitude,
  }) async {
    final now = DateTime.now();
    _ticketSeq += 1;
    final ticket = Ticket(
      code: buildCode(prefix: 'BH', time: now, sequence: _ticketSeq),
      customerName: customerName.trim(),
      phone: normalizePhone(phone),
      address: address.trim(),
      category: category,
      description: description.trim(),
      createdAt: now,
      latitude: latitude,
      longitude: longitude,
      timeline: [
        TimelineEvent(
          label: TicketStatus.moi.label,
          note: 'Khách gửi báo hỏng trực tuyến',
          at: now,
          by: 'Hệ thống',
        ),
      ],
    );

    tickets.insert(0, ticket);
    await _fsSet('tickets', ticket.code, ticket.toJson());
    await _saveTickets();
    await _storage.write(_ticketSeqKey, '$_ticketSeq');
    notifyListeners();
    return ticket;
  }

  Future<void> updateTicketStatus(
    String code,
    TicketStatus status, {
    String note = '',
  }) async {
    final index = tickets.indexWhere((t) => t.code == code);
    if (index < 0) return;

    final current = tickets[index];
    final event = TimelineEvent(
      label: status.label,
      note: note.trim(),
      at: DateTime.now(),
      by: currentStaff?.name ?? 'Quản trị',
    );
    tickets[index] = current.copyWith(
      status: status,
      timeline: [...current.timeline, event],
    );
    await _fsSet('tickets', tickets[index].code, tickets[index].toJson());
    await _saveTickets();
    notifyListeners();
  }

  Future<void> assignTicket(String code, String? staffId) async {
    final index = tickets.indexWhere((t) => t.code == code);
    if (index < 0) return;
    final current = tickets[index];

    if (staffId == null) {
      tickets[index] = current.copyWith(removeAssignee: true);
    } else {
      final event = TimelineEvent(
        label: 'Phân công kỹ thuật viên',
        note: staffName(staffId),
        at: DateTime.now(),
        by: currentStaff?.name ?? 'Quản trị',
      );
      tickets[index] = current.copyWith(
        assignedTo: staffId,
        timeline: [...current.timeline, event],
      );
    }
    await _fsSet('tickets', tickets[index].code, tickets[index].toJson());
    await _saveTickets();
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Quản trị gói cước
  // ---------------------------------------------------------------------

  Future<void> upsertPackage(PackageItem package) async {
    final index = packages.indexWhere((p) => p.id == package.id);
    if (index >= 0) {
      packages[index] = package;
    } else {
      packages.add(package);
    }
    await _fsSet('packages', package.id, package.toJson());
    await _savePackages();
    notifyListeners();
  }

  Future<void> togglePackageActive(String id) async {
    final index = packages.indexWhere((p) => p.id == id);
    if (index < 0) return;
    packages[index] = packages[index].copyWith(
      active: !packages[index].active,
    );
    await _fsSet('packages', packages[index].id, packages[index].toJson());
    await _savePackages();
    notifyListeners();
  }

  Future<void> deletePackage(String id) async {
    packages.removeWhere((p) => p.id == id);
    await _fsDelete('packages', id);
    await _savePackages();
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Quản trị tài khoản & phân quyền
  // ---------------------------------------------------------------------

  bool isUsernameTaken(String username, {String? excludeId}) {
    final normalized = username.trim().toLowerCase();
    return staff.any(
      (s) => s.id != excludeId && s.username.toLowerCase() == normalized,
    );
  }

  bool isEmailTaken(String email, {String? excludeId}) {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    return staff.any(
      (s) => s.id != excludeId && s.email.toLowerCase() == normalized,
    );
  }

  bool get _hasFirebase => Firebase.apps.isNotEmpty;

  bool canModifyAccount(String id) {
    if (currentStaff?.id == id) return false;
    final target = _firstWhereOrNull(staff, (s) => s.id == id);
    if (target == null) return false;
    if (target.isAdmin && target.active) {
      final otherActiveAdmins = staff.where(
        (s) => s.id != id && s.isAdmin && s.active,
      );
      if (otherActiveAdmins.isEmpty) return false;
    }
    return true;
  }

  Future<void> upsertStaff(Staff member) async {
    final index = staff.indexWhere((s) => s.id == member.id);
    if (index >= 0) {
      staff[index] = member;
    } else {
      staff.add(member);
    }
    if (currentStaff?.id == member.id) {
      currentStaff = member;
    }
    await _fsSet('staff', member.id, member.toJson());
    await _saveStaff();
    notifyListeners();
  }

  Future<bool> toggleStaffActive(String id) async {
    if (!canModifyAccount(id)) return false;
    final index = staff.indexWhere((s) => s.id == id);
    if (index < 0) return false;
    staff[index] = staff[index].copyWith(active: !staff[index].active);
    await _fsSet('staff', staff[index].id, staff[index].toJson());
    await _saveStaff();
    notifyListeners();
    return true;
  }

  Future<bool> deleteStaff(String id) async {
    if (!canModifyAccount(id)) return false;
    staff.removeWhere((s) => s.id == id);
    await _fsDelete('staff', id);
    await _saveStaff();
    notifyListeners();
    return true;
  }

  Future<bool> changeOwnPassword(
    String currentPassword,
    String newPassword,
  ) async {
    final me = currentStaff;
    if (me == null || me.password != currentPassword) return false;
    final updated = me.copyWith(password: newPassword);
    final index = staff.indexWhere((s) => s.id == me.id);
    if (index >= 0) {
      staff[index] = updated;
    }
    currentStaff = updated;
    await _fsSet('staff', updated.id, updated.toJson());
    await _saveStaff();
    notifyListeners();
    return true;
  }

  Future<void> resetStaffPassword(String id, String newPassword) async {
    final index = staff.indexWhere((s) => s.id == id);
    if (index < 0) return;
    final updated = staff[index].copyWith(password: newPassword);
    staff[index] = updated;
    if (currentStaff?.id == id) {
      currentStaff = updated;
    }
    await _fsSet('staff', updated.id, updated.toJson());
    await _saveStaff();
    notifyListeners();
  }

  Future<bool> resetPasswordByRecovery({
    required String username,
    required String phone,
    required String newPassword,
  }) async {
    final cleanUser = username.trim().toLowerCase();
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');
    final index = staff.indexWhere(
      (s) =>
          s.active &&
          s.username.toLowerCase() == cleanUser &&
          s.phone.isNotEmpty &&
          s.phone.replaceAll(RegExp(r'\s+'), '') == cleanPhone,
    );
    if (index < 0) return false;
    final updated = staff[index].copyWith(password: newPassword);
    staff[index] = updated;
    if (currentStaff?.id == updated.id) {
      currentStaff = updated;
    }
    await _fsSet('staff', updated.id, updated.toJson());
    await _saveStaff();
    notifyListeners();
    return true;
  }

  Future<String?> registerStaffAccount({
    required String name,
    required String username,
    required String email,
    required String password,
    String phone = '',
    String area = '',
    StaffRole role = StaffRole.technician,
    bool signInAfterRegister = false,
  }) async {
    final cleanName = name.trim();
    final cleanUser = username.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (isUsernameTaken(cleanUser)) {
      return 'Tên đăng nhập này đã tồn tại.';
    }
    if (isEmailTaken(cleanEmail)) {
      return 'Gmail này đã được sử dụng cho tài khoản khác.';
    }

    if (_hasFirebase) {
      try {
        final credential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        await credential.user?.updateDisplayName(cleanName);
        if (!signInAfterRegister) {
          await FirebaseAuth.instance.signOut();
        }
      } on FirebaseAuthException catch (e) {
        return _firebaseAuthError(e);
      }
    }

    final member = Staff(
      id: 'stf_${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName,
      username: cleanUser,
      password: password,
      role: role,
      email: cleanEmail,
      phone: phone.trim(),
      area: area.trim(),
      active: true,
    );
    staff.add(member);
    if (signInAfterRegister) {
      currentStaff = member;
      await _storage.write(_sessionKey, member.id);
    }
    await _fsSet('staff', member.id, member.toJson());
    await _saveStaff();
    notifyListeners();
    return null;
  }

  Future<String?> sendPasswordResetEmail(String email) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Vui lòng nhập địa chỉ Gmail hợp lệ.';
    }

    if (_hasFirebase) {
      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: cleanEmail);
        return null;
      } on FirebaseAuthException catch (e) {
        return _firebaseAuthError(e);
      }
    }

    final exists = staff.any(
      (s) => s.active && s.email.toLowerCase() == cleanEmail,
    );
    if (!exists) {
      return 'Không tìm thấy tài khoản hoạt động với Gmail này.';
    }
    return null;
  }

  // ---------------------------------------------------------------------
  // Đăng nhập
  // ---------------------------------------------------------------------

  Future<String?> loginWithAuth(String identifier, String password) async {
    final clean = identifier.trim().toLowerCase();
    final member = _firstWhereOrNull(
      staff,
      (s) =>
          s.username.toLowerCase() == clean ||
          (s.email.isNotEmpty && s.email.toLowerCase() == clean),
    );
    if (member != null && !member.active) {
      return 'Tài khoản này đã bị khóa.';
    }

    final emailToAuth = clean.contains('@') ? clean : (member?.email ?? '');
    if (_hasFirebase && emailToAuth.isNotEmpty) {
      try {
        final credential =
            await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailToAuth,
          password: password,
        );
        final Staff loggedIn;
        if (member != null) {
          loggedIn = member.copyWith(password: password);
          final idx = staff.indexWhere((s) => s.id == member.id);
          if (idx >= 0) staff[idx] = loggedIn;
        } else {
          final fbUser = credential.user;
          final rawName = fbUser?.displayName?.trim() ?? '';
          loggedIn = Staff(
            id: fbUser?.uid ?? 'stf_${DateTime.now().millisecondsSinceEpoch}',
            name: rawName.isNotEmpty ? rawName : emailToAuth.split('@').first,
            username: emailToAuth.split('@').first,
            password: password,
            role: emailToAuth == 'thenhat7789@gmail.com'
                ? StaffRole.admin
                : StaffRole.technician,
            email: emailToAuth,
            active: true,
          );
          staff.add(loggedIn);
        }
        currentStaff = loggedIn;
        await _storage.write(_sessionKey, loggedIn.id);
        await _fsSet('staff', loggedIn.id, loggedIn.toJson());
        await _saveStaff();
        notifyListeners();
        return null;
      } on FirebaseAuthException catch (e) {
        // Cho phép đăng nhập demo cục bộ nếu tài khoản mẫu chưa tạo trên Firebase Auth
        if (member != null && member.password == password && member.active) {
          currentStaff = member;
          await _storage.write(_sessionKey, member.id);
          notifyListeners();
          return null;
        }
        return _firebaseAuthError(e);
      }
    }

    if (login(identifier, password)) return null;
    return 'Email/tên đăng nhập hoặc mật khẩu không đúng, hoặc tài khoản đã bị khóa.';
  }

  bool login(String username, String password) {
    final clean = username.trim().toLowerCase();
    final member = _firstWhereOrNull(
      staff,
      (s) =>
          (s.username.toLowerCase() == clean ||
              (s.email.isNotEmpty && s.email.toLowerCase() == clean)) &&
          s.password == password &&
          s.active,
    );
    if (member == null) return false;

    currentStaff = member;
    _storage.write(_sessionKey, member.id);
    notifyListeners();
    return true;
  }

  void logout() {
    currentStaff = null;
    _storage.delete(_sessionKey);
    if (_hasFirebase) {
      FirebaseAuth.instance.signOut();
    }
    notifyListeners();
  }

  String _firebaseAuthError(FirebaseAuthException e) => switch (e.code) {
        'invalid-email' => 'Địa chỉ Gmail không đúng định dạng.',
        'user-disabled' => 'Tài khoản này đã bị vô hiệu hóa.',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'Gmail hoặc mật khẩu không đúng.',
        'email-already-in-use' => 'Gmail này đã được đăng ký trước đó.',
        'weak-password' => 'Mật khẩu quá yếu (tối thiểu 6 ký tự).',
        'too-many-requests' =>
          'Bạn thao tác quá nhanh. Vui lòng thử lại sau ít phút.',
        _ => e.message ?? 'Không thể xác thực với Firebase (${e.code}).',
      };

  // ---------------------------------------------------------------------
  // Thống kê
  // ---------------------------------------------------------------------

  int orderCount([OrderStatus? status]) => status == null
      ? orders.length
      : orders.where((o) => o.status == status).length;

  int ticketCount([TicketStatus? status]) => status == null
      ? tickets.length
      : tickets.where((t) => t.status == status).length;

  int ordersCreatedOn(DateTime day) => orders
      .where((o) =>
          o.createdAt.year == day.year &&
          o.createdAt.month == day.month &&
          o.createdAt.day == day.day)
      .length;

  // ---------------------------------------------------------------------
  // Tiện ích nội bộ
  // ---------------------------------------------------------------------

  Future<void> resetDemoData() async {
    packages = [...seedPackages()];
    orders = [...seedOrders()];
    tickets = [...seedTickets()];
    staff = [...seedStaff()];
    _orderSeq = sequenceFromCodes(orders.map((o) => o.code));
    _ticketSeq = sequenceFromCodes(tickets.map((t) => t.code));
    if (_hasFirebase) {
      await _resetFirestoreCollections();
    }
    await _savePackages();
    await _saveOrders();
    await _saveTickets();
    await _saveStaff();
    await _storage.write(_orderSeqKey, '$_orderSeq');
    await _storage.write(_ticketSeqKey, '$_ticketSeq');
    notifyListeners();
  }

  // ---------------------------------------------------------------------
  // Đồng bộ Cloud Firestore
  // ---------------------------------------------------------------------

  Future<void> _loadAndSubscribeFirestore() async {
    try {
      final db = fs.FirebaseFirestore.instance;

      final pkgSnap = await db.collection('packages').get();
      if (pkgSnap.docs.isEmpty) {
        await _seedCollection('packages', {
          for (final p in seedPackages()) p.id: p.toJson(),
        });
      } else {
        packages = pkgSnap.docs
            .map((d) => PackageItem.fromJson(d.data()))
            .toList();
      }

      final ordSnap = await db.collection('orders').get();
      if (ordSnap.docs.isEmpty) {
        await _seedCollection('orders', {
          for (final o in seedOrders()) o.code: o.toJson(),
        });
      } else {
        orders = ordSnap.docs.map((d) => Order.fromJson(d.data())).toList();
      }

      final tktSnap = await db.collection('tickets').get();
      if (tktSnap.docs.isEmpty) {
        await _seedCollection('tickets', {
          for (final t in seedTickets()) t.code: t.toJson(),
        });
      } else {
        tickets = tktSnap.docs.map((d) => Ticket.fromJson(d.data())).toList();
      }

      final stfSnap = await db.collection('staff').get();
      if (stfSnap.docs.isEmpty) {
        await _seedCollection('staff', {
          for (final s in seedStaff()) s.id: s.toJson(),
        });
      } else {
        staff = stfSnap.docs.map((d) => Staff.fromJson(d.data())).toList();
      }

      _orderSeq = sequenceFromCodes(orders.map((o) => o.code));
      _ticketSeq = sequenceFromCodes(tickets.map((t) => t.code));
      final sessionId = _storage.read(_sessionKey);
      if (sessionId != null) {
        currentStaff = _firstWhereOrNull(staff, (s) => s.id == sessionId);
      }

      for (final sub in _fsSubs) {
        await sub.cancel();
      }
      _fsSubs.clear();

      _fsSubs.addAll([
        db.collection('packages').snapshots().listen((snap) {
          packages =
              snap.docs.map((d) => PackageItem.fromJson(d.data())).toList();
          _savePackages();
          notifyListeners();
        }),
        db.collection('orders').snapshots().listen((snap) {
          orders = snap.docs.map((d) => Order.fromJson(d.data())).toList();
          final maxSeq = sequenceFromCodes(orders.map((o) => o.code));
          if (maxSeq > _orderSeq) _orderSeq = maxSeq;
          _saveOrders();
          notifyListeners();
        }),
        db.collection('tickets').snapshots().listen((snap) {
          tickets = snap.docs.map((d) => Ticket.fromJson(d.data())).toList();
          final maxSeq = sequenceFromCodes(tickets.map((t) => t.code));
          if (maxSeq > _ticketSeq) _ticketSeq = maxSeq;
          _saveTickets();
          notifyListeners();
        }),
        db.collection('staff').snapshots().listen((snap) {
          staff = snap.docs.map((d) => Staff.fromJson(d.data())).toList();
          if (currentStaff != null) {
            currentStaff =
                _firstWhereOrNull(staff, (s) => s.id == currentStaff!.id);
          }
          _saveStaff();
          notifyListeners();
        }),
      ]);
    } catch (error) {
      debugPrint('Không thể đồng bộ Firestore: $error');
    }
  }

  Future<void> _seedCollection(
    String name,
    Map<String, Map<String, dynamic>> docs,
  ) async {
    final db = fs.FirebaseFirestore.instance;
    final batch = db.batch();
    for (final entry in docs.entries) {
      batch.set(db.collection(name).doc(entry.key), entry.value);
    }
    await batch.commit();
  }

  Future<void> _resetFirestoreCollections() async {
    try {
      final db = fs.FirebaseFirestore.instance;
      for (final name in ['packages', 'orders', 'tickets', 'staff']) {
        final existing = await db.collection(name).get();
        if (existing.docs.isNotEmpty) {
          final batch = db.batch();
          for (final doc in existing.docs) {
            batch.delete(doc.reference);
          }
          await batch.commit();
        }
      }
      await _seedCollection('packages', {
        for (final p in packages) p.id: p.toJson(),
      });
      await _seedCollection('orders', {
        for (final o in orders) o.code: o.toJson(),
      });
      await _seedCollection('tickets', {
        for (final t in tickets) t.code: t.toJson(),
      });
      await _seedCollection('staff', {
        for (final s in staff) s.id: s.toJson(),
      });
    } catch (error) {
      debugPrint('Lỗi khôi phục dữ liệu Firestore: $error');
    }
  }

  Future<void> _fsSet(
    String collection,
    String docId,
    Map<String, dynamic> data,
  ) async {
    if (!_hasFirebase) return;
    try {
      await fs.FirebaseFirestore.instance
          .collection(collection)
          .doc(docId)
          .set(data);
    } catch (error) {
      debugPrint('Lỗi ghi Firestore $collection/$docId: $error');
    }
  }

  Future<void> _fsDelete(String collection, String docId) async {
    if (!_hasFirebase) return;
    try {
      await fs.FirebaseFirestore.instance
          .collection(collection)
          .doc(docId)
          .delete();
    } catch (error) {
      debugPrint('Lỗi xóa Firestore $collection/$docId: $error');
    }
  }

  List<T>? _readList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = _storage.read(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return null;
      return decoded
          .map((e) => fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (error) {
      debugPrint('Không đọc được dữ liệu $key: $error');
      return null;
    }
  }

  Future<void> _savePackages() => _storage.write(
      _packagesKey, jsonEncode(packages.map((e) => e.toJson()).toList()));

  Future<void> _saveOrders() => _storage.write(
      _ordersKey, jsonEncode(orders.map((e) => e.toJson()).toList()));

  Future<void> _saveTickets() => _storage.write(
      _ticketsKey, jsonEncode(tickets.map((e) => e.toJson()).toList()));

  Future<void> _saveStaff() =>
      _storage.write(_staffKey, jsonEncode(staff.map((e) => e.toJson()).toList()));
}

T? _firstWhereOrNull<T>(Iterable<T> items, bool Function(T) test) {
  for (final item in items) {
    if (test(item)) return item;
  }
  return null;
}
