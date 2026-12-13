import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import '../../shell/admin_shell.dart';
import '../../widgets/ui.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final compact = isCompact(context);

    final processing = store.orders
        .where((o) =>
            o.status == OrderStatus.daLienHe ||
            o.status == OrderStatus.daHen ||
            o.status == OrderStatus.dangLap)
        .length;
    final unassigned = store.orders
        .where((o) => !o.status.isFinished && o.assignedTo == null)
        .length;
    final openTickets =
        store.ticketCount(TicketStatus.moi) +
            store.ticketCount(TicketStatus.dangXuLy);

    final stats = [
      (
        Icons.assignment_rounded,
        'Đơn mới chờ xử lý',
        '${store.orderCount(OrderStatus.moi)}',
        'Trong tổng ${store.orderCount()} đơn',
        BrandColor.blue,
        '/admin/don',
      ),
      (
        Icons.engineering_rounded,
        'Đơn đang triển khai',
        '$processing',
        '$unassigned đơn chưa phân công',
        BrandColor.orange,
        '/admin/don',
      ),
      (
        Icons.task_alt_rounded,
        'Đơn đã hoàn thành',
        '${store.orderCount(OrderStatus.hoanThanh)}',
        'Trong tháng này',
        BrandColor.success,
        '/admin/don',
      ),
      (
        Icons.build_circle_outlined,
        'Phiếu báo hỏng đang mở',
        '$openTickets',
        '${store.ticketCount()} phiếu tổng cộng',
        BrandColor.purple,
        '/admin/bao-hong',
      ),
    ];

    return AdminBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            onReset: () => _confirmReset(context),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1120
                  ? 4
                  : constraints.maxWidth >= 700
                      ? 2
                      : 1;
              final width =
                  (constraints.maxWidth - 14 * (columns - 1)) / columns;
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final stat in stats)
                    SizedBox(
                      width: width,
                      child: StatCard(
                        icon: stat.$1,
                        label: stat.$2,
                        value: stat.$3,
                        footnote: stat.$4,
                        color: stat.$5,
                        onTap: () => context.go(stat.$6),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          if (compact)
            Column(
              children: [
                _ChartCard(store: store),
                const SizedBox(height: 16),
                _RecentOrders(store: store),
                const SizedBox(height: 16),
                _RecentTickets(store: store),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: _ChartCard(store: store)),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: _RecentTickets(store: store)),
              ],
            ),
          const SizedBox(height: 16),
          _RecentOrders(store: store),
          const SizedBox(height: 16),
          _QuickActions(),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Khôi phục dữ liệu demo?'),
        content: const Text(
          'Toàn bộ đơn, phiếu báo hỏng và gói cước sẽ trở về dữ liệu mẫu ban đầu. '
          'Thao tác này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Khôi phục'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await context.read<Store>().resetDemoData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã khôi phục dữ liệu demo.')),
    );
  }
}

