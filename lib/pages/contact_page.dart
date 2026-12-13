import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/app_info.dart';
import '../core/links.dart';
import '../widgets/ui.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);

    return Column(
      children: [
        const PageHeader(
          eyebrow: 'Liên hệ',
          title: 'FPT Telecom Tuy Hòa',
          subtitle:
              'Ghé văn phòng, gọi hotline hoặc nhắn Zalo để được tư vấn gói cước, '
              'hỗ trợ kỹ thuật và thanh toán cước.',
        ),
        ContentBox(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: compact ? 26 : 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (compact) ...[
                  _InfoGrid(),
                  const SizedBox(height: 16),
                  _MapCard(compact: true),
                  const SizedBox(height: 16),
                  _ActionCard(),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(flex: 5, child: _InfoGrid()),
                      const SizedBox(width: 20),
                      Expanded(flex: 4, child: _MapCard(compact: false)),
                      const SizedBox(width: 20),
                      Expanded(flex: 3, child: _ActionCard()),
                    ],
                  ),
                const SizedBox(height: 44),
                const SectionHeading(
                  eyebrow: 'Ưu đãi',
                  title: 'Khuyến mãi tham khảo tại Tuy Hòa',
                  subtitle:
                      'Chương trình có thể thay đổi theo khu vực và thời điểm. '
                      'Nhân viên sẽ xác nhận lại khi liên hệ.',
                ),
                const SizedBox(height: 20),
                const _Promotions(),
                const SizedBox(height: 44),
                const SectionHeading(
                  eyebrow: 'Câu hỏi thường gặp',
                  title: 'Những điều khách hàng hay hỏi',
                ),
                const SizedBox(height: 16),
                const _FaqList(),
                const SizedBox(height: 40),
                _BottomCta(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Thông tin liên hệ
// ---------------------------------------------------------------------------

class _InfoGrid extends StatelessWidget {
  const _InfoGrid();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _InfoCard(
          icon: Icons.place_rounded,
          color: BrandColor.blue,
          title: 'Văn phòng giao dịch',
          value: AppInfo.address,
          actionLabel: 'Mở Google Maps',
          onTap: () => openExternal(AppInfo.mapUrl),
        ),
        const SizedBox(height: 12),
        _InfoCard(
          icon: Icons.call_rounded,
          color: BrandColor.orange,
          title: 'Hotline tư vấn & kỹ thuật',
          value: AppInfo.hotline,
          note: 'Hỗ trợ 24/7',
          actionLabel: 'Gọi ngay',
          onTap: () => openExternal('tel:${AppInfo.hotlineDial}'),
        ),
        const SizedBox(height: 12),
        _InfoCard(
          icon: Icons.chat_rounded,
          color: BrandColor.success,
          title: 'Zalo',
          value: AppInfo.zalo,
          actionLabel: 'Nhắn Zalo',
          onTap: () => openExternal(AppInfo.zaloUrl),
        ),
        const SizedBox(height: 12),
        _InfoCard(
          icon: Icons.mail_rounded,
          color: BrandColor.purple,
          title: 'Email',
          value: AppInfo.email,
          actionLabel: 'Gửi email',
          onTap: () => openExternal('mailto:${AppInfo.email}'),
        ),
        const SizedBox(height: 12),
        _InfoCard(
          icon: Icons.schedule_rounded,
          color: BrandColor.warning,
          title: 'Giờ làm việc',
          value: AppInfo.openingHours,
          note: AppInfo.sundayHours,
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    this.note,
    this.actionLabel,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final String? note;
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 21, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 12.5, color: BrandColor.muted),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    note!,
                    style: const TextStyle(
                        fontSize: 12, color: BrandColor.muted),
                  ),
                ],
                if (actionLabel != null) ...[
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            actionLabel!,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                          Icon(Icons.arrow_forward_rounded,
                              size: 14, color: color),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bản đồ
// ---------------------------------------------------------------------------

class _MapCard extends StatelessWidget {
  const _MapCard({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BrandColor.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: compact ? 170 : 240,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [BrandColor.blueSoft, Color(0xFFD6E8F8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _MapLinesPainter()),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: BrandColor.orange,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: BrandColor.orange.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.place_rounded,
                          color: Colors.white, size: 28),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Text(
                        'FPT Telecom Tuy Hòa',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: BrandColor.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Địa chỉ văn phòng',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  AppInfo.address,
                  style: TextStyle(
                      fontSize: 13, color: BrandColor.muted, height: 1.5),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => openExternal(AppInfo.mapUrl),
                    icon: const Icon(Icons.map_rounded, size: 18),
                    label: const Text('Chỉ đường'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    final thinRoad = Paint()
      ..color = BrandColor.blue.withValues(alpha: 0.12)
      ..strokeWidth = 3;

    final main = Path()
      ..moveTo(-10, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.5,
        size.width * 0.55,
        size.height * 0.58,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.66,
        size.width + 10,
        size.height * 0.36,
      );
    canvas.drawPath(main, road);

    for (var i = 1; i <= 3; i++) {
      final y = size.height * (0.2 * i);
      final path = Path()
        ..moveTo(-10, y)
        ..quadraticBezierTo(size.width * 0.45, y + 18, size.width + 10, y - 8);
      canvas.drawPath(path, thinRoad);
    }

    final vertical = Path()
      ..moveTo(size.width * 0.34, -10)
      ..lineTo(size.width * 0.42, size.height + 10);
    canvas.drawPath(vertical, thinRoad);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Hành động nhanh
// ---------------------------------------------------------------------------

class _ActionCard extends StatelessWidget {
  const _ActionCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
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
          const Icon(Icons.support_agent_rounded, color: Colors.white, size: 30),
          const SizedBox(height: 14),
          const Text(
            'Cần tư vấn nhanh?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Nhân viên FPT Tuy Hòa gọi lại trong 15 phút trong giờ làm việc.',
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => context.go('/dang-ky'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: BrandColor.blue,
              ),
              icon: const Icon(Icons.edit_note_rounded, size: 19),
              label: const Text('Đăng ký lắp đặt'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => openExternal('tel:${AppInfo.hotlineDial}'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
              ),
              icon: const Icon(Icons.call_rounded, size: 18),
              label: const Text('Gọi hotline'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.go('/bao-hong'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
              ),
              icon: const Icon(Icons.build_circle_outlined, size: 18),
              label: const Text('Báo hỏng'),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Khuyến mãi
// ---------------------------------------------------------------------------

class _Promotions extends StatelessWidget {
  const _Promotions();

  @override
  Widget build(BuildContext context) {
    const promos = [
      (
        Icons.card_giftcard_rounded,
        'Tặng 1 tháng cước',
        'Khi trả trước 12 tháng, áp dụng cho gói Internet và Combo.',
        BrandColor.orange,
      ),
      (
        Icons.router_rounded,
        'Miễn phí modem WiFi 6',
        'Trang bị modem 2 băng tần cho khách hàng đăng ký mới.',
        BrandColor.blue,
      ),
      (
        Icons.confirmation_number_rounded,
        'Voucher 100K – 200K',
        'Khi đóng trước 3 hoặc 6 tháng cước, tuỳ khu vực.',
        BrandColor.success,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 980
            ? 3
            : constraints.maxWidth >= 640
                ? 2
                : 1;
        final width = (constraints.maxWidth - 16 * (columns - 1)) / columns;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final promo in promos)
              SizedBox(
                width: width,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BrandColor.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: promo.$4.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(promo.$1, size: 21, color: promo.$4),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              promo.$2,
                              style: const TextStyle(
                                  fontSize: 14.5, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              promo.$3,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: BrandColor.muted,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// FAQ
// ---------------------------------------------------------------------------

class _FaqList extends StatelessWidget {
  const _FaqList();

  static const entries = [
    (
      'Thời gian lắp đặt mất bao lâu?',
      'Với khu vực đã có hạ tầng, FPT thường lắp trong 24 giờ sau khi xác nhận. '
          'Trường hợp cần kéo cáp mới có thể lâu hơn, nhân viên sẽ báo cụ thể khi gọi điện.',
    ),
    (
      'Đăng ký xong có phải trả tiền ngay không?',
      'Không. Hệ thống chỉ ghi nhận yêu cầu. Nhân viên liên hệ xác nhận, lắp đặt xong mới '
          'hướng dẫn thanh toán cước theo hợp đồng.',
    ),
    (
      'Tôi muốn đổi gói cước đã đăng ký?',
      'Bạn có thể đổi gói trước khi ký hợp đồng. Sau khi lắp, việc đổi gói được thực hiện '
          'theo quy định của FPT và có thể phát sinh phí.',
    ),
    (
      'Mất mạng thì báo hỏng ở đâu?',
      'Gửi phiếu tại mục “Báo hỏng – Hỗ trợ” để nhận mã BH-… và theo dõi tiến độ, hoặc gọi '
          'hotline 1900 6600 - 1800 6000 để được hỗ trợ 24/7.',
    ),
    (
      'Có xuất hoá đơn VAT cho doanh nghiệp không?',
      'Có. Khi đăng ký gói doanh nghiệp, vui lòng ghi chú nhu cầu hoá đơn trong phần ghi chú '
          'để nhân viên chuẩn bị hồ sơ hợp đồng.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: BrandColor.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++)
            Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 18),
                childrenPadding:
                    const EdgeInsets.fromLTRB(18, 0, 18, 16),
                title: Text(
                  entries[i].$1,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600),
                ),
                iconColor: BrandColor.blue,
                collapsedIconColor: BrandColor.muted,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      entries[i].$2,
                      style: const TextStyle(
                        fontSize: 13,
                        color: BrandColor.muted,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BottomCta extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 22 : 28),
      decoration: BoxDecoration(
        color: BrandColor.blueSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BrandColor.blue.withValues(alpha: 0.16)),
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _text(context),
                const SizedBox(height: 16),
                _buttons(context),
              ],
            )
          : Row(
              children: [
                Expanded(child: _text(context)),
                const SizedBox(width: 20),
                _buttons(context),
              ],
            ),
    );
  }

  Widget _text(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sẵn sàng lắp Internet FPT?',
          style: TextStyle(
            fontSize: isCompact(context) ? 19 : 22,
            fontWeight: FontWeight.w800,
            color: BrandColor.ink,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Đăng ký trực tuyến để giữ lịch hẹn và nhận mã đơn tra cứu ngay.',
          style: TextStyle(fontSize: 13, color: BrandColor.muted, height: 1.5),
        ),
      ],
    );
  }

  Widget _buttons(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        FilledButton(
          onPressed: () => context.go('/dang-ky'),
          child: const Text('Đăng ký ngay'),
        ),
        OutlinedButton(
          onPressed: () => context.go('/goi-cuoc'),
          child: const Text('Xem gói cước'),
        ),
      ],
    );
  }
}
