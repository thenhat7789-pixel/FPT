import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_info.dart';
import '../core/links.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../widgets/package_card.dart';
import '../widgets/package_grid.dart';
import '../widgets/ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final featured = store.popularPackages.take(3).toList();

    return Column(
      children: [
        const _Hero(),
        const _StatsStrip(),
        ContentBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 56),
              if (featured.isNotEmpty) ...[
                SectionHeading(
                  eyebrow: 'Bảng giá tham khảo',
                  title: 'Gói cước được chọn nhiều nhất',
                  subtitle:
                      'Giá đã gồm ưu đãi theo chương trình. Bạn có thể đổi gói bất cứ lúc nào trước khi ký hợp đồng.',
                  trailing: TextButton(
                    onPressed: () => context.go('/goi-cuoc'),
                    child: const Text('Xem tất cả gói →'),
                  ),
                ),
                const SizedBox(height: 22),
                PackageGrid<PackageItem>(
                  packages: featured,
                  builder: (context, package) => PackageCard(
                    package: package,
                    onRegister: () =>
                        context.go('/dang-ky?goi=${package.id}'),
                  ),
                ),
                const SizedBox(height: 56),
              ],
              const SectionHeading(
                eyebrow: 'Quy trình',
                title: 'Đăng ký trong 2 phút, lắp trong 24 giờ',
                subtitle:
                    'Toàn bộ quy trình được ghi nhận trên hệ thống, khách hàng tra cứu được tiến độ bằng mã đơn.',
              ),
              const SizedBox(height: 22),
              const _ProcessSection(),
              const SizedBox(height: 56),
              const SectionHeading(
                eyebrow: 'Ưu đãi tại Tuy Hòa',
                title: 'Khuyến mãi đang áp dụng',
                subtitle:
                    'Chương trình có thể thay đổi theo khu vực. Nhân viên sẽ xác nhận lại khi gọi điện.',
              ),
              const SizedBox(height: 22),
              const _Promotions(),
              const SizedBox(height: 56),
              const SectionHeading(
                eyebrow: 'Sau khi lắp đặt',
                title: 'Tra cứu và báo hỏng ngay trên điện thoại',
                subtitle:
                    'Không cần gọi tổng đài, không phải chờ máy. Gửi yêu cầu và theo dõi trạng thái xử lý theo thời gian thực.',
              ),
              const SizedBox(height: 22),
              const _SupportCards(),
              const SizedBox(height: 56),
              const _CallToAction(),
              const SizedBox(height: 56),
            ],
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);

    final textBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: const Text(
            'FPT TELECOM · TUY HÒA · PHÚ YÊN CŨ',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Lắp Internet FPT\n'),
              TextSpan(
                text: 'trong ngày ',
                style: TextStyle(color: Theme.of(context).colorScheme.secondary),
              ),
              const TextSpan(text: 'tại Tuy Hòa'),
            ],
          ),
          style: TextStyle(
            color: Colors.white,
            fontSize: compact ? 34 : 48,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: const Text(
            'Chọn gói phù hợp, đặt lịch hẹn và nhận mã đơn ngay trên điện thoại. '
            'Không cần gọi điện, không phải chờ đợi.',
            style: TextStyle(color: Colors.white70, fontSize: 15.5, height: 1.6),
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: () => context.go('/dang-ky'),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: BrandColor.blue,
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              icon: const Icon(Icons.rocket_launch_rounded, size: 19),
              label: const Text('Đăng ký lắp đặt'),
            ),
            OutlinedButton.icon(
              onPressed: () => context.go('/tra-cuu'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                minimumSize: const Size(0, 52),
                padding: const EdgeInsets.symmetric(horizontal: 22),
              ),
              icon: const Icon(Icons.search_rounded, size: 19),
              label: const Text('Tra cứu đơn'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 18,
          runSpacing: 10,
          children: const [
            _TrustItem(Icons.bolt_rounded, 'Lắp trong 24 giờ'),
            _TrustItem(Icons.router_rounded, 'Modem WiFi 6'),
            _TrustItem(Icons.support_agent_rounded, 'Hỗ trợ 24/7'),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [BrandColor.blue, BrandColor.blueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: ContentBox(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 16 : 28,
          vertical: compact ? 34 : 58,
        ),
        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [textBlock, const SizedBox(height: 26), const _QuickCard()],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 6, child: textBlock),
                  const SizedBox(width: 44),
                  const Expanded(flex: 4, child: _QuickCard()),
                ],
              ),
      ),
    );
  }
}

class _TrustItem extends StatelessWidget {
  const _TrustItem(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color(0xFFFFB37A)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bạn cần gì hôm nay?',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Chọn nhanh dịch vụ bên dưới',
            style: TextStyle(fontSize: 12.5, color: BrandColor.muted),
          ),
          const SizedBox(height: 14),
          _QuickTile(
            icon: Icons.app_registration_rounded,
            title: 'Đăng ký lắp đặt',
            subtitle: 'Chọn gói và đặt lịch hẹn',
            color: BrandColor.blue,
            onTap: () => context.go('/dang-ky'),
          ),
          _QuickTile(
            icon: Icons.manage_search_rounded,
            title: 'Tra cứu đơn hàng',
            subtitle: 'Xem tiến độ lắp đặt',
            color: BrandColor.success,
            onTap: () => context.go('/tra-cuu'),
          ),
          _QuickTile(
            icon: Icons.build_circle_outlined,
            title: 'Báo hỏng – Hỗ trợ',
            subtitle: 'Gửi yêu cầu kỹ thuật',
            color: BrandColor.orange,
            onTap: () => context.go('/bao-hong'),
          ),
          const Divider(height: 22),
          InkWell(
            onTap: () => openExternal('tel:${AppInfo.hotlineDial}'),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: BrandColor.orangeSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.call_rounded,
                        size: 19, color: BrandColor.orange),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hotline miễn phí',
                          style:
                              TextStyle(fontSize: 11.5, color: BrandColor.muted),
                        ),
                        Text(
                          AppInfo.hotline,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: BrandColor.ink,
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
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: color),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    subtitle,
                    style:
                        const TextStyle(fontSize: 12, color: BrandColor.muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 20, color: BrandColor.muted),
          ],
        ),
      ),
    );
  }
}

