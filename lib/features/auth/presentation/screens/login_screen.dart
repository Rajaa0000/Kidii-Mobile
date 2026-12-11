import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/kidii_logo.dart';
import 'package:kidiimobile/core/widgets/primary_button.dart';
import 'package:kidiimobile/core/widgets/state_views.dart';
import 'package:kidiimobile/features/auth/logic/auth_cubit.dart';
import 'package:kidiimobile/features/auth/presentation/widgets/auth_scaffold.dart';

final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    context.read<AuthCubit>().clearAuthError();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final email = _email.text.trim();
      final requiresCode = await context.read<AuthCubit>().login(
        email,
        _password.text,
      );
      if (requiresCode && mounted) {
        context.push('/code', extra: {'email': email, 'isLogin': true});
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
    final sessionError = context.watch<AuthCubit>().authError;
    return AuthScaffold(
      showBack: true,
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const Center(child: KidiiLogo(width: 180)),
              const SizedBox(height: 24),
              Text(l.loginTitle, style: t.headlineLarge),
              const SizedBox(height: 8),
              Text(
                l.loginHint,
                style: t.bodyLarge?.copyWith(color: AppColors.gray),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textCapitalization: TextCapitalization.none,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: l.email,
                  prefixIcon: const Icon(Icons.mail_outline),
                ),
                validator: (v) =>
                    _emailRe.hasMatch((v ?? '').trim()) ? null : l.errorEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(labelText: l.password),
                validator: (v) =>
                    (v ?? '').isEmpty ? l.errorPasswordShort : null,
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () {
                    /* TODO: reset password flow */
                  },
                  child: Text(l.forgotPassword),
                ),
              ),
              if (_error != null || sessionError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error ?? errorText(l, sessionError!),
                    style: const TextStyle(color: AppColors.red),
                  ),
                ),
              PrimaryButton(
                label: l.logIn,
                loading: _loading,
                onPressed: _submit,
              ),
              TextButton(
                onPressed: () => context.pushReplacement('/signup'),
                child: Text(l.createAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
