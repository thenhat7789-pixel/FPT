import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import '../../shell/admin_shell.dart';
import '../../widgets/ui.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  final TextEditingController _search = TextEditingController();
  OrderStatus? _status;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final orders = _filter(store.ordersSorted);

    return AdminBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            eyebrow: 'Đơn đăng ký',
            title: 'Quản lý đơn lắp đặt',
            subtitle:
                'Tìm kiếm, cập nhật trạng thái và phân công kỹ thuật viên phụ trách từng đơn.',
            trailing: FilledButton.icon(
              onPressed: () => context.go('/admin/don'),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Làm mới'),
            ),
          ),
          const SizedBox(height: 20),
          _filterBar(store),
          const SizedBox(height: 16),
          if (orders.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Không tìm thấy đơn phù hợp',
              message: _search.text.trim().isEmpty && _status == null
                  ? 'Chưa có đơn đăng ký nào trên hệ thống.'
                  : 'Thử xoá từ khoá tìm kiếm hoặc chọn trạng thái khác.',
              action: (_search.text.trim().isNotEmpty || _status != null)
                  ? OutlinedButton(
                      onPressed: () {
                        _search.clear();
                        setState(() => _status = null);
                      },
                      child: const Text('Xoá bộ lọc'),
                    )
                  : null,
            )
          else
            isCompact(context)
                ? Column(
                    children: [
                      for (final order in orders) ...[
                        _OrderCard(order: order, store: store),
                        const SizedBox(height: 10),
                      ],
                    ],
                  )
                : _OrderTable(orders: orders, store: store),
        ],
      ),
    );
  }

  List<Order> _filter(List<Order> source) {
    final query = _search.text.trim().toLowerCase();
    return source.where((order) {
      if (_status != null && order.status != _status) return false;
      if (query.isEmpty) return true;
      final haystack = [
        order.code,
        order.customerName,
        order.phone,
        order.addressLine,
        order.packageName,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  Widget _filterBar(Store store) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BrandColor.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Tìm theo mã đơn, tên, số điện thoại, địa chỉ…',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Xoá tìm kiếm',
                      onPressed: () {
                        _search.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _statusChip(null, 'Tất cả', store.orderCount()),
                for (final status in OrderStatus.values) ...[
                  const SizedBox(width: 8),
                  _statusChip(
                    status,
                    status.label,
                    store.orderCount(status),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(OrderStatus? status, String label, int count) {
    final selected = _status == status;
    final color = status?.color ?? BrandColor.blue;
    return InkWell(
      onTap: () => setState(() => _status = status),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? color : BrandColor.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? color : BrandColor.ink,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: selected
                    ? color.withValues(alpha: 0.16)
                    : BrandColor.background,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected ? color : BrandColor.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bảng (màn hình rộng)
// ---------------------------------------------------------------------------

class _OrderTable extends StatelessWidget {
  const _OrderTable({required this.orders, required this.store});

  final List<Order> orders;
  final Store store;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BrandColor.border),
      ),
      child: Column(
        children: [
          Container(
            color: BrandColor.background,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              children: const [
                Expanded(flex: 22, child: _Head('Mã / Khách hàng')),
                Expanded(flex: 20, child: _Head('Gói cước')),
                Expanded(flex: 18, child: _Head('Lịch hẹn')),
                Expanded(flex: 18, child: _Head('Kỹ thuật viên')),
                Expanded(flex: 14, child: _Head('Trạng thái')),
                SizedBox(width: 32),
              ],
            ),
          ),
          for (var i = 0; i < orders.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _OrderTableRow(order: orders[i], store: store),
          ],
        ],
      ),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 10.5,
        letterSpacing: 0.6,
        fontWeight: FontWeight.w800,
        color: BrandColor.muted,
      ),
    );
  }
}

class _OrderTableRow extends StatelessWidget {
  const _OrderTableRow({required this.order, required this.store});

  final Order order;
  final Store store;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go('/admin/don/${order.code}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Expanded(
              flex: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.code,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: BrandColor.blue,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    order.customerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    order.phone,
                    style: const TextStyle(
                        fontSize: 11.5, color: BrandColor.muted),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.packageName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${formatVnd(order.price)}/tháng',
                    style: const TextStyle(
                        fontSize: 11.5, color: BrandColor.muted),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatDate(order.appointmentDate),
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    order.slot,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11, color: BrandColor.muted),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 18,
              child: Text(
                store.staffName(order.assignedTo),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: order.assignedTo == null
                      ? FontWeight.w400
                      : FontWeight.w600,
                  color: order.assignedTo == null
                      ? BrandColor.muted
                      : BrandColor.ink,
                ),
              ),
            ),
            Expanded(
              flex: 14,
              child: Align(
                alignment: Alignment.centerLeft,
                child: OrderStatusPill(status: order.status),
              ),
            ),
            const SizedBox(
              width: 32,
              child: Icon(Icons.chevron_right_rounded,
                  size: 20, color: BrandColor.muted),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Thẻ (màn hình hẹp)
// ---------------------------------------------------------------------------

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.store});

  final Order order;
  final Store store;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.go('/admin/don/${order.code}'),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: BrandColor.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  order.code,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: BrandColor.blue,
                  ),
                ),
                const Spacer(),
                OrderStatusPill(status: order.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              order.customerName,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              '${order.packageName} · ${formatVnd(order.price)}/tháng',
              style: const TextStyle(fontSize: 12.5, color: BrandColor.muted),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _MiniInfo(
                    Icons.call_outlined, order.phone),
                _MiniInfo(Icons.event_outlined,
                    '${formatDate(order.appointmentDate)} · ${order.slot}'),
                _MiniInfo(Icons.engineering_outlined,
                    store.staffName(order.assignedTo)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  const _MiniInfo(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: BrandColor.muted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(fontSize: 11.5, color: BrandColor.muted),
          ),
        ),
      ],
    );
  }
}
