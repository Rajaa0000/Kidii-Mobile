import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/primary_button.dart';
import 'package:kidiimobile/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:kidiimobile/core/widgets/state_views.dart';
import 'package:kidiimobile/features/auth/logic/auth_cubit.dart';
import 'package:kidiimobile/features/auth/data/repositories/auth_repository.dart';

/// First sign-in only. After a valid code the router moves to the app.
class CodeScreen extends StatefulWidget {
  const CodeScreen({super.key, required this.email, this.isLogin = false});
  final String email;
  final bool isLogin;
  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  bool _resending = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_loading) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<AuthCubit>().verifyCode(
        widget.email,
        _code.text,
        isLogin: widget.isLogin,
      );
    } catch (e) {
      if (mounted)
        setState(() {
          _error = errorText(l, e);
          _code.clear();
        });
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.codeTitle, style: t.headlineLarge),
          const SizedBox(height: 8),
          Text(
            l.codeSent(widget.email),
            style: t.bodyLarge?.copyWith(color: AppColors.gray),
          ),
          const SizedBox(height: 28),
          // One field accepts a pasted 6-digit code. Swap for six boxes when the design is final.
          TextField(
            controller: _code,
            autofocus: true,
            maxLength: 6,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: t.headlineMedium?.copyWith(letterSpacing: 12),
            decoration: const InputDecoration(counterText: ''),
            onChanged: (v) {
              setState(() {});
              if (v.length == 6) _verify();
            }, // verifies on the sixth digit
          ),

          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.red),
              ),
            ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: l.verify,
            loading: _loading,
            onPressed: _code.text.length == 6 ? _verify : null,
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _resending
                ? null
                : () async {
                    setState(() {
                      _resending = true;
                      _error = null;
                    });
                    try {
                      await context.read<AuthRepository>().resendCode(
                        widget.email,
                        isLogin: widget.isLogin,
                      );
                    } catch (e) {
                      if (mounted) setState(() => _error = errorText(l, e));
                    } finally {
                      if (mounted) setState(() => _resending = false);
                    }
                  },
            child: Text(l.resendCode),
          ),
          Text(
            l.spamHint,
            textAlign: TextAlign.center,
            style: t.bodySmall?.copyWith(color: AppColors.gray),
          ),
        ],
      ),
    );
  }
}
