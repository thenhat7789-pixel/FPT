import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import '../../shell/admin_shell.dart';
import '../../widgets/ui.dart';

/// Mở hộp thoại đổi mật khẩu cho tài khoản đang đăng nhập.
Future<void> showChangeOwnPasswordDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => const _ChangeOwnPasswordDialog(),
  );
}

class AdminAccountsPage extends StatefulWidget {
  const AdminAccountsPage({super.key});

  @override
  State<AdminAccountsPage> createState() => _AdminAccountsPageState();
}

class _AdminAccountsPageState extends State<AdminAccountsPage> {
  StaffRole? _roleFilter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final store = context.watch<Store>();
    final staffList = store.staff;
    final activeCount = staffList.where((s) => s.active).length;
    final adminCount = staffList.where((s) => s.isAdmin).length;
    final techCount = staffList.where((s) => !s.isAdmin).length;

    final keyword = _query.trim().toLowerCase();
    final filtered = staffList.where((member) {
      if (_roleFilter != null && member.role != _roleFilter) return false;
      if (keyword.isEmpty) return true;
      return member.name.toLowerCase().contains(keyword) ||
          member.username.toLowerCase().contains(keyword) ||
          member.email.toLowerCase().contains(keyword) ||
          member.phone.toLowerCase().contains(keyword) ||
          member.area.toLowerCase().contains(keyword);
    }).toList();

    return AdminBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            eyebrow: 'Nhân sự & Phân quyền',
            title: 'Quản lý tài khoản',
            subtitle:
                'Thêm tài khoản nhân sự, phân quyền Quản trị viên / Kỹ thuật viên, '
                'đặt lại mật khẩu hoặc khóa tài khoản khi cần.',
            trailing: Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => showChangeOwnPasswordDialog(context),
                  icon: const Icon(Icons.key_rounded, size: 18),
                  label: const Text('Đổi mật khẩu của tôi'),
                ),
                FilledButton.icon(
                  onPressed: () => _openEditor(context),
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
                  label: const Text('Thêm tài khoản'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _StatChip(
                icon: Icons.groups_rounded,
                label: 'Tổng tài khoản',
                value: '${staffList.length}',
                color: BrandColor.blue,
              ),
              _StatChip(
                icon: Icons.verified_user_rounded,
                label: 'Đang hoạt động',
                value: '$activeCount',
                color: BrandColor.success,
              ),
              _StatChip(
                icon: Icons.admin_panel_settings_rounded,
                label: 'Quản trị viên',
                value: '$adminCount',
                color: BrandColor.blue,
              ),
              _StatChip(
                icon: Icons.engineering_rounded,
                label: 'Kỹ thuật viên',
                value: '$techCount',
                color: BrandColor.orange,
              ),
            ],
          ),
          const SizedBox(height: 18),
          _SurfaceCard(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text('Tất cả (${staffList.length})'),
                      selected: _roleFilter == null,
                      onSelected: (_) => setState(() => _roleFilter = null),
                    ),
                    ChoiceChip(
                      label: Text('Quản trị viên ($adminCount)'),
                      selected: _roleFilter == StaffRole.admin,
                      onSelected: (_) =>
                          setState(() => _roleFilter = StaffRole.admin),
                    ),
                    ChoiceChip(
                      label: Text('Kỹ thuật viên ($techCount)'),
                      selected: _roleFilter == StaffRole.technician,
                      onSelected: (_) =>
                          setState(() => _roleFilter = StaffRole.technician),
                    ),
                  ],
                ),
                SizedBox(
                  width: 280,
                  child: TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      isDense: true,
                      prefixIcon: Icon(Icons.search_rounded, size: 19),
                      hintText: 'Tìm tên, username, SĐT, khu vực...',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            EmptyState(
              icon: Icons.manage_accounts_outlined,
              title: 'Không tìm thấy tài khoản phù hợp',
              message:
                  'Thử xóa bộ lọc tìm kiếm hoặc thêm tài khoản nhân sự mới.',
              action: FilledButton.icon(
                onPressed: () => _openEditor(context),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: const Text('Thêm tài khoản'),
              ),
            )
          else
            for (final member in filtered) ...[
              _StaffTile(
                member: member,
                isCurrentUser: store.currentStaff?.id == member.id,
                canModify: store.canModifyAccount(member.id),
                onEdit: () => _openEditor(context, member: member),
                onResetPassword: () => _openResetPassword(context, member),
                onToggleActive: () => _toggleActive(context, member),
                onDelete: () => _confirmDelete(context, member),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  Future<void> _openEditor(BuildContext context, {Staff? member}) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _StaffEditorDialog(member: member),
    );
  }

  Future<void> _openResetPassword(BuildContext context, Staff member) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _ResetPasswordDialog(member: member),
    );
  }

  Future<void> _toggleActive(BuildContext context, Staff member) async {
    final ok = await context.read<Store>().toggleStaffActive(member.id);
    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Không thể khóa tài khoản đang đăng nhập hoặc quản trị viên cuối cùng.',
          ),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          member.active
              ? 'Đã khóa tài khoản ${member.username}.'
              : 'Đã mở khóa tài khoản ${member.username}.',
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Staff member) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa tài khoản nhân sự?'),
        content: Text(
          'Bạn có chắc muốn xóa tài khoản "${member.name}" (@${member.username})? '
          'Thao tác này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: BrandColor.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final deleted = await context.read<Store>().deleteStaff(member.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'Đã xóa tài khoản ${member.username}.'
              : 'Không thể xóa tài khoản đang đăng nhập hoặc quản trị viên cuối cùng.',
        ),
      ),
    );
  }
}

