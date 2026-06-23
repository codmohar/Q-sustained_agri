// ============================================================
// QBCRP Mobile App - Register Screen
// ============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _orgCtrl   = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass    = true;
  bool _obscureConfirm = true;
  bool _isLoading      = false;
  String _selectedRole = 'Farmer';

  final List<String> _roles = ['Farmer', 'Agronomist', 'Researcher', 'Policy Maker', 'NGO Worker', 'Other'];

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _orgCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1800));
    if (mounted) {
      setState(() => _isLoading = false);
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF050B18), Color(0xFF0D1B2E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(QSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back
                  GestureDetector(
                    onTap: () => context.go('/login'),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: QColors.bgCard, borderRadius: QRadius.sm_, border: Border.all(color: QColors.border)),
                      child: const Icon(Icons.arrow_back_ios_new, color: QColors.textPrimary, size: 16),
                    ),
                  ),

                  const SizedBox(height: 32),
                  Text('Create Account', style: QTextStyles.h2),
                  const SizedBox(height: 6),
                  Text('Join the QBCRP research network', style: QTextStyles.bodySecondary),
                  const SizedBox(height: 32),

                  _buildField(_nameCtrl,  'Full Name',           Icons.person_outline,    false, (v) => v!.isEmpty ? 'Name is required' : null),
                  const SizedBox(height: QSpacing.md),
                  _buildField(_emailCtrl, 'Email Address',        Icons.email_outlined,    false, (v) => !v!.contains('@') ? 'Valid email required' : null),
                  const SizedBox(height: QSpacing.md),
                  _buildField(_orgCtrl,   'Organization',         Icons.business_outlined, false, null),
                  const SizedBox(height: QSpacing.md),

                  // Role dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    style: QTextStyles.body,
                    dropdownColor: QColors.bgCardLight,
                    decoration: InputDecoration(
                      labelText: 'Role',
                      prefixIcon: const Icon(Icons.work_outline, color: QColors.textSecondary, size: 20),
                    ),
                    items: _roles.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                    onChanged: (v) => setState(() => _selectedRole = v!),
                  ),

                  const SizedBox(height: QSpacing.md),

                  _buildField(_passCtrl, 'Password', Icons.lock_outline, true,
                    (v) => v!.length < 8 ? 'Minimum 8 characters' : null,
                    obscure: _obscurePass,
                    onToggle: () => setState(() => _obscurePass = !_obscurePass),
                  ),
                  const SizedBox(height: QSpacing.md),
                  _buildField(_confirmCtrl, 'Confirm Password', Icons.lock_outline, true,
                    (v) => v != _passCtrl.text ? 'Passwords do not match' : null,
                    obscure: _obscureConfirm,
                    onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  ),

                  const SizedBox(height: 32),

                  // Register button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleRegister,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(borderRadius: QRadius.md_),
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF00D4FF), Color(0xFF7B2FBE)]),
                          borderRadius: QRadius.md_,
                        ),
                        child: Center(
                          child: _isLoading
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : Text('Create Account', style: QTextStyles.button),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Already have an account? ', style: QTextStyles.bodySecondary),
                        GestureDetector(
                          onTap: () => context.go('/login'),
                          child: Text('Sign In', style: QTextStyles.body.copyWith(color: QColors.primary, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    IconData icon,
    bool isPass,
    String? Function(String?)? validator, {
    bool obscure = false,
    VoidCallback? onToggle,
  }) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      style: QTextStyles.body,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: QColors.textSecondary, size: 20),
        suffixIcon: isPass && onToggle != null
            ? IconButton(
                icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: QColors.textSecondary, size: 20),
                onPressed: onToggle,
              )
            : null,
      ),
      validator: validator,
    );
  }
}