// ---------------------------------------------------------------------------
// Đầu trang
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final member = context.watch<Store>().currentStaff;
    final greeting = member == null ? 'Xin chào' : 'Xin chào, ${member.name}';

    return SectionHeading(
      eyebrow: 'Tổng quan',
      title: greeting,
      subtitle:
          'Cập nhật nhanh tình hình đơn đăng ký và phiếu báo hỏng của FPT Tuy Hòa. '
          '${formatWeekday(DateTime.now())}, ${formatDate(DateTime.now())}.',
      trailing: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt_rounded, size: 18),
            label: const Text('Khôi phục dữ liệu demo'),
          ),
          FilledButton.icon(
            onPressed: () => context.go('/admin/don'),
            icon: const Icon(Icons.assignment_rounded, size: 18),
            label: const Text('Xử lý đơn'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Biểu đồ 7 ngày
// ---------------------------------------------------------------------------

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = List<DateTime>.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - i)),
    );
    final values = [for (final day in days) store.ordersCreatedOn(day)];
    final maxValue = values.fold<int>(1, (max, v) => v > max ? v : max);
    final total = values.fold<int>(0, (sum, v) => sum + v);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BrandColor.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Đơn đăng ký 7 ngày gần nhất',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: BrandColor.blueSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$total đơn',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: BrandColor.blue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 190,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: _Bar(
                      value: values[i],
                      maxValue: maxValue,
                      label: formatDayLabel(days[i]),
                      weekday: i == days.length - 1
                          ? 'Hôm nay'
                          : formatWeekday(days[i]),
                      highlight: i == days.length - 1,
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 24),
          Row(
            children: [
              const Icon(Icons.trending_up_rounded,
                  size: 17, color: BrandColor.success),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  total == 0
                      ? 'Chưa có đơn trong tuần này.'
                      : 'Trung bình ${(total / 7).toStringAsFixed(1)} đơn/ngày, '
                          'cao nhất $maxValue đơn/ngày.',
                  style: const TextStyle(
                      fontSize: 12, color: BrandColor.muted, height: 1.4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.value,
    required this.maxValue,
    required this.label,
    required this.weekday,
    required this.highlight,
  });

  final int value;
  final int maxValue;
  final String label;
  final String weekday;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final ratio = maxValue == 0 ? 0.0 : value / maxValue;
    final height = 10 + ratio * 96;

    return Tooltip(
      message: '$weekday $label: $value đơn',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: highlight ? BrandColor.orange : BrandColor.blue,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              height: height,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: highlight
                      ? [BrandColor.orange, const Color(0xFFFFA45C)]
                      : [BrandColor.blue, const Color(0xFF3E8ED0)],
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: 1,
              color: BrandColor.border,
            ),
            const SizedBox(height: 6),
            Text(
              highlight ? 'Hôm nay' : weekday,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight:
                    highlight ? FontWeight.w700 : FontWeight.w500,
                color: highlight ? BrandColor.orange : BrandColor.muted,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: BrandColor.muted),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Danh sách gần đây
// ---------------------------------------------------------------------------

class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.title,
    required this.icon,
    required this.child,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BrandColor.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: BrandColor.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              if (actionLabel != null)
                TextButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _RecentOrders extends StatelessWidget {
  const _RecentOrders({required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final orders = store.ordersSorted.take(5).toList();

    return _CardShell(
      title: 'Đơn đăng ký mới nhất',
      icon: Icons.receipt_long_rounded,
      actionLabel: 'Xem tất cả',
      onAction: () => context.go('/admin/don'),
      child: orders.isEmpty
          ? const Text(
              'Chưa có đơn nào.',
              style: TextStyle(fontSize: 13, color: BrandColor.muted),
            )
          : Column(
              children: [
                for (final order in orders) ...[
                  InkWell(
                    onTap: () => context.go('/admin/don/${order.code}'),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 9, horizontal: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: BrandColor.blueSoft,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: const Icon(Icons.wifi_rounded,
                                size: 19, color: BrandColor.blue),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${order.customerName} · ${order.packageName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${order.code} · ${formatDateTime(order.createdAt)}',
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      color: BrandColor.muted),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          OrderStatusPill(status: order.status),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right_rounded,
                              size: 19, color: BrandColor.muted),
                        ],
                      ),
                    ),
                  ),
                  if (order != orders.last) const Divider(height: 1),
                ],
              ],
            ),
    );
  }
}

class _RecentTickets extends StatelessWidget {
  const _RecentTickets({required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final tickets = store.ticketsSorted.take(4).toList();

    return _CardShell(
      title: 'Phiếu báo hỏng gần đây',
      icon: Icons.build_circle_outlined,
      actionLabel: 'Quản lý',
      onAction: () => context.go('/admin/bao-hong'),
      child: tickets.isEmpty
          ? const Text(
              'Chưa có phiếu báo hỏng.',
              style: TextStyle(fontSize: 13, color: BrandColor.muted),
            )
          : Column(
              children: [
                for (final ticket in tickets) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 8, horizontal: 2),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: BrandColor.orangeSoft,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(ticket.category.icon,
                              size: 18, color: BrandColor.orange),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ticket.customerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${ticket.code} · ${ticket.category.label}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    color: BrandColor.muted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        TicketStatusPill(status: ticket.status),
                      ],
                    ),
                  ),
                  if (ticket != tickets.last) const Divider(height: 1),
                ],
              ],
            ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        Icons.assignment_rounded,
        'Quản lý đơn đăng ký',
        'Xem, cập nhật trạng thái và phân công kỹ thuật viên.',
        '/admin/don',
        BrandColor.blue,
      ),
      (
        Icons.build_circle_outlined,
        'Xử lý phiếu báo hỏng',
        'Tiếp nhận sự cố và theo dõi tiến độ khắc phục.',
        '/admin/bao-hong',
        BrandColor.orange,
      ),
      (
        Icons.inventory_2_rounded,
        'Cập nhật bảng giá',
        'Thêm, sửa, tạm ẩn gói cước hiển thị trên website.',
        '/admin/goi-cuoc',
        BrandColor.success,
      ),
      (
        Icons.public_rounded,
        'Xem trang khách hàng',
        'Kiểm tra giao diện và luồng đăng ký thực tế.',
        '/',
        BrandColor.purple,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1080
            ? 4
            : constraints.maxWidth >= 640
                ? 2
                : 1;
        final width = (constraints.maxWidth - 14 * (columns - 1)) / columns;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final action in actions)
              SizedBox(
                width: width,
                child: InkWell(
                  onTap: () => context.go(action.$4),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: BrandColor.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: action.$5.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(action.$1,
                              size: 19, color: action.$5),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                action.$2,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                action.$3,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: BrandColor.muted,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