class _StaffTile extends StatelessWidget {
  const _StaffTile({
    required this.member,
    required this.isCurrentUser,
    required this.canModify,
    required this.onEdit,
    required this.onResetPassword,
    required this.onToggleActive,
    required this.onDelete,
  });

  final Staff member;
  final bool isCurrentUser;
  final bool canModify;
  final VoidCallback onEdit;
  final VoidCallback onResetPassword;
  final VoidCallback onToggleActive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);
    final roleColor =
        member.isAdmin ? BrandColor.blue : BrandColor.orange;
    final initial = member.name.trim().isNotEmpty
        ? member.name.trim().substring(0, 1).toUpperCase()
        : '?';

    final actions = Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined, size: 16),
          label: const Text('Phân quyền & Sửa'),
        ),
        OutlinedButton.icon(
          onPressed: onResetPassword,
          icon: const Icon(Icons.lock_reset_rounded, size: 17),
          label: const Text('Đổi mật khẩu'),
        ),
        if (canModify) ...[
          IconButton(
            tooltip: member.active ? 'Khóa tài khoản' : 'Mở khóa tài khoản',
            onPressed: onToggleActive,
            icon: Icon(
              member.active
                  ? Icons.lock_outline_rounded
                  : Icons.lock_open_rounded,
              color: member.active ? BrandColor.warning : BrandColor.success,
              size: 20,
            ),
          ),
          IconButton(
            tooltip: 'Xóa tài khoản',
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: BrandColor.danger,
              size: 20,
            ),
          ),
        ],
      ],
    );

    final info = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 21,
          backgroundColor:
              member.active ? roleColor : BrandColor.muted.withValues(alpha: 0.4),
          child: Text(
            initial,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    member.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (isCurrentUser)
                    const StatusPill(
                      label: 'Bạn',
                      color: BrandColor.success,
                    ),
                  StatusPill(
                    label: member.role.label,
                    color: roleColor,
                  ),
                  StatusPill(
                    label: member.active ? 'Hoạt động' : 'Đã khóa',
                    color:
                        member.active ? BrandColor.success : BrandColor.danger,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  Text(
                    '@${member.username}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: BrandColor.blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (member.email.isNotEmpty)
                    Text(
                      member.email,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: BrandColor.muted,
                      ),
                    ),
                  if (member.phone.isNotEmpty)
                    Text(
                      'SĐT: ${member.phone}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: BrandColor.muted,
                      ),
                    ),
                  if (member.area.isNotEmpty)
                    Text(
                      'Khu vực: ${member.area}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: BrandColor.muted,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );

    return _SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                info,
                const SizedBox(height: 12),
                actions,
              ],
            )
          : Row(
              children: [
                Expanded(child: info),
                const SizedBox(width: 16),
                actions,
              ],
            ),
    );
  }
}

