import 'package:flutter/material.dart';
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

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _note = TextEditingController();

  int _step = 0;
  String? _packageId;
  String? _ward;
  DateTime? _date;
  String _slot = kAppointmentSlots.first;
  double? _latitude;
  double? _longitude;
  bool _agree = false;
  bool _submitting = false;
  bool _readQuery = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_readQuery) return;
    _readQuery = true;

    final query = GoRouterState.of(context).uri.queryParameters;
    final id = query['goi'];
    if (id == null) return;

    final package = context.read<Store>().packageById(id);
    if (package != null && package.active) {
      _packageId = package.id;
      _step = 1;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  PackageItem? get _package {
    final id = _packageId;
    if (id == null) return null;
    return context.read<Store>().packageById(id);
  }

  @override
  Widget build(BuildContext context) {
    final package = _package;
    final compact = isCompact(context);

    return Column(
      children: [
        const PageHeader(
          eyebrow: 'Đăng ký lắp đặt',
          title: 'Đăng ký dịch vụ trong 2 phút',
          subtitle:
              'Điền thông tin để nhân viên FPT Tuy Hòa gọi xác nhận và hẹn lịch lắp đặt. '
              'Bạn sẽ nhận được mã đơn để tra cứu tiến độ.',
        ),
        ContentBox(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFormCard(context, package),
                      const SizedBox(height: 16),
                      _buildSummaryCard(context, package),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 7, child: _buildFormCard(context, package)),
                      const SizedBox(width: 20),
                      Expanded(flex: 4, child: _buildSummaryCard(context, package)),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------
  // Thẻ biểu mẫu
  // -------------------------------------------------------------------

  Widget _buildFormCard(BuildContext context, PackageItem? package) {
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
          _StepIndicator(step: _step),
          const SizedBox(height: 22),
          if (_step == 0) _buildPackageStep(context),
          if (_step == 1) _buildInfoStep(context),
          if (_step == 2) _buildReviewStep(context, package),
          const SizedBox(height: 22),
          Row(
            children: [
              if (_step > 0)
                TextButton.icon(
                  onPressed: _submitting
                      ? null
                      : () => setState(() => _step -= 1),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Quay lại'),
                ),
              const Spacer(),
              if (_step < 2)
                FilledButton(
                  onPressed: () => _next(context),
                  child: Text(_step == 0 ? 'Tiếp tục' : 'Xem lại thông tin'),
                )
              else
                FilledButton.icon(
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
                      : const Icon(Icons.check_rounded, size: 18),
                  label: Text(_submitting ? 'Đang gửi…' : 'Gửi đăng ký'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPackageStep(BuildContext context) {
    final store = context.watch<Store>();
    final hasSelection = _packageId != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Chọn gói cước',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Bạn có thể đổi gói sau khi nhân viên gọi xác nhận.',
          style: TextStyle(fontSize: 13, color: BrandColor.muted),
        ),
        const SizedBox(height: 16),
        for (final type in PackageType.values)
          if (store.packagesOf(type).isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 8),
              child: Text(
                type.label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11.5,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w800,
                  color: BrandColor.muted,
                ),
              ),
            ),
            for (final package in store.packagesOf(type))
              _PackageOption(
                package: package,
                selected: _packageId == package.id,
                onTap: () => setState(() => _packageId = package.id),
              ),
          ],
        if (!hasSelection) ...[
          const SizedBox(height: 10),
          const Text(
            'Vui lòng chọn một gói để tiếp tục.',
            style: TextStyle(fontSize: 12.5, color: BrandColor.danger),
          ),
        ],
      ],
    );
  }

  Widget _buildInfoStep(BuildContext context) {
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
      decoration: const InputDecoration(
        labelText: 'Số điện thoại *',
        hintText: '09xx xxx xxx',
        prefixIcon: Icon(Icons.call_outlined),
      ),
      validator: validatePhone,
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin khách hàng',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'Thông tin chỉ dùng để liên hệ và lắp đặt, không dùng cho mục đích khác.',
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
              labelText: 'Địa chỉ lắp đặt *',
              hintText: 'Số nhà, đường, tổ dân phố',
              prefixIcon: Icon(Icons.home_outlined),
            ),
            validator: validateAddress,
          ),
          const SizedBox(height: 12),
          LocationField(
            latitude: _latitude,
            longitude: _longitude,
            label: 'Ghim vị trí lắp đặt (khuyến khích)',
            hint:
                'Ghim đúng nhà giúp kỹ thuật viên tới nhanh hơn, nhất là nhà trong hẻm hoặc kiệt nhỏ.',
            dialogTitle: 'Ghim vị trí lắp đặt',
            onChanged: _onLocationChanged,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _ward,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Phường / xã *',
              prefixIcon: Icon(Icons.map_outlined),
            ),
            hint: const Text('Chọn phường/xã'),
            items: [
              for (final ward in kTuyHoaWards)
                DropdownMenuItem(value: ward, child: Text(ward)),
            ],
            onChanged: (value) => setState(() => _ward = value),
          ),
          const SizedBox(height: 14),
          _DateField(
            date: _date,
            onTap: _pickDate,
          ),
          const SizedBox(height: 14),
          const Text(
            'Khung giờ mong muốn',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final slot in kAppointmentSlots)
                ChoiceChip(
                  label: Text(slot, style: const TextStyle(fontSize: 12.5)),
                  selected: _slot == slot,
                  onSelected: (_) => setState(() => _slot = slot),
                  showCheckmark: false,
                  selectedColor: BrandColor.blueSoft,
                  side: BorderSide(
                    color: _slot == slot ? BrandColor.blue : BrandColor.border,
                  ),
                  labelStyle: TextStyle(
                    color: _slot == slot ? BrandColor.blue : BrandColor.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _note,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Ghi chú (không bắt buộc)',
              hintText: 'VD: nhà trong hẻm, gọi trước 15 phút…',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep(BuildContext context, PackageItem? package) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Xem lại thông tin',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Kiểm tra kỹ số điện thoại và địa chỉ trước khi gửi.',
          style: TextStyle(fontSize: 13, color: BrandColor.muted),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: BrandColor.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              InfoRow(
                icon: Icons.inventory_2_outlined,
                label: 'Gói cước',
                value: package?.name ?? '—',
              ),
              InfoRow(
                icon: Icons.payments_outlined,
                label: 'Cước',
                value: package == null ? '—' : '${formatVnd(package.price)}/tháng',
              ),
              InfoRow(
                icon: Icons.person_outline_rounded,
                label: 'Họ tên',
                value: _name.text.trim(),
              ),
              InfoRow(
                icon: Icons.call_outlined,
                label: 'Điện thoại',
                value: normalizePhone(_phone.text),
              ),
              InfoRow(
                icon: Icons.home_outlined,
                label: 'Địa chỉ',
                value: '${_address.text.trim()}, ${_ward ?? '—'}',
              ),
              if (_latitude != null && _longitude != null)
                InfoRow(
                  icon: Icons.place_outlined,
                  label: 'Vị trí đã ghim',
                  value: formatCoords(_latitude!, _longitude!),
                ),
              InfoRow(
                icon: Icons.event_outlined,
                label: 'Ngày hẹn',
                value: _date == null ? '—' : formatDate(_date!),
              ),
              InfoRow(
                icon: Icons.schedule_outlined,
                label: 'Khung giờ',
                value: _slot,
              ),
              if (_note.text.trim().isNotEmpty)
                InfoRow(
                  icon: Icons.sticky_note_2_outlined,
                  label: 'Ghi chú',
                  value: _note.text.trim(),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: BrandColor.orangeSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded,
                  size: 18, color: BrandColor.orange),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Hệ thống không thu tiền trực tuyến. Nhân viên FPT sẽ liên hệ xác nhận và '
                  'hướng dẫn thanh toán sau khi lắp đặt.',
                  style: TextStyle(
                      fontSize: 12.5, color: BrandColor.ink, height: 1.5),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          value: _agree,
          onChanged: (value) => setState(() => _agree = value ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          activeColor: BrandColor.blue,
          title: const Text(
            'Tôi đồng ý để FPT Telecom liên hệ và xử lý thông tin cá nhân cho mục đích lắp đặt dịch vụ.',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------
  // Thẻ tóm tắt
  // -------------------------------------------------------------------

  Widget _buildSummaryCard(BuildContext context, PackageItem? package) {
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
            'Đơn đăng ký của bạn',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          if (package == null)
            const Text(
              'Chưa chọn gói cước. Chọn gói ở bước 1 để xem tóm tắt.',
              style: TextStyle(fontSize: 13, color: BrandColor.muted),
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: BrandColor.blueSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(package.type.icon, size: 18, color: BrandColor.blue),
                      const SizedBox(width: 6),
                      Text(
                        package.type.shortLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: BrandColor.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    package.name,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatVnd(package.price),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: BrandColor.blue,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 2),
                        child: Text('/tháng',
                            style: TextStyle(
                                fontSize: 12, color: BrandColor.muted)),
                      ),
                    ],
                  ),
                  if (package.speed.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      package.speed,
                      style: const TextStyle(
                          fontSize: 12.5, color: BrandColor.muted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            ...package.perks.take(3).map(
                  (perk) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            size: 15, color: BrandColor.success),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(perk,
                              style: const TextStyle(
                                  fontSize: 12.5, height: 1.45)),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
          const Divider(height: 26),
          InkWell(
            onTap: () => openExternal('tel:${AppInfo.hotlineDial}'),
            child: Row(
              children: [
                const Icon(Icons.support_agent_rounded,
                    size: 20, color: BrandColor.orange),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cần hỗ trợ chọn gói?',
                        style: TextStyle(
                            fontSize: 12.5, color: BrandColor.muted),
                      ),
                      Text(
                        AppInfo.hotline,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: BrandColor.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Thông tin của bạn được bảo mật và chỉ dùng để liên hệ lắp đặt.',
            style: TextStyle(fontSize: 11.5, color: BrandColor.muted, height: 1.5),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  // Xử lý
  // -------------------------------------------------------------------

  void _onLocationChanged(LocationPick? pick) {
    setState(() {
      _latitude = pick?.latitude;
      _longitude = pick?.longitude;
    });

    final suggestion = pick?.address;
    if (suggestion == null || suggestion.trim().isEmpty) return;
    if (_address.text.trim().isNotEmpty) return;

    _address.text = firstAddressLine(suggestion);
    if (_ward != null) return;

    final lower = suggestion.toLowerCase();
    for (final ward in kTuyHoaWards) {
      if (ward == 'Khu vực khác') continue;
      final core = ward.replaceFirst(RegExp(r'^(Phường|Xã)\s+'), '');
      final matchesFull = lower.contains(ward.toLowerCase());
      final matchesCore =
          core.length > 3 && lower.contains(core.toLowerCase());
      if (matchesFull || matchesCore) {
        setState(() => _ward = ward);
        break;
      }
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
      helpText: 'Chọn ngày hẹn lắp đặt',
      cancelText: 'Huỷ',
      confirmText: 'Chọn',
    );
    if (!mounted || picked == null) return;
    setState(() => _date = picked);
  }

  void _next(BuildContext context) {
    if (_step == 0) {
      if (_packageId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng chọn gói cước trước khi tiếp tục.')),
        );
        return;
      }
      setState(() => _step = 1);
      return;
    }

    if (_step == 1) {
      final valid = _formKey.currentState?.validate() ?? false;
      if (_ward == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng chọn phường/xã.')),
        );
        return;
      }
      if (_date == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng chọn ngày hẹn lắp đặt.')),
        );
        return;
      }
      if (!valid) return;
      setState(() => _step = 2);
    }
  }

  Future<void> _submit(BuildContext context) async {
    final package = _package;
    if (package == null || _date == null || _ward == null) return;

    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Vui lòng đồng ý để FPT liên hệ và xử lý thông tin.')),
      );
      return;
    }

    setState(() => _submitting = true);
    final store = context.read<Store>();
    final order = await store.createOrder(
      package: package,
      customerName: _name.text,
      phone: _phone.text,
      address: _address.text,
      ward: _ward!,
      appointmentDate: _date!,
      slot: _slot,
      note: _note.text,
      latitude: _latitude,
      longitude: _longitude,
    );

    if (!mounted || !context.mounted) return;
    context.go('/dang-ky/thanh-cong/${order.code}');
  }
}

// ---------------------------------------------------------------------------
// Widget phụ
// ---------------------------------------------------------------------------

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});

  final int step;

  static const _labels = ['Chọn gói', 'Thông tin', 'Xác nhận'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _labels.length; i++) ...[
          _dot(i),
          if (i != _labels.length - 1)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: i < step ? BrandColor.blue : BrandColor.border,
              ),
            ),
        ],
      ],
    );
  }

  Widget _dot(int index) {
    final active = index <= step;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? BrandColor.blue : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? BrandColor.blue : BrandColor.border,
              width: 1.4,
            ),
          ),
          child: index < step
              ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
              : Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : BrandColor.muted,
                  ),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          _labels[index],
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? BrandColor.ink : BrandColor.muted,
          ),
        ),
      ],
    );
  }
}

