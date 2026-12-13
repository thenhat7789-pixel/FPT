import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_info.dart';
import '../core/formatters.dart';
import '../core/links.dart';
import '../data/store.dart';
import '../widgets/ui.dart';

class RegisterSuccessPage extends StatelessWidget {
  const RegisterSuccessPage({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final order = store.orderByCode(code);

    return ContentBox(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(
                    color: BrandColor.success.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded,
                      size: 40, color: BrandColor.success),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Đăng ký thành công!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Nhân viên FPT Tuy Hòa sẽ gọi xác nhận trong 15–30 phút (trong giờ làm việc). '
                  'Vui lòng lưu lại mã đơn bên dưới để tra cứu tiến độ.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: BrandColor.muted, height: 1.6),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: BrandColor.blueSoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: BrandColor.blue.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'MÃ ĐƠN CỦA BẠN',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w800,
                          color: BrandColor.blue,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: SelectableText(
                              code,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                                color: BrandColor.blue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Sao chép mã đơn',
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: code));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Đã sao chép mã đơn.')),
                              );
                            },
                            icon: const Icon(Icons.copy_rounded,
                                size: 20, color: BrandColor.blue),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (order != null)
                  Container(
                    width: double.infinity,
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
                            const Text(
                              'Thông tin đơn',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                            const Spacer(),
                            OrderStatusPill(status: order.status),
                          ],
                        ),
                        const SizedBox(height: 10),
                        InfoRow(
                          icon: Icons.inventory_2_outlined,
                          label: 'Gói cước',
                          value: order.packageName,
                        ),
                        InfoRow(
                          icon: Icons.payments_outlined,
                          label: 'Cước',
                          value: '${formatVnd(order.price)}/tháng',
                        ),
                        InfoRow(
                          icon: Icons.person_outline_rounded,
                          label: 'Khách hàng',
                          value: order.customerName,
                        ),
                        InfoRow(
                          icon: Icons.call_outlined,
                          label: 'Điện thoại',
                          value: order.phone,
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
                            value:
                                formatCoords(order.latitude!, order.longitude!),
                          ),
                        InfoRow(
                          icon: Icons.event_outlined,
                          label: 'Lịch hẹn',
                          value:
                              '${formatDate(order.appointmentDate)} · ${order.slot}',
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: BrandColor.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Các bước tiếp theo',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 12),
                      _NextStep(
                        number: '1',
                        text:
                            'Nhân viên gọi xác nhận thông tin và thời gian lắp đặt.',
                      ),
                      _NextStep(
                        number: '2',
                        text:
                            'Kỹ thuật viên tới lắp modem, kiểm tra tốc độ cùng bạn.',
                      ),
                      _NextStep(
                        number: '3',
                        text:
                            'Nghiệm thu, ký biên bản và hướng dẫn thanh toán cước.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => context.go('/tra-cuu?ma=$code'),
                      icon: const Icon(Icons.manage_search_rounded, size: 19),
                      label: const Text('Tra cứu đơn'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/'),
                      icon: const Icon(Icons.home_rounded, size: 18),
                      label: const Text('Về trang chủ'),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          openExternal('tel:${AppInfo.hotlineDial}'),
                      icon: const Icon(Icons.call_rounded, size: 18),
                      label: const Text('Gọi hotline'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NextStep extends StatelessWidget {
  const _NextStep({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: BrandColor.blueSoft,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: BrandColor.blue,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 13.5, height: 1.5)),
          ),
        ],
      ),
    );
  }
}
