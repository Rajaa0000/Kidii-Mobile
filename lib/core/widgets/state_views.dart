import 'package:flutter/material.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/errors/api_exception.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/app_card.dart';
import 'package:kidiimobile/core/widgets/primary_button.dart';

String errorText(AppLocalizations l, Object e) {
  final ex = ApiException.from(e);
  if (ex.code == 'email_not_registered') return l.errorEmailNotRegistered;
  if (ex.code == 'account_inactive' || ex.code == 'kindergarten_inactive') {
    return l.errorAccountInactive;
  }
  if (ex.code == 'invalid_code' || ex.code == 'verification_code_invalid') {
    return l.errorInvalidCode;
  }
  if (ex.statusCode == 429) return l.errorRateLimited;
  if (ex.isOffline) return l.errorOffline;
  if (ex.isUnauthorized) return l.errorWrongCredentials;
  return l.errorGeneric;
}

class ErrorCard extends StatelessWidget {
  const ErrorCard({super.key, required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppCard(
      color: AppColors.redBg,
      child: Column(
        children: [
          Text(errorText(l, error), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          PrimaryButton(label: l.retry, onPressed: onRetry, outlined: true),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 48, color: AppColors.gray),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
      ],
    ),
  );
}