class _StaffEditorDialog extends StatefulWidget {
  const _StaffEditorDialog({this.member});

  final Staff? member;

  @override
  State<_StaffEditorDialog> createState() => _StaffEditorDialogState();
}

class _StaffEditorDialogState extends State<_StaffEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _username;
  late final TextEditingController _email;
  late final TextEditingController _password;
  late final TextEditingController _phone;
  late final TextEditingController _area;
  late StaffRole _role;
  late bool _active;
  bool _saving = false;
  String? _error;

  bool get _isEditing => widget.member != null;

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    _name = TextEditingController(text: m?.name ?? '');
    _username = TextEditingController(text: m?.username ?? '');
    _email = TextEditingController(text: m?.email ?? '');
    _password = TextEditingController();
    _phone = TextEditingController(text: m?.phone ?? '');
    _area = TextEditingController(text: m?.area ?? '');
    _role = m?.role ?? StaffRole.technician;
    _active = m?.active ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _area.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<Store>();
    final isSelf = _isEditing && store.currentStaff?.id == widget.member!.id;
    final canEditStatusAndRole =
        !_isEditing || store.canModifyAccount(widget.member!.id);

    return AlertDialog(
      title: Text(_isEditing ? 'Sửa & phân quyền tài khoản' : 'Thêm tài khoản mới'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Họ và tên *',
                    hintText: 'VD: Trần Minh Tuấn',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nhập họ và tên nhân viên'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _username,
                  decoration: const InputDecoration(
                    labelText: 'Tên đăng nhập *',
                    hintText: 'VD: tuantm',
                  ),
                  validator: (v) {
                    final text = v?.trim() ?? '';
                    if (text.length < 3) {
                      return 'Tên đăng nhập tối thiểu 3 ký tự';
                    }
                    if (text.contains(' ')) {
                      return 'Tên đăng nhập không chứa khoảng trắng';
                    }
                    if (store.isUsernameTaken(
                      text,
                      excludeId: widget.member?.id,
                    )) {
                      return 'Tên đăng nhập này đã tồn tại';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Gmail *',
                    hintText: 'VD: tenban@gmail.com',
                  ),
                  validator: (v) {
                    final text = v?.trim() ?? '';
                    if (text.isEmpty || !text.contains('@')) {
                      return 'Nhập địa chỉ Gmail hợp lệ';
                    }
                    if (store.isEmailTaken(
                      text,
                      excludeId: widget.member?.id,
                    )) {
                      return 'Gmail này đã được dùng cho tài khoản khác';
                    }
                    return null;
                  },
                ),
                if (!_isEditing) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Mật khẩu khởi tạo *',
                      hintText: 'Tối thiểu 6 ký tự',
                    ),
                    validator: (v) {
                      if (v == null || v.length < 6) {
                        return 'Mật khẩu phải có ít nhất 6 ký tự';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 12),
                DropdownButtonFormField<StaffRole>(
                  initialValue: _role,
                  decoration: const InputDecoration(
                    labelText: 'Vai trò phân quyền',
                  ),
                  items: [
                    for (final role in StaffRole.values)
                      DropdownMenuItem(
                        value: role,
                        child: Text(role.label),
                      ),
                  ],
                  onChanged: canEditStatusAndRole
                      ? (value) {
                          if (value != null) setState(() => _role = value);
                        }
                      : null,
                ),
                const SizedBox(height: 6),
                Text(
                  _role.description,
                  style: const TextStyle(fontSize: 12, color: BrandColor.muted),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _phone,
                        decoration: const InputDecoration(
                          labelText: 'Số điện thoại',
                          hintText: '09xx xxx xxx',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _area,
                        decoration: const InputDecoration(
                          labelText: 'Khu vực phụ trách',
                          hintText: 'VD: Phường 7',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Cho phép đăng nhập'),
                  subtitle: Text(
                    isSelf
                        ? 'Không thể tự khóa tài khoản đang đăng nhập'
                        : 'Tắt để tạm khóa tài khoản này',
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: _active,
                  onChanged: canEditStatusAndRole
                      ? (value) => setState(() => _active = value)
                      : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: BrandColor.danger,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving
              ? 'Đang lưu...'
              : (_isEditing ? 'Lưu thay đổi' : 'Tạo tài khoản')),
        ),
      ],
    );
  }

  Future<void> _save() async {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final store = context.read<Store>();
    final existing = widget.member;
    if (existing == null) {
      setState(() => _saving = true);
      final error = await store.registerStaffAccount(
        name: _name.text,
        username: _username.text,
        email: _email.text,
        password: _password.text,
        phone: _phone.text,
        area: _area.text,
        role: _role,
        signInAfterRegister: false,
      );
      if (!mounted) return;
      if (error != null) {
        setState(() {
          _saving = false;
          _error = error;
        });
        return;
      }
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đã tạo tài khoản ${_username.text.trim()}.'),
        ),
      );
      return;
    }

    final member = Staff(
      id: existing.id,
      name: _name.text.trim(),
      username: _username.text.trim(),
      password: existing.password,
      role: _role,
      email: _email.text.trim().toLowerCase(),
      phone: _phone.text.trim(),
      area: _area.text.trim(),
      active: _active,
    );
    await store.upsertStaff(member);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã cập nhật tài khoản ${member.username}.'),
      ),
    );
  }
}

