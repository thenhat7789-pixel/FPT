import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/app_info.dart';
import '../core/links.dart';
import '../widgets/ui.dart';

class _NavEntry {
  const _NavEntry(this.label, this.path);

  final String label;
  final String path;
}

const List<_NavEntry> _navEntries = [
  _NavEntry('Trang chủ', '/'),
  _NavEntry('Gói cước', '/goi-cuoc'),
  _NavEntry('Đăng ký', '/dang-ky'),
  _NavEntry('Tra cứu', '/tra-cuu'),
  _NavEntry('Hỗ trợ', '/bao-hong'),
];

class PublicShell extends StatelessWidget {
  const PublicShell({
    super.key,
    required this.location,
    required this.child,
  });

  final String location;
  final Widget child;

  bool _isActive(String path) {
    if (path == '/') return location == '/';
    return location == path || location.startsWith('$path/');
  }

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);

    return Scaffold(
      backgroundColor: BrandColor.background,
      appBar: compact
          ? AppBar(
              titleSpacing: 8,
              title: BrandMark(onTap: () => context.go('/')),
              actions: [
                IconButton(
                  tooltip: 'Gọi hotline',
                  onPressed: () => openExternal('tel:${AppInfo.hotlineDial}'),
                  icon: const Icon(Icons.call_rounded, color: BrandColor.blue),
                ),
                const SizedBox(width: 4),
              ],
            )
          : null,
      drawer: compact
          ? Drawer(
              child: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: BrandMark(onTap: () {
                        Navigator.of(context).pop();
                        context.go('/');
                      }),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        children: [
                          for (final entry in _navEntries)
                            ListTile(
                              leading: Icon(
                                _iconFor(entry.path),
                                color: _isActive(entry.path)
                                    ? BrandColor.blue
                                    : BrandColor.muted,
                              ),
                              title: Text(
                                entry.label,
                                style: TextStyle(
                                  fontWeight: _isActive(entry.path)
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: _isActive(entry.path)
                                      ? BrandColor.blue
                                      : BrandColor.ink,
                                ),
                              ),
                              onTap: () {
                                Navigator.of(context).pop();
                                context.go(entry.path);
                              },
                            ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(Icons.call_rounded,
                                color: BrandColor.orange),
                            title: const Text('Hotline ${AppInfo.hotline}'),
                            subtitle: const Text('Hỗ trợ 24/7'),
                            onTap: () =>
                                openExternal('tel:${AppInfo.hotlineDial}'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.place_rounded),
                            title: const Text('Liên hệ & bản đồ'),
                            onTap: () {
                              Navigator.of(context).pop();
                              context.go('/lien-he');
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.lock_outline_rounded),
                            title: const Text('Quản trị nội bộ'),
                            onTap: () {
                              Navigator.of(context).pop();
                              context.go('/admin/login');
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      body: Column(
        children: [
          if (!compact) _TopBar(location: location),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  child,
                  const AppFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String path) {
    switch (path) {
      case '/':
        return Icons.home_rounded;
      case '/goi-cuoc':
        return Icons.grid_view_rounded;
      case '/dang-ky':
        return Icons.app_registration_rounded;
      case '/tra-cuu':
        return Icons.search_rounded;
      case '/bao-hong':
        return Icons.build_circle_outlined;
      default:
        return Icons.circle_outlined;
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.location});

  final String location;

  bool _isActive(String path) {
    if (path == '/') return location == '/';
    return location == path || location.startsWith('$path/');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: BrandColor.border)),
      ),
      child: ContentBox(
        child: SizedBox(
          height: 72,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final showHotline = constraints.maxWidth > 980;
              return Row(
                children: [
                  BrandMark(onTap: () => context.go('/')),
                  const SizedBox(width: 26),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final entry in _navEntries)
                            Padding(
                              padding: const EdgeInsets.only(right: 2),
                              child: TextButton(
                                onPressed: () => context.go(entry.path),
                                style: TextButton.styleFrom(
                                  foregroundColor: _isActive(entry.path)
                                      ? BrandColor.blue
                                      : BrandColor.muted,
                                  textStyle: TextStyle(
                                    fontSize: 14,
                                    fontWeight: _isActive(entry.path)
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 10),
                                ),
                                child: Text(entry.label),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (showHotline) ...[
                    InkWell(
                      onTap: () =>
                          openExternal('tel:${AppInfo.hotlineDial}'),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: BrandColor.orangeSoft,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: const Icon(Icons.call_rounded,
                                  size: 18, color: BrandColor.orange),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Hotline 24/7',
                                  style: TextStyle(
                                      fontSize: 11, color: BrandColor.muted),
                                ),
                                Text(
                                  AppInfo.hotline,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: BrandColor.ink,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  FilledButton(
                    onPressed: () => context.go('/dang-ky'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                    child: const Text('Đăng ký ngay'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
