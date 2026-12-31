import 'package:material_ui/material_ui.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/form_validators.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import 'auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.authService,
  });

  final AuthService authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _acceptedTerms = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Color _strengthColor(double score) {
    if (score <= 0.25) return AppColors.error;
    if (score <= 0.50) return AppColors.warning;
    if (score <= 0.75) return AppColors.pending;
    return AppColors.tealPrimary;
  }

  void _submit() {
    setState(() => _errorMessage = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!_acceptedTerms) {
      setState(
        () => _errorMessage =
            'Please agree to the Terms & Privacy Policy to continue.',
      );
      return;
    }

    final result = widget.authService.register(
      fullName: _nameController.text,
      email: _emailController.text,
      mobileNumber: _mobileController.text,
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

  void _openLogin() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final strength = FormValidators.evaluatePassword(_passwordController.text);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.createAccount),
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
              badgeLabel: 'NEW CITIZEN PROFILE',
              title: 'Create your account',
              subtitle:
                  'Register with your name, email, and mobile number to organize office visits.',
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
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: FormValidators.fullName,
                      decoration: InputDecoration(
                        labelText: context.l10n.fullName,
                        hintText: 'e.g., Priya Nair',
                        prefixIcon: const Icon(Icons.badge_rounded),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: FormValidators.email,
                      decoration: InputDecoration(
                        labelText: context.l10n.emailAddress,
                        hintText: 'name@example.com',
                        prefixIcon: const Icon(Icons.email_rounded),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: FormValidators.mobile,
                      decoration: InputDecoration(
                        labelText: context.l10n.mobileNumber,
                        hintText: '9876543210',
                        prefixIcon: const Icon(Icons.phone_android_rounded),
                        prefixText: '+91 ',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AuthPasswordField(
                      controller: _passwordController,
                      labelText: context.l10n.password,
                      hintText: 'At least 8 chars with letter & number',
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      validator: FormValidators.password,
                    ),
                    if (_passwordController.text.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                              child: LinearProgressIndicator(
                                value: strength.score,
                                minHeight: 5,
                                backgroundColor: isDark
                                    ? AppColors.darkSurfaceHigh
                                    : AppColors.offWhiteCanvas,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  _strengthColor(strength.score),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            strength.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: _strengthColor(strength.score),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    AuthPasswordField(
                      controller: _confirmPasswordController,
                      labelText: context.l10n.confirmPassword,
                      hintText: 'Re-enter your password',
                      textInputAction: TextInputAction.done,
                      validator: (value) => FormValidators.confirmPassword(
                        value,
                        _passwordController.text,
                      ),
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: _acceptedTerms,
                          activeColor: AppColors.tealPrimary,
                          visualDensity: VisualDensity.compact,
                          onChanged: (value) => setState(() {
                            _acceptedTerms = value ?? false;
                            if (_acceptedTerms) _errorMessage = null;
                          }),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 9),
                            child: Text(
                              'I agree to the Terms of Use and Privacy Policy.',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton.icon(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.tealBright
                            : AppColors.tealPrimary,
                        foregroundColor: isDark
                            ? AppColors.navyDeep
                            : AppColors.pureWhite,
                      ),
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                      label: Text(context.l10n.createAccount),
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
                  'Already have an account?',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                TextButton(
                  onPressed: _openLogin,
                  child: Text(context.l10n.signIn),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
