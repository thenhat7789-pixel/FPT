import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_info.dart';
import '../core/formatters.dart';
import '../core/links.dart';
import '../core/validators.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../widgets/timeline.dart';
import '../widgets/ui.dart';

enum _LookupMode { order, ticket }

class LookupPage extends StatefulWidget {
  const LookupPage({super.key});

  @override
  State<LookupPage> createState() => _LookupPageState();
}

class _LookupPageState extends State<LookupPage> {
  final TextEditingController _code = TextEditingController();
  final TextEditingController _last4 = TextEditingController();

  _LookupMode _mode = _LookupMode.order;
  Order? _order;
  Ticket? _ticket;
  String? _error;
  String? _codeError;
  String? _phoneError;
  bool _readQuery = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_readQuery) return;
    _readQuery = true;

    final query = GoRouterState.of(context).uri.queryParameters;
    final code = query['ma'];
    if (code == null) return;

    _code.text = code;
    _mode = code.toUpperCase().startsWith('BH')
        ? _LookupMode.ticket
        : _LookupMode.order;
  }

  @override
  void dispose() {
    _code.dispose();
    _last4.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);

    return Column(
      children: [
        const PageHeader(
          eyebrow: 'Tra cứu',
          title: 'Theo dõi đơn hàng và phiếu báo hỏng',
          subtitle:
              'Nhập mã đơn đã nhận sau khi đăng ký và 4 số cuối số điện thoại để xem trạng thái xử lý.',
        ),
        ContentBox(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _searchCard(context),
                      const SizedBox(height: 16),
                      _helpCard(),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _searchCard(context)),
                      const SizedBox(width: 20),
                      Expanded(flex: 4, child: _helpCard()),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _searchCard(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final codeField = TextField(
      controller: _code,
      textCapitalization: TextCapitalization.characters,
      decoration: InputDecoration(
        labelText: _mode == _LookupMode.order ? 'Mã đơn (LH-…)' : 'Mã phiếu (BH-…)',
        hintText: _mode == _LookupMode.order ? 'LH-2612-0001' : 'BH-2612-0001',
        prefixIcon: const Icon(Icons.confirmation_number_outlined),
        errorText: _codeError,
      ),
    );

    final phoneField = TextField(
      controller: _last4,
      keyboardType: TextInputType.number,
      maxLength: 4,
      decoration: InputDecoration(
        labelText: '4 số cuối điện thoại',
        hintText: '5678',
        prefixIcon: const Icon(Icons.password_rounded),
        counterText: '',
        errorText: _phoneError,
      ),
    );

    return Container(
      padding: const EdgeInsets.all(22),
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
              _modeChip(
                context,
                _LookupMode.order,
                'Đơn lắp đặt',
                Icons.assignment_rounded,
              ),
              const SizedBox(width: 8),
              _modeChip(
                context,
                _LookupMode.ticket,
                'Phiếu báo hỏng',
                Icons.build_circle_outlined,
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: codeField),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: phoneField),
              ],
            )
          else ...[
            codeField,
            const SizedBox(height: 12),
            phoneField,
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _lookup(context),
              icon: const Icon(Icons.search_rounded, size: 19),
              label: const Text('Tra cứu'),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: BrandColor.danger.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: BrandColor.danger.withValues(alpha: 0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 18, color: BrandColor.danger),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                          fontSize: 12.5, color: BrandColor.danger, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_order != null) ...[
            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 18),
            _buildOrderResult(_order!),
          ],
          if (_ticket != null) ...[
            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 18),
            _buildTicketResult(_ticket!),
          ],
        ],
      ),
    );
  }

  Widget _modeChip(
    BuildContext context,
    _LookupMode mode,
    String label,
    IconData icon,
  ) {
    final selected = _mode == mode;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() {
          _mode = mode;
          _order = null;
          _ticket = null;
          _error = null;
          _codeError = null;
          _phoneError = null;
        }),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? BrandColor.blueSoft : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? BrandColor.blue : BrandColor.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 17,
                  color: selected ? BrandColor.blue : BrandColor.muted),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? BrandColor.blue : BrandColor.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderResult(Order order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.code,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tạo lúc ${formatDateTime(order.createdAt)}',
                    style: const TextStyle(
                        fontSize: 12, color: BrandColor.muted),
                  ),
                ],
              ),
            ),
            OrderStatusPill(status: order.status),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          order.status.hint,
          style: const TextStyle(
              fontSize: 12.5, color: BrandColor.muted, height: 1.5),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: BrandColor.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              InfoRow(
                icon: Icons.inventory_2_outlined,
                label: 'Gói cước',
                value: '${order.packageName} · ${formatVnd(order.price)}/tháng',
              ),
              InfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Khách hàng',
                value: order.customerName,
              ),
              InfoRow(
                icon: Icons.home_outlined,
                label: 'Địa chỉ',
                value: order.addressLine,
              ),
              if (order.hasLocation)
                InfoRow(
                  icon: Icons.place_outlined,
                  label: 'Vị trí đã ghim',
                  value: formatCoords(order.latitude!, order.longitude!),
                ),
              InfoRow(
                icon: Icons.event_outlined,
                label: 'Lịch hẹn',
                value:
                    '${formatDate(order.appointmentDate)} · ${order.slot}',
              ),
              InfoRow(
                icon: Icons.engineering_outlined,
                label: 'Kỹ thuật viên',
                value: context.read<Store>().staffName(order.assignedTo),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Tiến độ xử lý',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        TimelineView(events: order.timeline),
      ],
    );
  }

  Widget _buildTicketResult(Ticket ticket) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.code,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Gửi lúc ${formatDateTime(ticket.createdAt)}',
                    style: const TextStyle(
                        fontSize: 12, color: BrandColor.muted),
                  ),
                ],
              ),
            ),
            TicketStatusPill(status: ticket.status),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          ticket.status.hint,
          style: const TextStyle(
              fontSize: 12.5, color: BrandColor.muted, height: 1.5),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: BrandColor.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              InfoRow(
                icon: ticket.category.icon,
                label: 'Loại sự cố',
                value: ticket.category.label,
              ),
              InfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Khách hàng',
                value: ticket.customerName,
              ),
              InfoRow(
                icon: Icons.home_outlined,
                label: 'Địa chỉ',
                value: ticket.address,
              ),
              if (ticket.hasLocation)
                InfoRow(
                  icon: Icons.place_outlined,
                  label: 'Vị trí đã ghim',
                  value: formatCoords(ticket.latitude!, ticket.longitude!),
                ),
              InfoRow(
                icon: Icons.engineering_outlined,
                label: 'Kỹ thuật viên',
                value: context.read<Store>().staffName(ticket.assignedTo),
              ),
              InfoRow(
                icon: Icons.notes_rounded,
                label: 'Mô tả',
                value: ticket.description,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Tiến độ xử lý',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        TimelineView(events: ticket.timeline),
      ],
    );
  }

  Widget _helpCard() {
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
          const Text(
            'Mã tra cứu ở đâu?',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          const _HelpItem(
            icon: Icons.assignment_rounded,
            text:
                'Mã đơn lắp đặt (LH-…) hiển thị ngay sau khi bạn gửi đăng ký thành công.',
          ),
          const _HelpItem(
            icon: Icons.build_circle_outlined,
            text:
                'Mã phiếu báo hỏng (BH-…) hiển thị sau khi gửi yêu cầu hỗ trợ.',
          ),
          const _HelpItem(
            icon: Icons.phone_android_rounded,
            text:
                'Cần nhập đúng 4 số cuối của số điện thoại đã dùng khi đăng ký.',
          ),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          const Text(
            'Không tìm thấy?',
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'Gọi hotline để nhân viên kiểm tra giúp bạn.',
            style: TextStyle(fontSize: 12.5, color: BrandColor.muted),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => openExternal('tel:${AppInfo.hotlineDial}'),
              icon: const Icon(Icons.call_rounded, size: 18),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(AppInfo.hotline),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => context.go('/dang-ky'),
                  child: const Text('Đăng ký mới'),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () => context.go('/bao-hong'),
                  child: const Text('Báo hỏng'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _lookup(BuildContext context) {
    final store = context.read<Store>();
    final prefix = _mode == _LookupMode.order ? 'LH' : 'BH';
    final codeError = validateLookupCode(_code.text, prefix: prefix);
    final phoneError = validatePhoneLast4(_last4.text);

    setState(() {
      _codeError = codeError;
      _phoneError = phoneError;
      _error = null;
      _order = null;
      _ticket = null;
    });
    if (codeError != null || phoneError != null) return;

    if (_mode == _LookupMode.order) {
      final order = store.lookupOrder(_code.text, _last4.text);
      setState(() {
        _order = order;
        _error = order == null
            ? 'Không tìm thấy đơn phù hợp. Kiểm tra lại mã đơn và 4 số cuối số điện thoại đã dùng khi đăng ký.'
            : null;
      });
    } else {
      final ticket = store.lookupTicket(_code.text, _last4.text);
      setState(() {
        _ticket = ticket;
        _error = ticket == null
            ? 'Không tìm thấy phiếu phù hợp. Kiểm tra lại mã phiếu và 4 số cuối số điện thoại đã dùng khi báo hỏng.'
            : null;
      });
    }
  }
}

class _HelpItem extends StatelessWidget {
  const _HelpItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: BrandColor.blue),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 12.5, color: BrandColor.muted, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
