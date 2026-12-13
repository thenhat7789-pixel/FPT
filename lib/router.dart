import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/app_info.dart';
import 'data/store.dart';
import 'pages/admin/accounts_page.dart';
import 'pages/admin/dashboard_page.dart';
import 'pages/admin/login_page.dart';
import 'pages/admin/order_detail_page.dart';
import 'pages/admin/orders_page.dart';
import 'pages/admin/packages_page.dart';
import 'pages/admin/tickets_page.dart';
import 'pages/contact_page.dart';
import 'pages/home_page.dart';
import 'pages/lookup_page.dart';
import 'pages/packages_page.dart';
import 'pages/register_page.dart';
import 'pages/register_success_page.dart';
import 'pages/support_page.dart';
import 'shell/admin_shell.dart';
import 'shell/public_shell.dart';
import 'widgets/ui.dart';

GoRouter buildRouter(Store store) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: store,
    redirect: (context, state) {
      final path = state.uri.path;
      final inAdminArea = path == '/admin' || path.startsWith('/admin/');
      final isLogin = path == '/admin/login';

      if (inAdminArea && !isLogin && !store.isLoggedIn) {
        return '/admin/login';
      }
      if (isLogin && store.isLoggedIn) {
        return '/admin';
      }
      if (store.isLoggedIn &&
          !store.isAdmin &&
          (path.startsWith('/admin/tai-khoan') ||
              path.startsWith('/admin/goi-cuoc'))) {
        return '/admin';
      }
      return null;
    },
    routes: [
      ShellRoute(
        builder: (context, state, child) => PublicShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/goi-cuoc',
            builder: (context, state) => const PackagesPage(),
          ),
          GoRoute(
            path: '/dang-ky',
            builder: (context, state) => const RegisterPage(),
          ),
          GoRoute(
            path: '/dang-ky/thanh-cong/:code',
            builder: (context, state) =>
                RegisterSuccessPage(code: state.pathParameters['code'] ?? ''),
          ),
          GoRoute(
            path: '/tra-cuu',
            builder: (context, state) => const LookupPage(),
          ),
          GoRoute(
            path: '/bao-hong',
            builder: (context, state) => const SupportPage(),
          ),
          GoRoute(
            path: '/lien-he',
            builder: (context, state) => const ContactPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/admin/login',
        builder: (context, state) => const AdminLoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(
          location: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/admin',
            builder: (context, state) => const AdminDashboardPage(),
          ),
          GoRoute(
            path: '/admin/don',
            builder: (context, state) => const AdminOrdersPage(),
          ),
          GoRoute(
            path: '/admin/don/:code',
            builder: (context, state) =>
                AdminOrderDetailPage(code: state.pathParameters['code'] ?? ''),
          ),
          GoRoute(
            path: '/admin/bao-hong',
            builder: (context, state) => const AdminTicketsPage(),
          ),
          GoRoute(
            path: '/admin/goi-cuoc',
            builder: (context, state) => const AdminPackagesPage(),
          ),
          GoRoute(
            path: '/admin/tai-khoan',
            builder: (context, state) => const AdminAccountsPage(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const _NotFoundPage(),
  );
}

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ContentBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.explore_off_rounded,
                  size: 64, color: BrandColor.muted),
              const SizedBox(height: 16),
              const Text(
                'Không tìm thấy trang',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Đường dẫn không tồn tại hoặc đã được thay đổi.',
                style: TextStyle(color: BrandColor.muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Về trang chủ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
