import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../core/formatters.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import '../../shell/admin_shell.dart';
import '../../widgets/ui.dart';

class AdminPackagesPage extends StatelessWidget {
  const AdminPackagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final packages = [...store.packages]
      ..sort((a, b) => a.sort.compareTo(b.sort));
    final activeCount = packages.where((p) => p.active).length;

    return AdminBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            eyebrow: 'Gói cước',
            title: 'Quản lý bảng giá',
            subtitle:
                'Thêm, sửa hoặc tạm ẩn gói cước. Gói bị ẩn sẽ không hiển thị cho khách hàng '
                'nhưng vẫn giữ trong lịch sử đơn cũ.',
            trailing: FilledButton.icon(
              onPressed: () => _openEditor(context),
              icon: const Icon(Icons.add_rounded, size: 19),
              label: const Text('Thêm gói cước'),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _StatChip(
                icon: Icons.inventory_2_rounded,
                label: 'Tổng số gói',
                value: '${packages.length}',
                color: BrandColor.blue,
              ),
              _StatChip(
                icon: Icons.visibility_rounded,
                label: 'Đang hiển thị',
                value: '$activeCount',
                color: BrandColor.success,
              ),
              _StatChip(
                icon: Icons.visibility_off_rounded,
                label: 'Đang ẩn',
                value: '${packages.length - activeCount}',
                color: BrandColor.muted,
              ),
            ],
          ),
          const SizedBox(height: 20),
          for (final type in PackageType.values) ...[
            if (packages.any((p) => p.type == type)) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 8, top: 4),
                child: Row(
                  children: [
                    Icon(type.icon, size: 18, color: BrandColor.blue),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        type.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '(${packages.where((p) => p.type == type).length})',
                      style: const TextStyle(
                          fontSize: 12, color: BrandColor.muted),
                    ),
                  ],
                ),
              ),
              for (final package in packages.where((p) => p.type == type)) ...[
                _PackageTile(
                  package: package,
                  onEdit: () => _openEditor(context, package: package),
                  onDelete: () => _confirmDelete(context, package),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 14),
            ],
          ],
          if (packages.isEmpty)
            EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Chưa có gói cước nào',
              message: 'Thêm gói đầu tiên để hiển thị trên trang khách hàng.',
              action: FilledButton.icon(
                onPressed: () => _openEditor(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Thêm gói cước'),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openEditor(BuildContext context,
      {PackageItem? package}) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _PackageEditorDialog(package: package),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, PackageItem package) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xoá gói cước?'),
        content: Text(
          'Gói "${package.name}" sẽ bị xoá khỏi hệ thống. Các đơn cũ vẫn giữ nguyên '
          'tên và giá đã lưu. Bạn có chắc chắn?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: BrandColor.danger),
            child: const Text('Xoá'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<Store>().deletePackage(package.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã xoá gói ${package.name}.')),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: BrandColor.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: BrandColor.muted),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dòng gói cước
// ---------------------------------------------------------------------------

class _PackageTile extends StatelessWidget {
  const _PackageTile({
    required this.package,
    required this.onEdit,
    required this.onDelete,
  });

  final PackageItem package;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final store = context.read<Store>();
    final compact = isCompact(context);

    final leading = Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: package.active
            ? BrandColor.blueSoft
            : BrandColor.background,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(
        package.type.icon,
        size: 21,
        color: package.active ? BrandColor.blue : BrandColor.muted,
      ),
    );

    final title = Row(
      children: [
        Flexible(
          child: Text(
            package.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: package.active ? BrandColor.ink : BrandColor.muted,
              decoration: package.active ? null : TextDecoration.lineThrough,
            ),
          ),
        ),
        if (package.popular) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: BrandColor.orangeSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Nổi bật',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: BrandColor.orange,
              ),
            ),
          ),
        ],
        if (!package.active) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: BrandColor.background,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: BrandColor.border),
            ),
            child: const Text(
              'Đang ẩn',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: BrandColor.muted,
              ),
            ),
          ),
        ],
      ],
    );

    final details = Text(
      [
        if (package.speed.isNotEmpty) package.speed,
        if (package.channels.isNotEmpty) package.channels,
        if (package.device.isNotEmpty) package.device,
      ].join(' · '),
      maxLines: compact ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 12, color: BrandColor.muted),
    );

    final price = Column(
      crossAxisAlignment:
          compact ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text(
          '${formatVnd(package.price)}/tháng',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: package.active ? BrandColor.blue : BrandColor.muted,
          ),
        ),
        if (package.originalPrice != null)
          Text(
            formatVnd(package.originalPrice!),
            style: const TextStyle(
              fontSize: 11,
              color: BrandColor.muted,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );

    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: package.active ? 'Tạm ẩn gói' : 'Hiển thị gói',
          child: Switch(
            value: package.active,
            activeThumbColor: BrandColor.blue,
            onChanged: (_) => store.togglePackageActive(package.id),
          ),
        ),
        IconButton(
          tooltip: 'Sửa gói cước',
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined, size: 19),
        ),
        IconButton(
          tooltip: 'Xoá gói cước',
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline_rounded,
              size: 19, color: BrandColor.danger),
        ),
      ],
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BrandColor.border),
      ),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    leading,
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          title,
                          const SizedBox(height: 3),
                          details,
                          const SizedBox(height: 6),
                          price,
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Text(
                      'Trạng thái',
                      style: TextStyle(
                          fontSize: 11.5, color: BrandColor.muted),
                    ),
                    const Spacer(),
                    controls,
                  ],
                ),
              ],
            )
          : Row(
              children: [
                leading,
                const SizedBox(width: 12),
                Expanded(
                  flex: 28,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title,
                      const SizedBox(height: 3),
                      details,
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                price,
                const SizedBox(width: 10),
                controls,
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hộp thoại thêm / sửa
// ---------------------------------------------------------------------------

class _PackageEditorDialog extends StatefulWidget {
  const _PackageEditorDialog({this.package});

  final PackageItem? package;

  @override
  State<_PackageEditorDialog> createState() => _PackageEditorDialogState();
}

class _PackageEditorDialogState extends State<_PackageEditorDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _originalPrice;
  late final TextEditingController _speed;
  late final TextEditingController _channels;
  late final TextEditingController _device;
  late final TextEditingController _perks;
  late final TextEditingController _note;

  late PackageType _type;
  late bool _popular;
  late bool _active;
  bool _saving = false;

  bool get _isEditing => widget.package != null;

  @override
  void initState() {
    super.initState();
    final package = widget.package;
    _name = TextEditingController(text: package?.name ?? '');
    _price = TextEditingController(
        text: package == null ? '' : '${package.price}');
    _originalPrice = TextEditingController(
        text: package?.originalPrice == null
            ? ''
            : '${package!.originalPrice}');
    _speed = TextEditingController(text: package?.speed ?? '');
    _channels = TextEditingController(text: package?.channels ?? '');
    _device = TextEditingController(text: package?.device ?? '');
    _perks = TextEditingController(text: package?.perks.join('\n') ?? '');
    _note = TextEditingController(text: package?.note ?? '');
    _type = package?.type ?? PackageType.internet;
    _popular = package?.popular ?? false;
    _active = package?.active ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _originalPrice.dispose();
    _speed.dispose();
    _channels.dispose();
    _device.dispose();
    _perks.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Sửa gói cước' : 'Thêm gói cước'),
      contentPadding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
      actionsPadding: const EdgeInsets.fromLTRB(22, 10, 22, 16),
      content: SizedBox(
        width: 620,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Thông tin cơ bản'),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Tên gói *',
                    hintText: 'VD: Internet Giga',
                  ),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty
                          ? 'Vui lòng nhập tên gói'
                          : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<PackageType>(
                  initialValue: _type,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Loại gói *'),
                  items: [
                    for (final type in PackageType.values)
                      DropdownMenuItem(
                        value: type,
                        child: Row(
                          children: [
                            Icon(type.icon, size: 18,
                                color: BrandColor.muted),
                            const SizedBox(width: 8),
                            Flexible(child: Text(type.label)),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _type = value);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _price,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Giá hiện tại (đ/tháng) *',
                          hintText: '195000',
                        ),
                        validator: (value) {
                          final number = int.tryParse(
                              (value ?? '').replaceAll(RegExp(r'\D'), ''));
                          if (number == null || number <= 0) {
                            return 'Nhập giá hợp lệ';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _originalPrice,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Giá gốc (không bắt buộc)',
                          hintText: '320000',
                        ),
                        validator: (value) {
                          final text =
                              (value ?? '').replaceAll(RegExp(r'\D'), '');
                          if (text.isEmpty) return null;
                          final number = int.tryParse(text);
                          if (number == null || number <= 0) {
                            return 'Giá gốc không hợp lệ';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _speed,
                  decoration: const InputDecoration(
                    labelText: 'Tốc độ',
                    hintText: '300 Mbps / 1 Gbps',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _channels,
                  decoration: const InputDecoration(
                    labelText: 'Kênh truyền hình',
                    hintText: 'Gần 200 kênh truyền hình',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _device,
                  decoration: const InputDecoration(
                    labelText: 'Thiết bị đi kèm',
                    hintText: 'Modem WiFi 6 2 băng tần',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _perks,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Quyền lợi (mỗi dòng một ý)',
                    hintText:
                        'Lắp đặt nhanh trong ngày\nTặng 1 tháng cước\nHỗ trợ 24/7',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _note,
                  decoration: const InputDecoration(
                    labelText: 'Ghi chú hiển thị',
                    hintText: 'VD: Trả góp thiết bị 333.333đ/tháng',
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  value: _active,
                  onChanged: (value) => setState(() => _active = value),
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: BrandColor.blue,
                  title: const Text(
                    'Hiển thị cho khách hàng',
                    style: TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Tắt để tạm ẩn gói khỏi trang đăng ký.',
                    style: TextStyle(fontSize: 12, color: BrandColor.muted),
                  ),
                ),
                SwitchListTile(
                  value: _popular,
                  onChanged: (value) => setState(() => _popular = value),
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: BrandColor.orange,
                  title: const Text(
                    'Gói nổi bật',
                    style: TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Hiển thị ở khu vực gói được chọn nhiều trên trang chủ.',
                    style: TextStyle(fontSize: 12, color: BrandColor.muted),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Huỷ'),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: const Icon(Icons.save_rounded, size: 18),
          label: Text(_saving ? 'Đang lưu…' : 'Lưu gói cước'),
        ),
      ],
    );
  }

  Widget _label(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 10.5,
        letterSpacing: 0.8,
        fontWeight: FontWeight.w800,
        color: BrandColor.muted,
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    final store = context.read<Store>();
    final originalPriceText =
        _originalPrice.text.replaceAll(RegExp(r'\D'), '');
    final perks = _perks.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final existing = widget.package;
    final package = PackageItem(
      id: existing?.id ??
          'goi-${DateTime.now().millisecondsSinceEpoch.toString()}',
      name: _name.text.trim(),
      type: _type,
      price: int.parse(_price.text.replaceAll(RegExp(r'\D'), '')),
      originalPrice: originalPriceText.isEmpty
          ? null
          : int.parse(originalPriceText),
      speed: _speed.text.trim(),
      channels: _channels.text.trim(),
      device: _device.text.trim(),
      perks: perks,
      note: _note.text.trim(),
      popular: _popular,
      active: _active,
      sort: existing?.sort ??
          (store.packages.isEmpty
              ? 1
              : store.packages
                      .map((p) => p.sort)
                      .reduce((a, b) => a > b ? a : b) +
                  1),
    );

    await store.upsertPackage(package);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = false);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(_isEditing
            ? 'Đã cập nhật gói ${package.name}.'
            : 'Đã thêm gói ${package.name}.'),
      ),
    );
  }
}