class _StatsStrip extends StatelessWidget {
  const _StatsStrip();

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -22),
      child: ContentBox(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: BrandColor.border),
            boxShadow: [
              BoxShadow(
                color: BrandColor.blue.withValues(alpha: 0.07),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 620;
              const items = [
                _StatData('24h', 'Thời gian lắp đặt'),
                _StatData('1 Gbps', 'Tốc độ tối đa'),
                _StatData('~200', 'Kênh truyền hình'),
                _StatData('24/7', 'Hỗ trợ kỹ thuật'),
              ];
              if (compact) {
                return Wrap(
                  runSpacing: 18,
                  children: [
                    for (final item in items)
                      SizedBox(
                        width: (constraints.maxWidth - 16) / 2,
                        child: _StatItem(data: item),
                      ),
                  ],
                );
              }
              return Row(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    Expanded(child: _StatItem(data: items[i])),
                    if (i != items.length - 1)
                      Container(
                          width: 1, height: 34, color: BrandColor.border),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StatData {
  const _StatData(this.value, this.label);

  final String value;
  final String label;
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.data});

  final _StatData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          data.value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: BrandColor.blue,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          data.label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12.5, color: BrandColor.muted),
        ),
      ],
    );
  }
}

class _ProcessSection extends StatelessWidget {
  const _ProcessSection();

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('01', 'Chọn gói cước', 'So sánh tốc độ, giá và khuyến mãi của từng gói.'),
      ('02', 'Điền thông tin', 'Tên, số điện thoại, địa chỉ và ngày hẹn mong muốn.'),
      ('03', 'Nhận mã đơn', 'Hệ thống trả mã LH-… để tra cứu tiến độ.'),
      ('04', 'Kỹ thuật viên lắp đặt', 'Nhân viên gọi xác nhận và tới lắp đúng hẹn.'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 980
            ? 4
            : constraints.maxWidth >= 640
                ? 2
                : 1;
        final width = (constraints.maxWidth - 16 * (columns - 1)) / columns;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final step in steps)
              SizedBox(
                width: width,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BrandColor.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: BrandColor.blueSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          step.$1,
                          style: const TextStyle(
                            color: BrandColor.blue,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        step.$2,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        step.$3,
                        style: const TextStyle(
                            fontSize: 13, color: BrandColor.muted, height: 1.5),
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
        'Trang bị modem 2 băng tần, phù hợp nhà nhiều thiết bị.',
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
                                  height: 1.5),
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

class _SupportCards extends StatelessWidget {
  const _SupportCards();

  @override
  Widget build(BuildContext context) {
    final cards = [
      _SupportCard(
        icon: Icons.manage_search_rounded,
        title: 'Tra cứu trạng thái',
        description:
            'Nhập mã đơn và 4 số cuối số điện thoại để xem tiến độ lắp đặt hoặc xử lý sự cố.',
        actionLabel: 'Tra cứu ngay',
        color: BrandColor.blue,
        onTap: () => context.go('/tra-cuu'),
      ),
      _SupportCard(
        icon: Icons.build_circle_outlined,
        title: 'Gửi phiếu báo hỏng',
        description:
            'Mất mạng, mạng chậm, truyền hình lỗi… gửi yêu cầu và nhận mã phiếu để theo dõi.',
        actionLabel: 'Báo hỏng',
        color: BrandColor.orange,
        onTap: () => context.go('/bao-hong'),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        if (wide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cards[0]),
                const SizedBox(width: 16),
                Expanded(child: cards[1]),
              ],
            ),
          );
        }
        return Column(
          children: [
            cards[0],
            const SizedBox(height: 16),
            cards[1],
          ],
        );
      },
    );
  }
}

class _SupportCard extends StatelessWidget {
  const _SupportCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final String actionLabel;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 23, color: color),
          ),
          const SizedBox(height: 16),
          Text(title,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
                color: BrandColor.muted, fontSize: 13.5, height: 1.6),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: color,
              padding: EdgeInsets.zero,
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 17),
            label: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _CallToAction extends StatelessWidget {
  const _CallToAction();

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 22 : 32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [BrandColor.blue, BrandColor.blueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _text(context),
                const SizedBox(height: 18),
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
          'Cần tư vấn gói phù hợp?',
          style: TextStyle(
            color: Colors.white,
            fontSize: isCompact(context) ? 20 : 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Gọi hotline ${AppInfo.hotline} hoặc để lại thông tin, nhân viên FPT Tuy Hòa gọi lại trong 15 phút.',
          style: TextStyle(color: Colors.white70, height: 1.55, fontSize: 13.5),
        ),
      ],
    );
  }

  Widget _buttons(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        FilledButton.icon(
          onPressed: () => context.go('/dang-ky'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: BrandColor.blue,
          ),
          icon: const Icon(Icons.edit_note_rounded, size: 19),
          label: const Text('Để lại thông tin'),
        ),
        OutlinedButton.icon(
          onPressed: () => openExternal('tel:${AppInfo.hotlineDial}'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
          ),
          icon: const Icon(Icons.call_rounded, size: 18),
          label: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(AppInfo.hotline),
          ),
        ),
      ],
    );
  }
}
