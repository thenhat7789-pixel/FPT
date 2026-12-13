import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:fpt_tuyhoa/data/storage.dart';
import 'package:fpt_tuyhoa/data/store.dart';
import 'package:fpt_tuyhoa/main.dart';
import 'package:fpt_tuyhoa/router.dart';

Future<(Store, GoRouter)> pumpApp(
  WidgetTester tester, {
  Size size = const Size(1280, 900),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final store = Store(MemoryStorage());
  await store.load();
  final router = buildRouter(store);
  addTearDown(router.dispose);

  await tester.pumpWidget(FptApp(store: store, router: router));
  await tester.pumpAndSettle();
  return (store, router);
}

void main() {
  testWidgets('các trang công khai hiển thị được trên desktop', (tester) async {
    final (store, router) = await pumpApp(tester);

    expect(find.textContaining('Lắp Internet FPT'), findsOneWidget);

    router.go('/goi-cuoc');
    await tester.pumpAndSettle();
    expect(find.text('Gói cước FPT tại Tuy Hòa'), findsOneWidget);

    router.go('/dang-ky');
    await tester.pumpAndSettle();
    expect(find.text('Đăng ký dịch vụ trong 2 phút'), findsOneWidget);

    router.go('/tra-cuu');
    await tester.pumpAndSettle();
    expect(
      find.text('Theo dõi đơn hàng và phiếu báo hỏng'),
      findsOneWidget,
    );

    router.go('/bao-hong');
    await tester.pumpAndSettle();
    expect(find.text('Gửi yêu cầu kỹ thuật trong 1 phút'), findsOneWidget);

    router.go('/lien-he');
    await tester.pumpAndSettle();
    expect(find.text('Những điều khách hàng hay hỏi'), findsOneWidget);
  });

  testWidgets('đăng nhập và xem các trang quản trị', (tester) async {
    final (store, router) = await pumpApp(tester);

    router.go('/admin');
    await tester.pumpAndSettle();
    expect(find.text('Đăng nhập quản trị'), findsOneWidget);

    expect(store.login('admin', '123456'), isTrue);
    router.go('/admin');
    await tester.pumpAndSettle();
    expect(find.text('Xin chào, Nguyễn Văn An'), findsOneWidget);

    router.go('/admin/don');
    await tester.pumpAndSettle();
    expect(find.text('Quản lý đơn lắp đặt'), findsOneWidget);

    final code = store.ordersSorted.first.code;
    router.go('/admin/don/$code');
    await tester.pumpAndSettle();
    expect(find.text('Cập nhật xử lý'), findsOneWidget);
    expect(find.text(code), findsWidgets);
    expect(find.text('Vị trí lắp đặt đã ghim'), findsOneWidget);
    expect(find.text('13.09125, 109.31978'), findsOneWidget);
    expect(find.text('Dẫn đường'), findsOneWidget);

    router.go('/admin/bao-hong');
    await tester.pumpAndSettle();
    expect(find.text('Xử lý phiếu sự cố'), findsOneWidget);

    await tester.tap(find.text('Xử lý phiếu').first);
    await tester.pumpAndSettle();
    expect(find.text('Vị trí sự cố đã ghim'), findsOneWidget);
    expect(find.text('13.09634, 109.31107'), findsOneWidget);

    router.go('/admin/goi-cuoc');
    await tester.pumpAndSettle();
    expect(find.text('Quản lý bảng giá'), findsOneWidget);
  });

  testWidgets('giao diện mobile không tràn bố cục', (tester) async {
    final (store, router) =
        await pumpApp(tester, size: const Size(390, 844));

    expect(find.textContaining('Lắp Internet FPT'), findsOneWidget);

    router.go('/bao-hong');
    await tester.pumpAndSettle();
    expect(find.text('Gửi yêu cầu kỹ thuật trong 1 phút'), findsOneWidget);

    expect(store.login('admin', '123456'), isTrue);
    router.go('/admin/don');
    await tester.pumpAndSettle();
    expect(find.text('Quản lý đơn lắp đặt'), findsOneWidget);

    router.go('/admin/goi-cuoc');
    await tester.pumpAndSettle();
    expect(find.text('Quản lý bảng giá'), findsOneWidget);
  });

  testWidgets('quản lý tài khoản, phân quyền và đổi mật khẩu', (tester) async {
    final (store, router) = await pumpApp(tester);

    // Kỹ thuật viên không vào được trang tài khoản và gói cước
    final tech = store.staff.firstWhere((s) => !s.isAdmin);
    expect(store.login(tech.username, tech.password), isTrue);

    router.go('/admin/tai-khoan');
    await tester.pumpAndSettle();
    expect(find.text('Quản lý tài khoản'), findsNothing);
    expect(find.textContaining('Xin chào'), findsOneWidget);

    router.go('/admin/goi-cuoc');
    await tester.pumpAndSettle();
    expect(find.text('Quản lý bảng giá'), findsNothing);

    store.logout();

    // Quản trị viên vào trang tài khoản, thêm nhân sự và đổi mật khẩu
    expect(store.login('admin', '123456'), isTrue);
    router.go('/admin/tai-khoan');
    await tester.pumpAndSettle();
    expect(find.text('Quản lý tài khoản'), findsOneWidget);

    await tester.tap(find.text('Thêm tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('Thêm tài khoản mới'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Họ và tên *'),
      'Phạm Quốc Bảo',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tên đăng nhập *'),
      'baopq',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mật khẩu khởi tạo *'),
      '654321',
    );
    await tester.tap(find.text('Tạo tài khoản'));
    await tester.pumpAndSettle();

    expect(find.text('Phạm Quốc Bảo'), findsOneWidget);
    expect(find.text('@baopq'), findsOneWidget);

    // Đổi mật khẩu tài khoản mới và đăng nhập lại bằng mật khẩu mới
    final created = store.staff.firstWhere((s) => s.username == 'baopq');
    await store.resetStaffPassword(created.id, '999999');
    store.logout();
    expect(store.login('baopq', '999999'), isTrue);
    expect(await store.changeOwnPassword('wrong', '111111'), isFalse);
    expect(await store.changeOwnPassword('999999', '111111'), isTrue);
    store.logout();
    expect(store.login('baopq', '111111'), isTrue);
    store.logout();

    // Quên mật khẩu trên trang đăng nhập
    router.go('/admin/login');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quên mật khẩu?'));
    await tester.pumpAndSettle();
    expect(find.text('Quên mật khẩu'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tên đăng nhập *'),
      'ktv01',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Số điện thoại đã đăng ký *'),
      '0912345678',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mật khẩu mới *'),
      '777888',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Xác nhận mật khẩu mới *'),
      '777888',
    );
    await tester.tap(find.text('Đặt lại mật khẩu'));
    await tester.pumpAndSettle();

    expect(store.login('ktv01', '777888'), isTrue);
  });
}
