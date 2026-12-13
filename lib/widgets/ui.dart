import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/app_info.dart';
import '../core/formatters.dart';
import '../data/models.dart';

bool isCompact(BuildContext context) => MediaQuery.sizeOf(context).width < 760;

bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 1080;

int responsiveColumns(
  BuildContext context, {
  int wide = 3,
  int medium = 2,
  int compact = 1,
}) {
  final width = MediaQuery.sizeOf(context).width;
  if (width >= 1080) return wide;
  if (width >= 760) return medium;
  return compact;
}

/// Bọc nội dung trong khung tối đa 1180px và canh giữa.
class ContentBox extends StatelessWidget {
  const ContentBox({
    super.key,
    required this.child,
    this.maxWidth = 1180,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ??
              EdgeInsets.symmetric(horizontal: isCompact(context) ? 16 : 28),
          child: child,
        ),
      ),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.onTap, this.onDark = false});

  final VoidCallback? onTap;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final titleColor = onDark ? Colors.white : BrandColor.ink;
    final subtitleColor = onDark ? Colors.white70 : BrandColor.muted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: onDark ? Colors.white : BrandColor.blue,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                'FPT',
                style: TextStyle(
                  color: onDark ? BrandColor.blue : Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  letterSpacing: 0.4,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FPT Telecom',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.place_rounded,
                          size: 12, color: BrandColor.orange),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          AppInfo.branch,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.2,
                            fontWeight: FontWeight.w600,
                            color: subtitleColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.eyebrow,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(
            eyebrow!.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w800,
              color: BrandColor.orange,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Text(
              subtitle!,
              style: const TextStyle(color: BrandColor.muted, height: 1.5),
            ),
          ),
        ],
      ],
    );

    if (trailing == null) return heading;
    if (isCompact(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [heading, const SizedBox(height: 14), trailing!],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [Expanded(child: heading), trailing!],
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OrderStatusPill extends StatelessWidget {
  const OrderStatusPill({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) =>
      StatusPill(label: status.label, color: status.color);
}

class TicketStatusPill extends StatelessWidget {
  const TicketStatusPill({super.key, required this.status});

  final TicketStatus status;

  @override
  Widget build(BuildContext context) =>
      StatusPill(label: status.label, color: status.color);
}

class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueWidget,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? valueWidget;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: BrandColor.muted),
          const SizedBox(width: 10),
          SizedBox(
            width: 116,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: BrandColor.muted),
            ),
          ),
          Expanded(
            child: valueWidget ??
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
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
          horizontal: isCompact(context) ? 16 : 28,
          vertical: isCompact(context) ? 28 : 44,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (eyebrow != null) ...[
              Text(
                eyebrow!.toUpperCase(),
                style: const TextStyle(
                  color: Color(0xFFFFB37A),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 8),
            ],
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isCompact(context) ? 26 : 34,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Text(
                  subtitle!,
                  style: const TextStyle(color: Colors.white70, height: 1.5),
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(height: 18),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BrandColor.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 42, color: BrandColor.muted),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: BrandColor.muted, height: 1.5),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: 18),
            action!,
          ],
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.color = BrandColor.blue,
    this.footnote,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final String? footnote;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: BrandColor.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: BrandColor.muted),
            ),
            if (footnote != null) ...[
              const SizedBox(height: 6),
              Text(
                footnote!,
                style: const TextStyle(
                    fontSize: 12, color: BrandColor.muted, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class Money extends StatelessWidget {
  const Money({super.key, required this.value, this.size = 16, this.color});

  final int value;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      formatVnd(value),
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: color ?? BrandColor.blue,
        letterSpacing: -0.2,
      ),
    );
  }
}

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: BrandColor.blueDark,
      width: double.infinity,
      padding: const EdgeInsets.only(top: 40, bottom: 24),
      child: ContentBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isWide(context))
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: _brandColumn()),
                  Expanded(flex: 3, child: _productColumn(context)),
                  Expanded(flex: 3, child: _contactColumn(context)),
                  Expanded(flex: 3, child: _hoursColumn()),
                ],
              )
            else ...[
              _brandColumn(),
              const SizedBox(height: 28),
              _productColumn(context),
              const SizedBox(height: 24),
              _contactColumn(context),
              const SizedBox(height: 24),
              _hoursColumn(),
            ],
            const SizedBox(height: 28),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 16),
            const Text(
              '© 2026 FPT Telecom Tuy Hòa · Sản phẩm xây dựng phục vụ báo cáo thực tập, '
              'không phải website chính thức của FPT Telecom.',
              style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _brandColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BrandMark(onDark: true),
        const SizedBox(height: 14),
        const Text(
          AppInfo.tagline,
          style: TextStyle(color: Colors.white70, height: 1.6, fontSize: 13),
        ),
        const SizedBox(height: 10),
        Text(
          AppInfo.dataNote,
          style: const TextStyle(
              color: Colors.white38, fontSize: 12, height: 1.5),
        ),
      ],
    );
  }

  Widget _productColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _footerTitle('Dịch vụ'),
        _footerLink(context, 'Gói cước', '/goi-cuoc'),
        _footerLink(context, 'Đăng ký lắp đặt', '/dang-ky'),
        _footerLink(context, 'Tra cứu đơn hàng', '/tra-cuu'),
        _footerLink(context, 'Báo hỏng – Hỗ trợ', '/bao-hong'),
        _footerLink(context, 'Liên hệ', '/lien-he'),
      ],
    );
  }

  Widget _contactColumn(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _footerTitle('Liên hệ'),
        _footerInfo(Icons.place_rounded, AppInfo.address),
        _footerInfo(Icons.call_rounded, 'Hotline: ${AppInfo.hotline}'),
        _footerInfo(Icons.chat_rounded, 'Zalo: ${AppInfo.zalo}'),
        _footerInfo(Icons.mail_rounded, AppInfo.email),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => context.go('/admin/login'),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white70,
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 32),
            alignment: Alignment.centerLeft,
          ),
          child: const Text('Quản trị nội bộ →',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  Widget _hoursColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _footerTitle('Giờ làm việc'),
        _footerInfo(Icons.schedule_rounded, AppInfo.openingHours),
        _footerInfo(Icons.schedule_rounded, AppInfo.sundayHours),
        _footerInfo(Icons.support_agent_rounded, 'Hỗ trợ kỹ thuật 24/7'),
        _footerInfo(Icons.verified_rounded, 'Lắp đặt trong 24 giờ'),
      ],
    );
  }

  Widget _footerTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            letterSpacing: 1,
            fontWeight: FontWeight.w800,
          ),
        ),
      );

  Widget _footerLink(BuildContext context, String label, String path) {
    return InkWell(
      onTap: () => context.go(path),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 13.5),
        ),
      ),
    );
  }

  Widget _footerInfo(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: Colors.white54),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 13, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