class _ResetPasswordDialog extends StatefulWidget {
  const _ResetPasswordDialog({required this.member});

  final Staff member;

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();

  @override
  void dispose() {
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Đặt lại mật khẩu · @${widget.member.username}'),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _newPassword,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu mới *',
                  hintText: 'Tối thiểu 6 ký tự',
                ),
                validator: (v) => (v == null || v.length < 6)
                    ? 'Mật khẩu tối thiểu 6 ký tự'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmPassword,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Nhập lại mật khẩu mới *',
                ),
                validator: (v) => v != _newPassword.text
                    ? 'Mật khẩu xác nhận không khớp'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Cập nhật mật khẩu'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await context
        .read<Store>()
        .resetStaffPassword(widget.member.id, _newPassword.text);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đã đổi mật khẩu cho ${widget.member.username}.'),
      ),
    );
  }
}

class _ChangeOwnPasswordDialog extends StatefulWidget {
  const _ChangeOwnPasswordDialog();

  @override
  State<_ChangeOwnPasswordDialog> createState() =>
      _ChangeOwnPasswordDialogState();
}

class _ChangeOwnPasswordDialogState extends State<_ChangeOwnPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Đổi mật khẩu của tôi'),
      content: SizedBox(
        width: 380,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _currentPassword,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu hiện tại *',
                ),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Nhập mật khẩu hiện tại'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _newPassword,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mật khẩu mới *',
                  hintText: 'Tối thiểu 6 ký tự',
                ),
                validator: (v) => (v == null || v.length < 6)
                    ? 'Mật khẩu mới tối thiểu 6 ký tự'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmPassword,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Xác nhận mật khẩu mới *',
                ),
                validator: (v) => v != _newPassword.text
                    ? 'Mật khẩu xác nhận không khớp'
                    : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: const TextStyle(
                    color: BrandColor.danger,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Lưu mật khẩu'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<Store>().changeOwnPassword(
          _currentPassword.text,
          _newPassword.text,
        );
    if (!mounted) return;
    if (!ok) {
      setState(() => _error = 'Mật khẩu hiện tại không đúng.');
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã đổi mật khẩu thành công.')),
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
    return _SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: BrandColor.muted),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BrandColor.border),
      ),
      child: child,
    );
  }
}
