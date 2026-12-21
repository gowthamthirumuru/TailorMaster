import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/auth_session_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/widgets.dart';

enum _AuthMethod { phone, email }

/// Initial walk-in Authentication page (UI-only mock + **Continue as Guest**).
///
/// Built behind [AuthGateway] so real Firebase Auth / Phone OTP / Supabase
/// plugs in later with zero screen redesign.
class AuthLoginScreen extends ConsumerStatefulWidget {
  const AuthLoginScreen({super.key});

  @override
  ConsumerState<AuthLoginScreen> createState() => _AuthLoginScreenState();
}

class _AuthLoginScreenState extends ConsumerState<AuthLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _busy = false;
  _AuthMethod _method = _AuthMethod.phone;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      final identifier = _method == _AuthMethod.phone
          ? '+91 ${_phoneCtrl.text.trim()}'
          : _emailCtrl.text.trim();
      await ref
          .read(authSessionProvider.notifier)
          .signInMock(
            identifier: identifier,
            password: _passwordCtrl.text,
            isSignUp: _isSignUp,
          );
      // GoRouter redirect automatically routes new tailors -> /setup-profile
      // and returning tailors -> /
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _guestLogin() async {
    setState(() => _busy = true);
    try {
      await ref.read(authSessionProvider.notifier).continueAsGuest();
      // GoRouter redirect automatically skips /setup-profile -> /
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final wide = MediaQuery.sizeOf(context).width >= 820;

    final authForm = Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!wide) ...[
            Row(
              children: [
                const TmBrandMark(size: 40),
                const SizedBox(width: TmSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TailorMaster', style: context.tmText.titleLarge),
                      Text(
                        'Precision Pattern Studio',
                        style: context.tmText.bodySmall?.copyWith(
                          color: c.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: TmSpace.lg),
          ],
          Text(
            _isSignUp ? 'Create Tailor Account' : 'Welcome Back',
            style: context.tmText.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: c.inkPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _isSignUp
                ? 'Set up your boutique profile once and keep every customer organized.'
                : 'Sign in to access your boutique settings and pattern studio.',
            style: context.tmText.bodyMedium?.copyWith(color: c.inkSecondary),
          ),
          const SizedBox(height: TmSpace.md),

          // Sign In / Create Account toggle
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Sign In')),
              ButtonSegment(value: true, label: Text('Create Account')),
            ],
            selected: {_isSignUp},
            onSelectionChanged: (s) => setState(() => _isSignUp = s.first),
          ),
          const SizedBox(height: TmSpace.md),

          // Phone / Email identifier toggle
          SegmentedButton<_AuthMethod>(
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: const [
              ButtonSegment(
                value: _AuthMethod.phone,
                icon: Icon(Icons.phone_outlined, size: 16),
                label: Text('Phone'),
              ),
              ButtonSegment(
                value: _AuthMethod.email,
                icon: Icon(Icons.email_outlined, size: 16),
                label: Text('Email'),
              ),
            ],
            selected: {_method},
            onSelectionChanged: (s) => setState(() => _method = s.first),
          ),
          const SizedBox(height: TmSpace.sm),

          if (_method == _AuthMethod.phone)
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Mobile Number',
                prefixText: '+91 ',
                hintText: '98765 43210',
                prefixIcon: Icon(Icons.smartphone_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.length < 8) {
                  return 'Enter a valid mobile number';
                }
                return null;
              },
            )
          else
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                hintText: 'boutique@example.com',
                prefixIcon: Icon(Icons.mail_outline_rounded),
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final s = (v ?? '').trim();
                if (!s.contains('@') || !s.contains('.')) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
          const SizedBox(height: TmSpace.sm),

          TextFormField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (v) {
              if ((v ?? '').trim().length < 4) {
                return 'Enter at least 4 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: TmSpace.xs),
          Text(
            'Preview Mode: UI login ready — real OTP / cloud sign-in connects later.',
            style: context.tmText.labelSmall?.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: TmSpace.md),

          TmButton(
            label: _isSignUp ? 'Create Account' : 'Sign In',
            isLoading: _busy,
            fullWidth: true,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: _busy ? null : _submit,
          ),
          const SizedBox(height: TmSpace.sm),
          Row(
            children: [
              Expanded(child: Divider(color: c.borderSubtle)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: TmSpace.sm),
                child: Text(
                  'OR',
                  style: context.tmText.labelSmall?.copyWith(color: c.inkMuted),
                ),
              ),
              Expanded(child: Divider(color: c.borderSubtle)),
            ],
          ),
          const SizedBox(height: TmSpace.sm),
          TmButton(
            label: 'Continue as Guest',
            variant: TmButtonVariant.secondary,
            icon: Icons.person_outline_rounded,
            fullWidth: true,
            onPressed: _busy ? null : _guestLogin,
          ),
          const SizedBox(height: TmSpace.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shield_outlined, size: 15, color: c.success),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Offline-first · Customer records stay on your device',
                  style: context.tmText.labelSmall?.copyWith(
                    color: c.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: wide
            ? Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Container(
                      color: c.primary,
                      padding: const EdgeInsets.all(TmSpace.xl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const TmBrandMark(size: 56),
                          const SizedBox(height: TmSpace.lg),
                          Text(
                            'TailorMaster',
                            style: context.tmText.displaySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: TmSpace.xs),
                          Text(
                            'Precision blouse pattern drafting, step-by-step chalk marking guides, and cloth lay-plans — built for modern boutiques.',
                            style: context.tmText.bodyLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: TmSpace.lg),
                          const _BrandBullet(
                            text: '195+ Blouse, Sleeve, Neck & Collar Designs',
                          ),
                          const _BrandBullet(
                            text: 'Tape-Ready ⅛" Fractions & Marking Guides',
                          ),
                          const _BrandBullet(
                            text: 'Branded Customer Order Cards & PDFs',
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(TmSpace.xl),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: authForm,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(TmSpace.lg),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: authForm,
                  ),
                ),
              ),
      ),
    );
  }
}

class _BrandBullet extends StatelessWidget {
  const _BrandBullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: Color(0xFFE8C872),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: context.tmText.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.92),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
