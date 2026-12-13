import 'package:flutter/material.dart';

import '../core/app_info.dart';
import '../core/formatters.dart';
import '../data/models.dart';

class PackageCard extends StatelessWidget {
  const PackageCard({
    super.key,
    required this.package,
    required this.onRegister,
    this.onCompare,
    this.selectedForCompare = false,
  });

  final PackageItem package;
  final VoidCallback onRegister;
  final VoidCallback? onCompare;
  final bool selectedForCompare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selectedForCompare ? BrandColor.blue : BrandColor.border,
          width: selectedForCompare ? 1.6 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: BrandColor.blue.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: BrandColor.blueSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(package.type.icon, size: 13, color: BrandColor.blue),
                    const SizedBox(width: 5),
                    Text(
                      package.type.shortLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: BrandColor.blue,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (package.popular)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: BrandColor.orangeSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'PHỔ BIẾN',
                    style: TextStyle(
                      fontSize: 10.5,
                      letterSpacing: 0.4,
                      fontWeight: FontWeight.w800,
                      color: BrandColor.orange,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            package.name,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 19),
          ),
          const SizedBox(height: 8),
          if (package.speed.isNotEmpty)
            _metaRow(Icons.speed_rounded, package.speed),
          if (package.channels.isNotEmpty)
            _metaRow(Icons.live_tv_rounded, package.channels),
          if (package.device.isNotEmpty)
            _metaRow(Icons.router_rounded, package.device),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatVnd(package.price),
                    style: const TextStyle(
                      fontSize: 26,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      color: BrandColor.blue,
                      letterSpacing: -0.6,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Text(
                  '/tháng',
                  style: TextStyle(fontSize: 12.5, color: BrandColor.muted),
                ),
              ),
            ],
          ),
          if (package.hasDiscount) ...[
            const SizedBox(height: 4),
            Text(
              'Giá gốc ${formatVnd(package.originalPrice!)}',
              style: const TextStyle(
                fontSize: 12.5,
                color: BrandColor.muted,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1),
          ),
          ...package.perks.take(3).map(_perk),
          if (package.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              package.note,
              style: const TextStyle(
                fontSize: 12,
                color: BrandColor.muted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 18),
          if (onCompare != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: onCompare,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        selectedForCompare
                            ? Icons.check_box_rounded
                            : Icons.check_box_outline_blank_rounded,
                        size: 18,
                        color: selectedForCompare
                            ? BrandColor.blue
                            : BrandColor.muted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        selectedForCompare ? 'Đã chọn so sánh' : 'Thêm vào so sánh',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: selectedForCompare
                              ? BrandColor.blue
                              : BrandColor.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onRegister,
              child: const Text('Đăng ký gói này'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: BrandColor.muted),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: BrandColor.ink),
            ),
          ),
        ],
      ),
    );
  }

  Widget _perk(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_rounded,
              size: 15, color: BrandColor.success),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
