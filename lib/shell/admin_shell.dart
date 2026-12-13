import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_info.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../pages/admin/accounts_page.dart';
import '../widgets/ui.dart';

class _AdminNav {
  const _AdminNav(
    this.label,
    this.path,
    this.icon, {
    this.adminOnly = false,
  });

  final String label;
  final String path;
  final IconData icon;
  final bool adminOnly;
}

const List<_AdminNav> _adminNavEntries = [
  _AdminNav('Tổng quan', '/admin', Icons.dashboard_rounded),
  _AdminNav('Đơn đăng ký', '/admin/don', Icons.assignment_rounded),
  _AdminNav('Báo hỏng', '/admin/bao-hong', Icons.build_circle_outlined),
  _AdminNav(
    'Gói cước',
    '/admin/goi-cuoc',
    Icons.inventory_2_rounded,
    adminOnly: true,
  ),
  _AdminNav(
    'Tài khoản',
    '/admin/tai-khoan',
    Icons.manage_accounts_rounded,
    adminOnly: true,
  ),
];

class AdminShell extends StatelessWidget {
  const AdminShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  bool _isActive(String path) {
    if (path == '/admin') return location == '/admin';
    return location == path || location.startsWith('$path/');
  }

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);
    final store = context.watch<Store>();

    void go(String path) {
      if (compact) Navigator.of(context).pop();
      context.go(path);
    }

    void logout() {
      store.logout();
      context.go('/admin/login');
    }

    final sidebar = _Sidebar(
      location: location,
      isActive: _isActive,
      onNavigate: go,
      onChangePassword: () => showChangeOwnPasswordDialog(context),
      onLogout: logout,
      member: store.currentStaff,
    );

    return Scaffold(
      backgroundColor: BrandColor.background,
      appBar: compact
          ? AppBar(
              title: const Text('Quản trị nội bộ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              actions: [
                IconButton(
                  tooltip: 'Đổi mật khẩu',
                  onPressed: () => showChangeOwnPasswordDialog(context),
                  icon: const Icon(Icons.key_rounded),
                ),
                IconButton(
                  tooltip: 'Đăng xuất',
                  onPressed: logout,
                  icon: const Icon(Icons.logout_rounded),
                ),
                const SizedBox(width: 4),
              ],
            )
          : null,
      drawer: compact ? Drawer(child: SafeArea(child: sidebar)) : null,
      body: Row(
        children: [
          if (!compact) SizedBox(width: 256, child: sidebar),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.location,
    required this.isActive,
    required this.onNavigate,
    required this.onChangePassword,
    required this.onLogout,
    required this.member,
  });

  final String location;
  final bool Function(String) isActive;
  final void Function(String) onNavigate;
  final VoidCallback onChangePassword;
  final VoidCallback onLogout;
  final Staff? member;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: BrandColor.blueDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: BrandMark(
              onDark: true,
              onTap: () => onNavigate('/admin'),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'BẢNG ĐIỀU KHIỂN NỘI BỘ',
              style: TextStyle(
                color: Colors.white38,
                fontSize: 10,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              children: [
                for (final entry in _adminNavEntries)
                  if (!entry.adminOnly || (member?.isAdmin ?? false))
                    _item(entry, active: isActive(entry.path)),
                const SizedBox(height: 8),
                Divider(color: Colors.white.withValues(alpha: 0.12), height: 24),
                _link(
                  context,
                  icon: Icons.public_rounded,
                  label: 'Xem trang khách hàng',
                  onTap: () => context.go('/'),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.16),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: BrandColor.orange,
                      child: Text(
                        (member?.name.trim().isNotEmpty ?? false)
                            ? member!.name.trim().substring(0, 1).toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member?.name ?? 'Chưa đăng nhập',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            member?.role.label ?? '',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Đổi mật khẩu',
                      onPressed: onChangePassword,
                      icon: const Icon(Icons.key_rounded,
                          color: Colors.white70, size: 19),
                    ),
                    IconButton(
                      tooltip: 'Đăng xuất',
                      onPressed: onLogout,
                      icon: const Icon(Icons.logout_rounded,
                          color: Colors.white70, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(_AdminNav entry, {required bool active}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: active ? Colors.white.withValues(alpha: 0.13) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => onNavigate(entry.path),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(entry.icon,
                    size: 19,
                    color: active ? Colors.white : Colors.white60),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    entry.label,
                    style: TextStyle(
                      color: active ? Colors.white : Colors.white70,
                      fontSize: 14,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (active)
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: BrandColor.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _link(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Icon(icon, size: 18, color: Colors.white54),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Khung nội dung chung cho các trang quản trị.
class AdminBody extends StatelessWidget {
  const AdminBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isCompact(context) ? 16 : 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1320),
          child: child,
        ),
      ),
    );
  }
}
