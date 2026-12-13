import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/app_info.dart';
import '../../data/store.dart';
import '../../widgets/ui.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _obscure = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = isCompact(context);

    return Scaffold(
      backgroundColor: BrandColor.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 940),
              child: compact
                  ? _card(context)
                  : Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: BrandColor.border),
                        boxShadow: [
                          BoxShadow(
                            color: BrandColor.blue.withValues(alpha: 0.08),
                            blurRadius: 40,
                            offset: const Offset(0, 18),
                          ),
                        ],
                      ),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(flex: 5, child: _brandPanel()),
                            Expanded(flex: 6, child: _card(context, embedded: true)),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  // Khung
  // -------------------------------------------------------------------

  Widget _brandPanel() {
    return Container(
      padding: const EdgeInsets.all(34),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [BrandColor.blue, BrandColor.blueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandMark(onDark: true),
          const Spacer(),
          const Icon(Icons.space_dashboard_rounded,
              color: Colors.white, size: 40),
          const SizedBox(height: 18),
          const Text(
            'Bảng điều khiển\nnội bộ FPT Tuy Hòa',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              height: 1.25,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Quản lý đơn đăng ký, phân công kỹ thuật viên, '
            'xử lý phiếu báo hỏng và cập nhật bảng giá.',
            style: TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.6),
          ),
          const Spacer(),
          Wrap(
            spacing: 16,
            runSpacing: 10,
            children: const [
              _BrandFeature(Icons.assignment_rounded, 'Quản lý đơn'),
              _BrandFeature(Icons.engineering_rounded, 'Phân công KTV'),
              _BrandFeature(Icons.inventory_2_rounded, 'Bảng giá'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, {bool embedded = false}) {
    final content = Padding(
      padding: EdgeInsets.all(embedded ? 34 : 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!embedded) ...[
            const Center(child: BrandMark()),
            const SizedBox(height: 26),
          ],
          const Text(
            'Đăng nhập quản trị',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Dành cho nhân viên và kỹ thuật viên FPT Tuy Hòa.',
            style: TextStyle(fontSize: 13, color: BrandColor.muted),
          ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _username,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.username],
                  decoration: const InputDecoration(
                    labelText: 'Tên đăng nhập',
                    hintText: 'admin',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty
                          ? 'Vui lòng nhập tên đăng nhập'
                          : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => _login(context),
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu',
                    hintText: '••••••',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        size: 19,
                      ),
                    ),
                  ),
                  validator: (value) => (value ?? '').isEmpty
                      ? 'Vui lòng nhập mật khẩu'
                      : null,
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: BrandColor.danger.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(9),
                border:
                    Border.all(color: BrandColor.danger.withValues(alpha: 0.24)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline_rounded,
                      size: 17, color: BrandColor.danger),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                          fontSize: 12.5, color: BrandColor.danger, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _submitting ? null : () => _login(context),
              icon: _submitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.login_rounded, size: 19),
              label: Text(_submitting ? 'Đang đăng nhập…' : 'Đăng nhập'),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: BrandColor.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: BrandColor.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 15, color: BrandColor.blue),
                    SizedBox(width: 6),
                    Text(
                      'Tài khoản dùng để demo',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: BrandColor.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _demoAccount('admin', 'Quản trị viên'),
                _demoAccount('ktv01', 'Kỹ thuật viên'),
                const SizedBox(height: 4),
                const Text(
                  'Mật khẩu chung: 123456',
                  style: TextStyle(fontSize: 11.5, color: BrandColor.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: TextButton.icon(
              onPressed: () => context.go('/'),
              icon: const Icon(Icons.arrow_back_rounded, size: 17),
              label: const Text('Về trang khách hàng'),
            ),
          ),
        ],
      ),
    );

    if (embedded) return content;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BrandColor.border),
      ),
      child: content,
    );
  }

  Widget _demoAccount(String username, String role) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$username / 123456',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            role,
            style: const TextStyle(fontSize: 11.5, color: BrandColor.muted),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  // Xử lý
  // -------------------------------------------------------------------

  Future<void> _login(BuildContext context) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    // Cho một nhịp để trạng thái loading hiển thị.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted || !context.mounted) return;

    final store = context.read<Store>();
    final ok = store.login(_username.text, _password.text);

    if (!ok) {
      setState(() {
        _submitting = false;
        _error = 'Tên đăng nhập hoặc mật khẩu không đúng, hoặc tài khoản đã bị khoá.';
      });
      return;
    }

    setState(() => _submitting = false);
    if (!context.mounted) return;
    context.go('/admin');
  }
}

class _BrandFeature extends StatelessWidget {
  const _BrandFeature(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color(0xFFFFB37A)),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12.5),
        ),
      ],
    );
  }
}
