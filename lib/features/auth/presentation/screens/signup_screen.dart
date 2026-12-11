import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/primary_button.dart';
import 'package:kidiimobile/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:kidiimobile/core/widgets/kidii_logo.dart';
import 'package:kidiimobile/core/widgets/state_views.dart';
import 'package:kidiimobile/features/auth/data/repositories/auth_repository.dart';

final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// First time only: email (registered by the kindergarten) + password + confirmation, then a code by email.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _consent = false, _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate() || !_consent) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final email = _email.text.trim();
      await context.read<AuthRepository>().signup(email, _password.text);
      if (mounted) {
        context.push('/code', extra: {'email': email, 'isLogin': false});
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(l, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return AuthScaffold(
      showBack: true,
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: KidiiLogo(width: 130)),
              const SizedBox(height: 16),
              Text(l.signupTitle, style: t.headlineLarge),
              const SizedBox(height: 8),
              Text(
                l.signupHint,
                style: t.bodyLarge?.copyWith(color: AppColors.gray),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: l.email),
                validator: (v) =>
                    _emailRe.hasMatch((v ?? '').trim()) ? null : l.errorEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(labelText: l.password),
                validator: (v) =>
                    (v ?? '').length >= 8 ? null : l.errorPasswordShort,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirm,
                obscureText: true,
                decoration: InputDecoration(labelText: l.confirmPassword),
                validator: (v) =>
                    v == _password.text ? null : l.errorPasswordMismatch,
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _consent,
                onChanged: (v) => setState(() => _consent = v ?? false),
                title: Text(l.consent, style: t.bodySmall),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: AppColors.red),
                  ),
                ),
              PrimaryButton(
                label: l.sendCode,
                loading: _loading,
                onPressed: _consent ? _submit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
