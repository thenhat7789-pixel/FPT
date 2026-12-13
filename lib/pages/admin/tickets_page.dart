import 'package:flutter/material.dart';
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

class AdminTicketsPage extends StatefulWidget {
  const AdminTicketsPage({super.key});

  @override
  State<AdminTicketsPage> createState() => _AdminTicketsPageState();
}

class _AdminTicketsPageState extends State<AdminTicketsPage> {
  final TextEditingController _search = TextEditingController();
  TicketStatus? _status;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final tickets = _filter(store.ticketsSorted);

    return AdminBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            eyebrow: 'Báo hỏng',
            title: 'Xử lý phiếu sự cố',
            subtitle:
                'Tiếp nhận yêu cầu từ khách hàng, phân công kỹ thuật viên và cập nhật '
                'tiến độ xử lý để khách tra cứu được.',
            trailing: OutlinedButton.icon(
              onPressed: () => context.go('/admin/bao-hong'),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Làm mới'),
            ),
          ),
          const SizedBox(height: 20),
          _filterBar(store),
          const SizedBox(height: 16),
          if (tickets.isEmpty)
            EmptyState(
              icon: Icons.build_circle_outlined,
              title: 'Không có phiếu phù hợp',
              message: _search.text.trim().isEmpty && _status == null
                  ? 'Chưa có phiếu báo hỏng nào trên hệ thống.'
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
            Column(
              children: [
                for (final ticket in tickets) ...[
                  _TicketCard(ticket: ticket, store: store),
                  const SizedBox(height: 10),
                ],
              ],
            ),
        ],
      ),
    );
  }

  List<Ticket> _filter(List<Ticket> source) {
    final query = _search.text.trim().toLowerCase();
    return source.where((ticket) {
      if (_status != null && ticket.status != _status) return false;
      if (query.isEmpty) return true;
      final haystack = [
        ticket.code,
        ticket.customerName,
        ticket.phone,
        ticket.address,
        ticket.description,
        ticket.category.label,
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
              hintText: 'Tìm theo mã phiếu, tên, số điện thoại, nội dung…',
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
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _statusChip(null, 'Tất cả', store.ticketCount()),
              for (final status in TicketStatus.values)
                _statusChip(status, status.label, store.ticketCount(status)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip(TicketStatus? status, String label, int count) {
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
          mainAxisSize: MainAxisSize.min,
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
// Thẻ phiếu
// ---------------------------------------------------------------------------

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, required this.store});

  final Ticket ticket;
  final Store store;

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);

    return Container(
      padding: const EdgeInsets.all(16),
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
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: BrandColor.orangeSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(ticket.category.icon,
                    size: 20, color: BrandColor.orange),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          ticket.code,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: BrandColor.blue,
                          ),
                        ),
                        const SizedBox(width: 8),
                        TicketStatusPill(status: ticket.status),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${ticket.customerName} · ${ticket.category.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            ticket.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 13, color: BrandColor.ink, height: 1.5),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _Meta(Icons.call_outlined, ticket.phone),
              _Meta(Icons.home_outlined, ticket.address),
              _Meta(Icons.engineering_outlined,
                  store.staffName(ticket.assignedTo)),
              _Meta(Icons.schedule_rounded,
                  formatDateTime(ticket.createdAt)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (compact)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => openExternal('tel:${ticket.phone}'),
                    icon: const Icon(Icons.call_rounded, size: 16),
                    label: const Text('Gọi khách'),
                  ),
                )
              else
                OutlinedButton.icon(
                  onPressed: () => openExternal('tel:${ticket.phone}'),
                  icon: const Icon(Icons.call_rounded, size: 16),
                  label: const Text('Gọi khách'),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _openTicket(context, ticket.code),
                  icon: const Icon(Icons.tune_rounded, size: 16),
                  label: const Text('Xử lý phiếu'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openTicket(BuildContext context, String code) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => _TicketDialog(code: code),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: BrandColor.muted),
        const SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11.5, color: BrandColor.muted),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Hộp thoại xử lý
// ---------------------------------------------------------------------------

class _TicketDialog extends StatefulWidget {
  const _TicketDialog({required this.code});

  final String code;

  @override
  State<_TicketDialog> createState() => _TicketDialogState();
}

class _TicketDialogState extends State<_TicketDialog> {
  final TextEditingController _note = TextEditingController();

  TicketStatus? _status;
  String? _assignee;
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final ticket = store.ticketByCode(widget.code);

    if (ticket == null) {
      return AlertDialog(
        title: const Text('Không tìm thấy phiếu'),
        content: Text('Phiếu ${widget.code} có thể đã bị xoá.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      );
    }

    if (!_initialized) {
      _initialized = true;
      _status = ticket.status;
      _assignee = ticket.assignedTo;
    }

    final compact = isCompact(context);

    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
      contentPadding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
      actionsPadding: const EdgeInsets.fromLTRB(22, 6, 22, 16),
      title: Row(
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
                  '${ticket.category.label} · ${formatDateTime(ticket.createdAt)}',
                  style: const TextStyle(
                      fontSize: 12, color: BrandColor.muted),
                ),
              ],
            ),
          ),
          TicketStatusPill(status: ticket.status),
        ],
      ),
      content: SizedBox(
        width: compact ? double.maxFinite : 580,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: BrandColor.background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    InfoRow(
                      icon: Icons.person_outline_rounded,
                      label: 'Khách hàng',
                      value: ticket.customerName,
                    ),
                    InfoRow(
                      icon: Icons.call_outlined,
                      label: 'Điện thoại',
                      value: ticket.phone,
                    ),
                    InfoRow(
                      icon: Icons.home_outlined,
                      label: 'Địa chỉ',
                      value: ticket.address,
                    ),
                    if (ticket.hasLocation)
                      LocationSummary(
                        latitude: ticket.latitude!,
                        longitude: ticket.longitude!,
                        label: 'Vị trí sự cố đã ghim',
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
                'Cập nhật xử lý',
                style:
                    TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<TicketStatus>(
                initialValue: _status,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Trạng thái',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                items: [
                  for (final status in TicketStatus.values)
                    DropdownMenuItem(
                      value: status,
                      child: Text(status.label),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _status = value);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _note,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú cho khách (không bắt buộc)',
                  hintText:
                      'VD: Đã thay đầu nối quang, tín hiệu đạt chuẩn…',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                initialValue: _assignee,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Kỹ thuật viên phụ trách',
                  prefixIcon: Icon(Icons.engineering_outlined),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Chưa phân công'),
                  ),
                  for (final technician in store.technicians)
                    DropdownMenuItem<String?>(
                      value: technician.id,
                      child: Text(
                          '${technician.name} · ${technician.area}'),
                    ),
                ],
                onChanged: (value) => setState(() => _assignee = value),
              ),
              const SizedBox(height: 16),
              const Text(
                'Lịch sử xử lý',
                style:
                    TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              TimelineView(events: ticket.timeline.reversed.toList()),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Đóng'),
        ),
        OutlinedButton.icon(
          onPressed: _assignee == ticket.assignedTo
              ? null
              : () => _assign(ticket, store),
          icon: const Icon(Icons.person_add_alt_1_rounded, size: 17),
          label: const Text('Phân công'),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : () => _save(ticket, store),
          icon: const Icon(Icons.save_rounded, size: 17),
          label: Text(_saving ? 'Đang lưu…' : 'Lưu cập nhật'),
        ),
      ],
    );
  }

  Future<void> _save(Ticket ticket, Store store) async {
    final status = _status;
    if (status == null) return;

    setState(() => _saving = true);
    await store.updateTicketStatus(ticket.code, status, note: _note.text);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _note.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã cập nhật phiếu ${ticket.code}.')),
    );
  }

  Future<void> _assign(Ticket ticket, Store store) async {
    await store.assignTicket(ticket.code, _assignee);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_assignee == null
            ? 'Đã bỏ phân công.'
            : 'Đã phân công ${store.staffName(_assignee)}.'),
      ),
    );
  }
}
