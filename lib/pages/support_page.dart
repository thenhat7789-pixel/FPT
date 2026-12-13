import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_info.dart';
import '../core/formatters.dart';
import '../core/links.dart';
import '../core/validators.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../widgets/location_field.dart';
import '../widgets/ui.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _description = TextEditingController();

  TicketCategory _category = TicketCategory.matMang;
  double? _latitude;
  double? _longitude;
  bool _submitting = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);

    return Column(
      children: [
        const PageHeader(
          eyebrow: 'Báo hỏng – Hỗ trợ',
          title: 'Gửi yêu cầu kỹ thuật trong 1 phút',
          subtitle:
              'Mất mạng, mạng chậm, truyền hình lỗi hoặc camera gặp sự cố — điền thông tin bên dưới. '
              'Bạn sẽ nhận mã phiếu BH-… để theo dõi tiến độ xử lý.',
        ),
        ContentBox(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFormCard(context),
                      const SizedBox(height: 16),
                      _buildHelpCard(context),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _buildFormCard(context)),
                      const SizedBox(width: 20),
                      Expanded(flex: 4, child: _buildHelpCard(context)),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------
  // Biểu mẫu
  // -------------------------------------------------------------------

  Widget _buildFormCard(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;

    final nameField = TextFormField(
      controller: _name,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(
        labelText: 'Họ và tên *',
        hintText: 'VD: Nguyễn Văn Bình',
        prefixIcon: Icon(Icons.person_outline_rounded),
      ),
      validator: validateName,
    );

    final phoneField = TextFormField(
      controller: _phone,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s]')),
      ],
      decoration: const InputDecoration(
        labelText: 'Số điện thoại đã đăng ký *',
        hintText: '09xx xxx xxx',
        prefixIcon: Icon(Icons.call_outlined),
      ),
      validator: validatePhone,
    );

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BrandColor.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thông tin sự cố',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Càng mô tả rõ tình trạng, kỹ thuật viên càng xử lý nhanh hơn.',
              style: TextStyle(fontSize: 13, color: BrandColor.muted),
            ),
            const SizedBox(height: 18),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: nameField),
                  const SizedBox(width: 14),
                  Expanded(child: phoneField),
                ],
              )
            else ...[
              nameField,
              const SizedBox(height: 14),
              phoneField,
            ],
            const SizedBox(height: 14),
            TextFormField(
              controller: _address,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Địa chỉ đang sử dụng dịch vụ *',
                hintText: 'Số nhà, đường, phường/xã',
                prefixIcon: Icon(Icons.home_outlined),
              ),
              validator: validateAddress,
            ),
            const SizedBox(height: 12),
            LocationField(
              latitude: _latitude,
              longitude: _longitude,
              label: 'Ghim vị trí sự cố (khuyến khích)',
              hint:
                  'Ghim đúng vị trí modem/tivi giúp kỹ thuật viên tới nhanh và xử lý đúng chỗ.',
              dialogTitle: 'Ghim vị trí sự cố',
              onChanged: (pick) {
                setState(() {
                  _latitude = pick?.latitude;
                  _longitude = pick?.longitude;
                });
                final suggestion = pick?.address;
                if (suggestion != null &&
                    suggestion.trim().isNotEmpty &&
                    _address.text.trim().isEmpty) {
                  _address.text = firstAddressLine(suggestion);
                }
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<TicketCategory>(
              initialValue: _category,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Loại sự cố *',
                prefixIcon: Icon(Icons.build_circle_outlined),
              ),
              items: [
                for (final category in TicketCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Row(
                      children: [
                        Icon(category.icon, size: 18, color: BrandColor.muted),
                        const SizedBox(width: 8),
                        Flexible(child: Text(category.label)),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _description,
              maxLines: 5,
              minLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Mô tả chi tiết sự cố *',
                hintText:
                    'VD: Mất mạng từ 20h tối qua, modem chỉ sáng đèn nguồn, đèn PON nhấp nháy đỏ…',
                alignLabelWithHint: true,
              ),
              validator: validateDescription,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Icon(Icons.schedule_rounded,
                    size: 16, color: BrandColor.muted),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Hỗ trợ kỹ thuật 24/7, xử lý ưu tiên trong giờ hành chính.',
                    style: TextStyle(fontSize: 12, color: BrandColor.muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submitting ? null : () => _submit(context),
                icon: _submitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
                label: Text(_submitting ? 'Đang gửi…' : 'Gửi yêu cầu hỗ trợ'),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Khi gửi, bạn đồng ý để FPT Telecom liên hệ và xử lý thông tin cho mục đích hỗ trợ kỹ thuật.',
              style: TextStyle(fontSize: 11.5, color: BrandColor.muted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  // Cột hỗ trợ
  // -------------------------------------------------------------------

  Widget _buildHelpCard(BuildContext context) {
    return Column(
      children: [
        Container(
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
                'Cần hỗ trợ ngay?',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              _ContactRow(
                icon: Icons.call_rounded,
                label: 'Hotline 24/7',
                value: AppInfo.hotline,
                color: BrandColor.orange,
                onTap: () => openExternal('tel:${AppInfo.hotlineDial}'),
              ),
              _ContactRow(
                icon: Icons.chat_rounded,
                label: 'Zalo hỗ trợ',
                value: AppInfo.zalo,
                color: BrandColor.blue,
                onTap: () => openExternal(AppInfo.zaloUrl),
              ),
              _ContactRow(
                icon: Icons.mail_rounded,
                label: 'Email',
                value: AppInfo.email,
                color: BrandColor.success,
                onTap: () => openExternal('mailto:${AppInfo.email}'),
              ),
              const Divider(height: 24),
              const Text(
                'Trước khi gửi yêu cầu',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const _Tip('Khởi động lại modem/router và chờ 2–3 phút.'),
              const _Tip('Kiểm tra dây quang, dây nguồn đã cắm chặt chưa.'),
              const _Tip('Ghi lại số điện thoại đã đăng ký dịch vụ.'),
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: () => context.go('/tra-cuu'),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                icon: const Icon(Icons.manage_search_rounded, size: 18),
                label: const Text('Tra cứu phiếu đã gửi'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: BrandColor.blueSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: BrandColor.blue.withValues(alpha: 0.18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bolt_rounded,
                      size: 18, color: BrandColor.blue),
                  const SizedBox(width: 6),
                  const Text(
                    'Thời gian xử lý',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: BrandColor.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _TimeRow('Mất kết nối hoàn toàn', 'trong 4 giờ'),
              _TimeRow('Mạng chậm, chập chờn', 'trong 24 giờ'),
              _TimeRow('Truyền hình / camera', 'trong 24 giờ'),
              const SizedBox(height: 4),
              const Text(
                'Thời gian thực tế phụ thuộc khu vực và tình trạng tuyến cáp.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: BrandColor.muted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------
  // Gửi
  // -------------------------------------------------------------------

  Future<void> _submit(BuildContext context) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    final store = context.read<Store>();
    final ticket = await store.createTicket(
      customerName: _name.text,
      phone: _phone.text,
      address: _address.text,
      category: _category,
      description: _description.text,
      latitude: _latitude,
      longitude: _longitude,
    );

    if (!mounted || !context.mounted) return;
    setState(() => _submitting = false);

    _showSuccessDialog(context, ticket);
  }

  void _showSuccessDialog(BuildContext context, Ticket ticket) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: BrandColor.success.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_rounded,
                size: 34, color: BrandColor.success),
          ),
          title: const Text(
            'Đã gửi yêu cầu hỗ trợ',
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Kỹ thuật viên sẽ liên hệ với bạn trong thời gian sớm nhất. '
                'Lưu lại mã phiếu để tra cứu tiến độ.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13.5, color: BrandColor.muted, height: 1.5),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: BrandColor.blueSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text(
                      'MÃ PHIẾU CỦA BẠN',
                      style: TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w800,
                        color: BrandColor.blue,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: SelectableText(
                            ticket.code,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: BrandColor.blue,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Sao chép mã phiếu',
                          onPressed: () {
                            Clipboard.setData(
                                ClipboardData(text: ticket.code));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Đã sao chép mã phiếu.')),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded,
                              size: 19, color: BrandColor.blue),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${ticket.category.label} · Gửi lúc ${formatDateTime(ticket.createdAt)}',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 12, color: BrandColor.muted),
              ),
              if (ticket.hasLocation) ...[
                const SizedBox(height: 4),
                const Text(
                  'Đã ghi nhận vị trí bạn ghim để kỹ thuật viên tìm đúng nhà.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: BrandColor.success),
                ),
              ],
            ],
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.go('/tra-cuu?ma=${ticket.code}');
              },
              child: const Text('Tra cứu ngay'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.go('/bao-hong');
              },
              child: const Text('Hoàn tất'),
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Widget phụ
// ---------------------------------------------------------------------------

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                        fontSize: 11.5, color: BrandColor.muted),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 19, color: BrandColor.muted),
          ],
        ),
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 5),
            child: Icon(Icons.circle, size: 5, color: BrandColor.orange),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 12.5, color: BrandColor.muted, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: BrandColor.ink),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: BrandColor.blue,
            ),
          ),
        ],
      ),
    );
  }
}
