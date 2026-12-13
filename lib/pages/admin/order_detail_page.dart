import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../core/formatters.dart';
import '../../core/links.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import '../../shell/admin_shell.dart';
import '../../widgets/location_field.dart';
import '../../widgets/timeline.dart';
import '../../widgets/ui.dart';

class AdminOrderDetailPage extends StatefulWidget {
  const AdminOrderDetailPage({super.key, required this.code});

  final String code;

  @override
  State<AdminOrderDetailPage> createState() => _AdminOrderDetailPageState();
}

class _AdminOrderDetailPageState extends State<AdminOrderDetailPage> {
  final TextEditingController _note = TextEditingController();

  OrderStatus? _status;
  String? _assignee;
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _syncFrom(Order order) {
    if (_initialized) return;
    _initialized = true;
    _status = order.status;
    _assignee = order.assignedTo;
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final order = store.orderByCode(widget.code);

    if (order == null) {
      return AdminBody(
        child: EmptyState(
          icon: Icons.search_off_rounded,
          title: 'Không tìm thấy đơn ${widget.code}',
          message: 'Đơn có thể đã bị xoá hoặc mã không chính xác.',
          action: FilledButton(
            onPressed: () => context.go('/admin/don'),
            child: const Text('Về danh sách đơn'),
          ),
        ),
      );
    }

    _syncFrom(order);

    final compact = isCompact(context);
    final infoCard = _infoCard(order, store);

    return AdminBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(order: order),
          const SizedBox(height: 18),
          if (compact) ...[
            infoCard,
            const SizedBox(height: 16),
            _actionCard(order, store),
            const SizedBox(height: 16),
            _timelineCard(order),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    children: [
                      infoCard,
                      const SizedBox(height: 16),
                      _timelineCard(order),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(flex: 4, child: _actionCard(order, store)),
              ],
            ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  // Thẻ thông tin
  // -------------------------------------------------------------------

  Widget _infoCard(Order order, Store store) {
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
              const Icon(Icons.person_outline_rounded,
                  size: 19, color: BrandColor.blue),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Thông tin khách hàng',
                  style:
                      TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              OrderStatusPill(status: order.status),
            ],
          ),
          const SizedBox(height: 8),
          InfoRow(
            icon: Icons.person_rounded,
            label: 'Khách hàng',
            value: order.customerName,
          ),
          InfoRow(
            icon: Icons.call_outlined,
            label: 'Điện thoại',
            value: order.phone,
            valueWidget: Row(
              children: [
                Expanded(
                  child: Text(
                    order.phone,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                InkWell(
                  onTap: () => openExternal('tel:${order.phone}'),
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      children: [
                        Icon(Icons.call_rounded,
                            size: 15, color: BrandColor.blue),
                        SizedBox(width: 4),
                        Text(
                          'Gọi',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: BrandColor.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          InfoRow(
            icon: Icons.home_outlined,
            label: 'Địa chỉ',
            value: order.addressLine,
          ),
          if (order.hasLocation)
            LocationSummary(
              latitude: order.latitude!,
              longitude: order.longitude!,
              label: 'Vị trí lắp đặt đã ghim',
            ),
          InfoRow(
            icon: Icons.inventory_2_outlined,
            label: 'Gói cước',
            value: '${order.packageName} · ${formatVnd(order.price)}/tháng',
          ),
          InfoRow(
            icon: Icons.event_outlined,
            label: 'Lịch hẹn',
            value: '${formatDate(order.appointmentDate)} · ${order.slot}',
          ),
          InfoRow(
            icon: Icons.engineering_outlined,
            label: 'Phụ trách',
            value: store.staffName(order.assignedTo),
          ),
          InfoRow(
            icon: Icons.schedule_rounded,
            label: 'Tạo lúc',
            value: formatDateTime(order.createdAt),
          ),
          if (order.note.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: BrandColor.orangeSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.sticky_note_2_outlined,
                      size: 17, color: BrandColor.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.note,
                      style: const TextStyle(fontSize: 13, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  // Thẻ thao tác
  // -------------------------------------------------------------------

  Widget _actionCard(Order order, Store store) {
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
          const Row(
            children: [
              Icon(Icons.tune_rounded, size: 19, color: BrandColor.blue),
              SizedBox(width: 8),
              Text(
                'Cập nhật xử lý',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Trạng thái đơn',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<OrderStatus>(
            initialValue: _status,
            isExpanded: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.flag_outlined),
            ),
            items: [
              for (final status in OrderStatus.values)
                DropdownMenuItem(
                  value: status,
                  child: Text(status.label),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _status = value);
            },
          ),
          if (_status != null && _status != order.status) ...[
            const SizedBox(height: 6),
            Text(
              _status!.hint,
              style: const TextStyle(
                  fontSize: 11.5, color: BrandColor.muted, height: 1.4),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Ghi chú cập nhật (không bắt buộc)',
              hintText: 'VD: Đã gọi xác nhận lúc 9h, khách hẹn chiều mai…',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _saving ? null : () => _updateStatus(order, store),
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_rounded, size: 18),
              label: Text(_saving ? 'Đang lưu…' : 'Lưu trạng thái'),
            ),
          ),
          const Divider(height: 28),
          const Text(
            'Phân công kỹ thuật viên',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String?>(
            initialValue: _assignee,
            isExpanded: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.engineering_outlined),
            ),
            hint: const Text('Chọn kỹ thuật viên'),
            items: [
              const DropdownMenuItem<String?>(
                value: null,
                child: Text('Chưa phân công'),
              ),
              for (final technician in store.technicians)
                DropdownMenuItem<String?>(
                  value: technician.id,
                  child: Text('${technician.name} · ${technician.area}'),
                ),
            ],
            onChanged: (value) => setState(() => _assignee = value),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _assignee == order.assignedTo
                  ? null
                  : () => _assign(order, store),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: const Text('Cập nhật phân công'),
            ),
          ),
          const Divider(height: 28),
          const Text(
            'Thao tác nhanh',
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: order.status == OrderStatus.daLienHe
                    ? null
                    : () => _quickStatus(OrderStatus.daLienHe, store),
                icon: const Icon(Icons.phone_callback_rounded, size: 17),
                label: const Text('Đã liên hệ'),
              ),
              OutlinedButton.icon(
                onPressed: order.status == OrderStatus.dangLap
                    ? null
                    : () => _quickStatus(OrderStatus.dangLap, store),
                icon: const Icon(Icons.handyman_rounded, size: 17),
                label: const Text('Đang lắp'),
              ),
              FilledButton.icon(
                onPressed: order.status == OrderStatus.hoanThanh
                    ? null
                    : () => _quickStatus(OrderStatus.hoanThanh, store),
                style: FilledButton.styleFrom(
                  backgroundColor: BrandColor.success,
                ),
                icon: const Icon(Icons.check_circle_rounded, size: 17),
                label: const Text('Hoàn thành'),
              ),
              TextButton.icon(
                onPressed: order.status == OrderStatus.huy
                    ? null
                    : () => _cancel(order, store),
                style: TextButton.styleFrom(
                  foregroundColor: BrandColor.danger,
                ),
                icon: const Icon(Icons.cancel_rounded, size: 17),
                label: const Text('Huỷ đơn'),
              ),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: order.code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã sao chép mã đơn.')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 17),
                  label: const Text('Sao chép mã'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.go('/admin/don'),
                  icon: const Icon(Icons.arrow_back_rounded, size: 17),
                  label: const Text('Danh sách'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timelineCard(Order order) {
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
          const Row(
            children: [
              Icon(Icons.history_rounded, size: 19, color: BrandColor.blue),
              SizedBox(width: 8),
              Text(
                'Lịch sử xử lý',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TimelineView(events: order.timeline.reversed.toList()),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  // Xử lý
  // -------------------------------------------------------------------

  Future<void> _updateStatus(Order order, Store store) async {
    final status = _status;
    if (status == null) return;

    setState(() => _saving = true);
    await store.updateOrderStatus(order.code, status, note: _note.text);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _note.clear();
    });
    _toast('Đã cập nhật trạng thái: ${status.label}');
  }

  Future<void> _quickStatus(OrderStatus status, Store store) async {
    await store.updateOrderStatus(widget.code, status);
    if (!mounted) return;
    setState(() => _status = status);
    _toast('Đã chuyển sang: ${status.label}');
  }

  Future<void> _cancel(Order order, Store store) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Huỷ đơn này?'),
        content: Text(
          'Đơn ${order.code} của ${order.customerName} sẽ được đánh dấu là đã huỷ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Giữ lại'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: BrandColor.danger),
            child: const Text('Huỷ đơn'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await store.updateOrderStatus(
      order.code,
      OrderStatus.huy,
      note: 'Quản trị huỷ đơn.',
    );
    if (!mounted) return;
    setState(() => _status = OrderStatus.huy);
    _toast('Đã huỷ đơn ${order.code}.');
  }

  Future<void> _assign(Order order, Store store) async {
    await store.assignOrder(order.code, _assignee);
    if (!mounted) return;
    _toast(
      _assignee == null
          ? 'Đã bỏ phân công.'
          : 'Đã phân công ${store.staffName(_assignee)}.',
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

// ---------------------------------------------------------------------------
// Đầu trang
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [BrandColor.blue, BrandColor.blueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () => context.go('/admin/don'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white70,
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 32),
            ),
            icon: const Icon(Icons.arrow_back_rounded, size: 17),
            label: const Text('Danh sách đơn'),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${order.customerName} · tạo lúc ${formatDateTime(order.createdAt)}',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              StatusPill(
                label: order.status.label,
                color: Colors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