class _PackageOption extends StatelessWidget {
  const _PackageOption({
    required this.package,
    required this.selected,
    required this.onTap,
  });

  final PackageItem package;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? BrandColor.blueSoft : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? BrandColor.blue : BrandColor.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(package.type.icon,
                  size: 20,
                  color: selected ? BrandColor.blue : BrandColor.muted),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      package.name,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (package.speed.isNotEmpty) package.speed,
                        if (package.channels.isNotEmpty) package.channels,
                      ].join(' · '),
                      style: const TextStyle(
                          fontSize: 12, color: BrandColor.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatVnd(package.price),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: selected ? BrandColor.blue : BrandColor.ink,
                    ),
                  ),
                  const Text(
                    '/tháng',
                    style: TextStyle(fontSize: 10.5, color: BrandColor.muted),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: selected ? BrandColor.blue : BrandColor.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onTap});

  final DateTime? date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Ngày hẹn lắp đặt *',
          prefixIcon: const Icon(Icons.event_outlined),
          suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
          errorText: null,
          helperText: date == null
              ? 'Chọn trong vòng 30 ngày tới'
              : '${formatWeekday(date!)} · ${formatDate(date!)}',
        ),
        child: Text(
          date == null ? 'Chọn ngày' : formatDate(date!),
          style: TextStyle(
            fontSize: 14,
            color: date == null ? BrandColor.muted : BrandColor.ink,
          ),
        ),
      ),
    );
  }
}
