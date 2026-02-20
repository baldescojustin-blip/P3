import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../main.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _emailCtrl     = TextEditingController();
  final _passwordCtrl  = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl  = TextEditingController();
  final _usernameCtrl  = TextEditingController();

  String _role = 'community_member'; // or 'barangay_official'
  bool   _loading = false;
  bool   _obscure = true;
  String _msg = '';

  @override
  void dispose() {
    for (final c in [_emailCtrl, _passwordCtrl, _firstNameCtrl, _lastNameCtrl, _usernameCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    final fields = [
      _usernameCtrl.text,
      _firstNameCtrl.text,
      _lastNameCtrl.text,
      _emailCtrl.text,
      _passwordCtrl.text,
    ];
    if (fields.any((f) => f.trim().isEmpty)) {
      setState(() => _msg = 'Please fill in all required fields.');
      return;
    }
    if (_passwordCtrl.text.length < 6) {
      setState(() => _msg = 'Password must be at least 6 characters.');
      return;
    }

    setState(() { _loading = true; _msg = ''; });

    try {
      final ok = await AuthService.register(
        email:     _emailCtrl.text.trim(),
        password:  _passwordCtrl.text.trim(),
        firstName: _firstNameCtrl.text.trim(),
        lastName:  _lastNameCtrl.text.trim(),
        username:  _usernameCtrl.text.trim(),
      );

      if (!mounted) return;
      setState(() => _loading = false);

      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created! Please check your email to verify.'),
            backgroundColor: AppColors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        setState(() => _msg = 'Registration failed. Please try again.');
      }
    } on AuthException catch (e) {
      setState(() { _loading = false; _msg = e.message; });
    } catch (_) {
      setState(() { _loading = false; _msg = 'An unexpected error occurred.'; });
    }
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool password = false,
    TextInputType type = TextInputType.text,
    TextInputAction action = TextInputAction.next,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        obscureText: password && _obscure,
        keyboardType: type,
        textInputAction: action,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20),
          suffixIcon: password
              ? IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 20,
                    color: const Color(0xFF94A3B8),
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        leading: const BackButton(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page intro
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: AppColors.blue, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Register to receive early warning notifications and submit disaster reports for Barangay Triangulo, Naga City.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF1E3A5F), height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            const Text(
              'Account Information',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF64748B),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 14),

            _field(_usernameCtrl,  'Username',   Icons.alternate_email),
            _field(_firstNameCtrl, 'First Name', Icons.person_outline),
            _field(_lastNameCtrl,  'Last Name',  Icons.person_outline),
            _field(
              _emailCtrl,
              'Email Address',
              Icons.email_outlined,
              type: TextInputType.emailAddress,
            ),
            _field(
              _passwordCtrl,
              'Password (min. 6 characters)',
              Icons.lock_outline,
              password: true,
              action: TextInputAction.done,
            ),

            const SizedBox(height: 10),
            const Text(
              'I am registering as:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF64748B),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),

            // Role selector
            Row(
              children: [
                Expanded(child: _roleChip('Community Member', 'community_member', Icons.people_outline)),
                const SizedBox(width: 10),
                Expanded(child: _roleChip('Barangay Official', 'barangay_official', Icons.admin_panel_settings_outlined)),
              ],
            ),
            const SizedBox(height: 24),

            // Error banner
            if (_msg.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, size: 18, color: AppColors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_msg, style: const TextStyle(color: AppColors.red, fontSize: 13)),
                    ),
                  ],
                ),
              ),

            ElevatedButton(
              onPressed: _loading ? null : _register,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.navy),
              child: _loading
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : const Text('CREATE ACCOUNT'),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'By registering, you agree to share contact info\nwith Barangay Triangulo BDRRMC for emergency use.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade400, height: 1.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleChip(String label, String value, IconData icon) {
    final selected = _role == value;
    return GestureDetector(
      onTap: () => setState(() => _role = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.navy : const Color(0xFFCBD5E1),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: selected ? Colors.white : const Color(0xFF64748B)),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}