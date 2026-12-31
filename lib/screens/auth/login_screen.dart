import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validators.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import 'auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.authService,
  });

  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = true;
  String? _errorMessage;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final result = widget.authService.login(
      identifier: _identifierController.text,
      password: _passwordController.text,
    );

    if (!result.success) {
      setState(() => _errorMessage = result.message);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
    Navigator.of(context).pop();
  }

  void _openRegister() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.register);
  }

  void _openForgotPassword() {
    Navigator.of(context).pushNamed(
      AppRoutes.forgotPassword,
      arguments: _identifierController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.signIn),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            const AuthHeaderCard(
              badgeLabel: 'VISIT NOTES ACCOUNT',
              title: 'Welcome back!',
              subtitle:
                  'Sign in with your email or mobile number to access your account.',
            ),
            const SizedBox(height: AppSpacing.md),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.borderLight,
                ),
                boxShadow: AppShadows.softCard(isDark: isDark),
              ),
              child: Padding(
                padding: AppSpacing.cardPaddingLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_errorMessage != null) ...[
                      AuthErrorBanner(message: _errorMessage!),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    TextFormField(
                      controller: _identifierController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: FormValidators.emailOrMobile,
                      decoration: InputDecoration(
                        labelText: context.l10n.emailOrMobile,
                        hintText: 'name@example.com or 9876543210',
                        prefixIcon: const Icon(Icons.person_rounded),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AuthPasswordField(
                      controller: _passwordController,
                      labelText: context.l10n.password,
                      hintText: 'Enter your password',
                      textInputAction: TextInputAction.done,
                      validator: (value) =>
                          FormValidators.password(value, enforceRules: false),
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Checkbox(
                          value: _rememberMe,
                          activeColor: AppColors.tealPrimary,
                          visualDensity: VisualDensity.compact,
                          onChanged: (value) =>
                              setState(() => _rememberMe = value ?? false),
                        ),
                        Expanded(
                          child: Text(
                            context.l10n.rememberMe,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _openForgotPassword,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                          ),
                          child: Text(context.l10n.forgotPassword),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.login_rounded, size: 20),
                      label: Text(context.l10n.signIn),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'New to Visit Notes 2.0?',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                TextButton(
                  onPressed: _openRegister,
                  child: Text(context.l10n.createAccount),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Demo local sign-in only. Register an account first to test login.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
