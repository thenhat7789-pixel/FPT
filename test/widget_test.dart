import 'package:flutter_test/flutter_test.dart';

import 'package:fpt_tuyhoa/core/formatters.dart';
import 'package:fpt_tuyhoa/core/validators.dart';
import 'package:fpt_tuyhoa/data/models.dart';
import 'package:fpt_tuyhoa/data/storage.dart';
import 'package:fpt_tuyhoa/data/store.dart';

void main() {
  group('Định dạng', () {
    test('formatVnd thêm dấu chấm phân cách nghìn', () {
      expect(formatVnd(195000), '195.000đ');
      expect(formatVnd(7386000), '7.386.000đ');
      expect(formatVnd(0), '0đ');
    });

    test('formatDate / formatDateTime dùng định dạng Việt Nam', () {
      final date = DateTime(2026, 12, 5, 9, 7);
      expect(formatDate(date), '05/12/2026');
      expect(formatDateTime(date), '05/12/2026 · 09:07');
      expect(formatWeekday(date), 'Thứ 7');
    });

    test('buildCode sinh mã đúng định dạng', () {
      final code = buildCode(
        prefix: 'LH',
        time: DateTime(2026, 12, 5),
        sequence: 7,
      );
      expect(code, 'LH-2612-0007');

      final ticketCode = buildCode(
        prefix: 'BH',
        time: DateTime(2026, 1, 20),
        sequence: 1234,
      );
      expect(ticketCode, 'BH-2601-1234');
    });

    test('sequenceFromCodes lấy số thứ tự lớn nhất', () {
      expect(
        sequenceFromCodes(['LH-2612-0001', 'LH-2612-0015', 'LH-2612-0007']),
        15,
      );
      expect(sequenceFromCodes([]), 0);
    });

    test('formatCoords và link Google Maps đúng định dạng', () {
      expect(formatCoords(13.09125, 109.31978), '13.09125, 109.31978');
      expect(
        googleMapsPointUrl(13.09125, 109.31978),
        'https://www.google.com/maps/search/?api=1&query=13.09125,109.31978',
      );
      expect(
        googleMapsDirectionsUrl(13.09125, 109.31978),
        'https://www.google.com/maps/dir/?api=1&destination=13.09125,109.31978',
      );
    });

    test('firstAddressLine lấy số nhà và tên đường', () {
      expect(
        firstAddressLine('25 Trần Phú, Phường Tuy Hòa, Đắk Lắk'),
        '25 Trần Phú',
      );
      expect(firstAddressLine('  12 Lê Lợi  '), '12 Lê Lợi');
      expect(firstAddressLine(''), '');
    });
  });

  group('Kiểm tra dữ liệu nhập', () {
    test('normalizePhone chuẩn hoá đầu số 84 và ký tự lạ', () {
      expect(normalizePhone('0975 275 573'), '0975275573');
      expect(normalizePhone('84975275573'), '0975275573');
      expect(normalizePhone('(09) 752.755.73'), '0975275573');
    });

    test('phoneLast4 trả về 4 số cuối', () {
      expect(phoneLast4('0912345678'), '5678');
      expect(phoneLast4('0975275573'), '5573');
    });

    test('validatePhone chỉ nhận số 10 chữ số bắt đầu bằng 0', () {
      expect(validatePhone('0912345678'), isNull);
      expect(validatePhone('091234567'), isNotNull);
      expect(validatePhone('1912345678'), isNotNull);
      expect(validatePhone(''), isNotNull);
    });

    test('validateName yêu cầu họ và tên đầy đủ', () {
      expect(validateName('Nguyễn Văn Bình'), isNull);
      expect(validateName('Bình'), isNotNull);
      expect(validateName('   '), isNotNull);
    });

    test('validateAddress và validateDescription kiểm tra độ dài', () {
      expect(validateAddress('25 Trần Phú, Phường Tuy Hòa'), isNull);
      expect(validateAddress('123'), isNotNull);
      expect(
        validateDescription('Mất mạng từ tối qua, modem nhấp nháy đèn đỏ'),
        isNull,
      );
      expect(validateDescription('Lỗi'), isNotNull);
    });

    test('validateLookupCode kiểm tra tiền tố mã', () {
      expect(validateLookupCode('LH-2612-0001', prefix: 'LH'), isNull);
      expect(validateLookupCode('BH-2612-0001', prefix: 'LH'), isNotNull);
      expect(validateLookupCode('', prefix: 'BH'), isNotNull);
    });

    test('validatePhoneLast4 yêu cầu đúng 4 số', () {
      expect(validatePhoneLast4('5678'), isNull);
      expect(validatePhoneLast4('567'), isNotNull);
      expect(validatePhoneLast4(''), isNotNull);
    });
  });

  group('Store', () {
    late Store store;

    setUp(() async {
      store = Store(MemoryStorage());
      await store.load();
    });

    test('tải dữ liệu mẫu và sẵn sàng', () {
      expect(store.isReady, isTrue);
      expect(store.packages, isNotEmpty);
      expect(store.orders, isNotEmpty);
      expect(store.tickets, isNotEmpty);
      expect(store.staff.length, 1);
      expect(store.staff.first.isAdmin, isTrue);
      expect(store.isLoggedIn, isFalse);
    });

    test('createOrder sinh mã, lưu dữ liệu và tra cứu được', () async {
      final package = store.activePackages.first;
      final appointment = DateTime.now().add(const Duration(days: 2));

      final order = await store.createOrder(
        package: package,
        customerName: '  Nguyễn Văn Bình ',
        phone: '0912 345 678',
        address: '25 Trần Phú',
        ward: 'Phường Tuy Hòa',
        appointmentDate: appointment,
        slot: 'Sáng (8:00 – 12:00)',
        note: 'Gọi trước 15 phút',
      );

      expect(order.code, startsWith('LH-'));
      expect(order.customerName, 'Nguyễn Văn Bình');
      expect(order.phone, '0912345678');
      expect(order.status, OrderStatus.moi);
      expect(order.timeline, hasLength(1));
      expect(order.price, package.price);
      expect(store.orderByCode(order.code), isNotNull);

      final found = store.lookupOrder(order.code, '5678');
      expect(found, isNotNull);
      expect(found!.code, order.code);

      expect(store.lookupOrder(order.code, '0000'), isNull);
      expect(store.lookupOrder('LH-0000-0000', '5678'), isNull);
    });

    test('mã đơn mới không trùng mã cũ', () async {
      final package = store.activePackages.first;
      final first = await store.createOrder(
        package: package,
        customerName: 'Trần Thị Hoa',
        phone: '0938123456',
        address: '12 Lê Lợi',
        ward: 'Phường 5',
        appointmentDate: DateTime.now(),
        slot: 'Chiều (13:30 – 17:30)',
      );
      final second = await store.createOrder(
        package: package,
        customerName: 'Lê Quốc Cường',
        phone: '0977456123',
        address: '88 Nguyễn Huệ',
        ward: 'Phường 7',
        appointmentDate: DateTime.now(),
        slot: 'Tối (18:00 – 20:00)',
      );

      expect(first.code, isNot(equals(second.code)));
    });

    test('cập nhật trạng thái ghi thêm lịch sử xử lý', () async {
      final order = store.ordersSorted.first;
      final before = order.timeline.length;

      await store.updateOrderStatus(
        order.code,
        OrderStatus.daHen,
        note: 'Hẹn lắp chiều mai',
      );

      final updated = store.orderByCode(order.code)!;
      expect(updated.status, OrderStatus.daHen);
      expect(updated.timeline.length, before + 1);
      expect(updated.timeline.last.label, OrderStatus.daHen.label);
      expect(updated.timeline.last.note, 'Hẹn lắp chiều mai');
    });

    test('phân công kỹ thuật viên cập nhật đơn và lịch sử', () async {
      await store.registerStaffAccount(
        name: 'Trần Minh Khoa',
        username: 'ktv01',
        email: 'ktv01@gmail.com',
        password: '123456',
      );
      final order = store.orders.first;
      final technician = store.technicians.first;

      await store.assignOrder(order.code, technician.id);

      final updated = store.orderByCode(order.code)!;
      expect(updated.assignedTo, technician.id);
      expect(updated.timeline.last.label, 'Phân công kỹ thuật viên');
      expect(store.staffName(technician.id), technician.name);
    });

    test('createTicket và lookupTicket theo 4 số cuối', () async {
      final ticket = await store.createTicket(
        customerName: 'Võ Thị Lan',
        phone: '0945111222',
        address: '31 Nguyễn Trãi, Phường 4',
        category: TicketCategory.matMang,
        description: 'Mất kết nối internet từ 20h tối qua, đèn PON nhấp nháy đỏ.',
      );

      expect(ticket.code, startsWith('BH-'));
      expect(ticket.status, TicketStatus.moi);
      expect(store.lookupTicket(ticket.code, '1222'), isNotNull);
      expect(store.lookupTicket(ticket.code, '9999'), isNull);

      await store.updateTicketStatus(
        ticket.code,
        TicketStatus.dangXuLy,
        note: 'Đã phân công kỹ thuật viên',
      );
      expect(store.ticketByCode(ticket.code)!.status, TicketStatus.dangXuLy);
    });

    test('lưu tọa độ khi tạo đơn và phiếu, giữ được sau JSON', () async {
      final package = store.activePackages.first;
      final order = await store.createOrder(
        package: package,
        customerName: 'Phạm Thị Mai',
        phone: '0905123789',
        address: '5 Bạch Đằng',
        ward: 'Phường Phú Đông',
        appointmentDate: DateTime.now(),
        slot: 'Sáng (8:00 – 12:00)',
        latitude: 13.09125,
        longitude: 109.31978,
      );

      expect(order.hasLocation, isTrue);
      final orderJson = Order.fromJson(order.toJson());
      expect(orderJson.latitude, order.latitude);
      expect(orderJson.longitude, order.longitude);
      expect(orderJson.hasLocation, isTrue);

      final ticket = await store.createTicket(
        customerName: 'Nguyễn Hữu Tài',
        phone: '0932333444',
        address: '77 Lý Thường Kiệt, Phường 6',
        category: TicketCategory.truyenHinh,
        description: 'FPT TV báo không có tín hiệu từ sáng nay.',
        latitude: 13.08805,
        longitude: 109.32341,
      );

      final ticketJson = Ticket.fromJson(ticket.toJson());
      expect(ticketJson.hasLocation, isTrue);
      expect(ticketJson.latitude, 13.08805);
      expect(ticketJson.longitude, 109.32341);

      final noLocation = Order.fromJson({
        'code': 'LH-2612-9999',
        'customerName': 'Khách không ghim vị trí',
        'phone': '0900000000',
        'address': '1 Trần Phú',
        'ward': 'Phường Tuy Hòa',
        'appointmentDate': DateTime.now().toIso8601String(),
        'createdAt': DateTime.now().toIso8601String(),
      });
      expect(noLocation.hasLocation, isFalse);
    });

    test('đăng nhập đúng/sai và đăng xuất', () async {
      expect(store.login('admin', 'sai-mat-khau'), isFalse);
      expect(store.login('admin', '123456'), isTrue);
      expect(store.isLoggedIn, isTrue);
      expect(store.isAdmin, isTrue);

      store.logout();
      expect(store.isLoggedIn, isFalse);
    });

    test('quản lý gói cước: thêm, ẩn và xoá', () async {
      final package = PackageItem(
        id: 'goi-test',
        name: 'Gói kiểm thử',
        type: PackageType.internet,
        price: 199000,
        speed: '300 Mbps',
      );

      await store.upsertPackage(package);
      expect(store.packageById('goi-test'), isNotNull);

      await store.togglePackageActive('goi-test');
      expect(store.packageById('goi-test')!.active, isFalse);

      await store.deletePackage('goi-test');
      expect(store.packageById('goi-test'), isNull);
    });

    test('resetDemoData trả dữ liệu về trạng thái mẫu', () async {
      final package = store.activePackages.first;
      await store.createOrder(
        package: package,
        customerName: 'Nguyễn Văn Bình',
        phone: '0912345678',
        address: '25 Trần Phú',
        ward: 'Phường Tuy Hòa',
        appointmentDate: DateTime.now(),
        slot: 'Sáng (8:00 – 12:00)',
      );
      final total = store.orders.length;

      await store.resetDemoData();
      expect(store.orders.length, lessThan(total));
      expect(store.orders.length, 5);
    });
  });
}
