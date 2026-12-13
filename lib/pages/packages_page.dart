import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/app_info.dart';
import '../core/formatters.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../widgets/package_card.dart';
import '../widgets/package_grid.dart';
import '../widgets/ui.dart';

class PackagesPage extends StatefulWidget {
  const PackagesPage({super.key});

  @override
  State<PackagesPage> createState() => _PackagesPageState();
}

class _PackagesPageState extends State<PackagesPage> {
  PackageType? _type;
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final packages = (_type == null ? store.activePackages : store.packagesOf(_type!))
        .toList();
    final selectedPackages = packages
        .where((p) => _selected.contains(p.id))
        .toList(growable: false);

    return Column(
      children: [
        PageHeader(
          eyebrow: 'Bảng giá',
          title: 'Gói cước FPT tại Tuy Hòa',
          subtitle:
              'Internet, Combo truyền hình, gói doanh nghiệp và camera. '
              '${AppInfo.dataNote}',
        ),
        ContentBox(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _filterBar(context, store, selectedPackages.length),
                const SizedBox(height: 22),
                if (packages.isEmpty)
                  const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'Chưa có gói cước trong nhóm này',
                    message:
                        'Quản trị viên có thể thêm gói mới trong phần Quản trị → Gói cước.',
                  )
                else
                  PackageGrid<PackageItem>(
                    packages: packages,
                    builder: (context, package) => PackageCard(
                      package: package,
                      selectedForCompare: _selected.contains(package.id),
                      onCompare: () => _toggleCompare(package),
                      onRegister: () =>
                          context.go('/dang-ky?goi=${package.id}'),
                    ),
                  ),
                const SizedBox(height: 28),
                _pricingNote(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _filterBar(BuildContext context, Store store, int compareCount) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final chips = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chip('Tất cả', _type == null,
                () => setState(() => _type = null)),
            for (final type in PackageType.values)
              _chip(
                type.shortLabel,
                _type == type,
                () => setState(() => _type = type),
                count: store.packagesOf(type).length,
              ),
          ],
        );

        if (constraints.maxWidth < 760) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              chips,
              const SizedBox(height: 12),
              _compareButton(context, compareCount),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: chips),
            const SizedBox(width: 12),
            _compareButton(context, compareCount),
          ],
        );
      },
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap, {int? count}) {
    return ChoiceChip(
      label: Text(
        count == null ? label : '$label ($count)',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : BrandColor.ink,
        ),
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: Colors.white,
      selectedColor: BrandColor.blue,
      side: BorderSide(color: selected ? BrandColor.blue : BrandColor.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
    );
  }

  Widget _compareButton(BuildContext context, int count) {
    return OutlinedButton.icon(
      onPressed: count >= 2
          ? () => _showCompare(context,
              _selected
                  .map((id) => context.read<Store>().packageById(id))
                  .whereType<PackageItem>()
                  .toList())
          : null,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      icon: const Icon(Icons.compare_arrows_rounded, size: 18),
      label: Text(count == 0 ? 'So sánh gói' : 'So sánh ($count)'),
    );
  }

  void _toggleCompare(PackageItem package) {
    setState(() {
      if (_selected.contains(package.id)) {
        _selected.remove(package.id);
        return;
      }
      if (_selected.length >= 3) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Chỉ so sánh tối đa 3 gói. Bỏ chọn bớt một gói trước.'),
          ),
        );
        return;
      }
      _selected.add(package.id);
    });
  }

  void _showCompare(BuildContext context, List<PackageItem> items) {
    if (items.length < 2) return;
    showDialog<void>(
      context: context,
      builder: (context) => _CompareDialog(packages: items),
    );
  }

  Widget _pricingNote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BrandColor.blueSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 18, color: BrandColor.blue),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${AppInfo.dataNote} Giá đã bao gồm 10% VAT theo bảng giá công bố. '
              'Phí hoà mạng áp dụng khi đóng cước hàng tháng; miễn phí khi trả trước 3–12 tháng theo chương trình.',
              style: const TextStyle(
                  fontSize: 12.5, color: BrandColor.blue, height: 1.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompareDialog extends StatelessWidget {
  const _CompareDialog({required this.packages});

  final List<PackageItem> packages;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('So sánh gói cước'),
      content: SizedBox(
        width: 760,
        child: SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              defaultColumnWidth: const FixedColumnWidth(190),
              border: TableBorder.all(color: BrandColor.border),
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: BrandColor.blueSoft),
                  children: [
                    _cell('Tiêu chí', bold: true),
                    for (final package in packages)
                      _cell(package.name, bold: true),
                  ],
                ),
                TableRow(children: [
                  _cell('Giá / tháng'),
                  for (final package in packages)
                    _cell(formatVnd(package.price),
                        color: BrandColor.blue, bold: true),
                ]),
                TableRow(children: [
                  _cell('Giá gốc'),
                  for (final package in packages)
                    _cell(package.originalPrice == null
                        ? '—'
                        : formatVnd(package.originalPrice!)),
                ]),
                TableRow(children: [
                  _cell('Tốc độ'),
                  for (final package in packages)
                    _cell(package.speed.isEmpty ? '—' : package.speed),
                ]),
                TableRow(children: [
                  _cell('Truyền hình'),
                  for (final package in packages)
                    _cell(package.channels.isEmpty ? '—' : package.channels),
                ]),
                TableRow(children: [
                  _cell('Thiết bị'),
                  for (final package in packages)
                    _cell(package.device.isEmpty ? '—' : package.device),
                ]),
                TableRow(children: [
                  _cell('Ưu đãi'),
                  for (final package in packages)
                    _cell(package.perks.join('\n')),
                ]),
                TableRow(children: [
                  _cell('Phù hợp'),
                  for (final package in packages)
                    _cell(package.type.description),
                ]),
                TableRow(children: [
                  _cell(''),
                  for (final package in packages)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            context.go('/dang-ky?goi=${package.id}');
                          },
                          child: const Text('Đăng ký'),
                        ),
                      ),
                    ),
                ]),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Đóng'),
        ),
      ],
    );
  }

  Widget _cell(String text, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          height: 1.45,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          color: color ?? BrandColor.ink,
        ),
      ),
    );
  }
}
