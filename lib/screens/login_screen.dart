import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:kottra_app/config/feature_flags.dart';
import 'package:kottra_app/l10n/app_localizations.dart';
import 'package:kottra_app/screens/scan/scan_screen.dart';
import 'package:kottra_app/screens/tabs/settings_sections.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';
import 'package:kottra_app/services/qr_image_service.dart';
import 'package:kottra_app/theme/locale_controller.dart';
import 'package:kottra_app/view_models/login_view_model.dart';
import 'package:kottra_app/widgets/google_logo.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

const BorderRadius _fieldRadius = BorderRadius.all(Radius.circular(12));
const Duration _resizeDuration = Duration(milliseconds: 200);

/// How far the form card overlaps the header.
const double _cardOverlap = 28;

/// Below this body height (keyboard open, landscape, very small phone) the
/// header shrinks so the form stays on screen.
const double _compactHeight = 600;

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.viewModel,
    this.qrImageService,
    this.showGoogle = FeatureFlags.enableGoogleLogin,
    this.showApple = FeatureFlags.enableAppleLogin,
  });

  final LoginViewModel? viewModel;
  final QrImageServiceBase? qrImageService;
  final bool showGoogle;

  /// Only has an effect on iOS.
  final bool showApple;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginViewModel _viewModel;
  late final bool _ownsViewModel;
  final FocusNode _passwordFocus = FocusNode();
  bool _obscurePassword = true;
  bool _showTokenLogin = false;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel ?? LoginViewModel();
    _ownsViewModel = widget.viewModel == null;
  }

  @override
  void dispose() {
    _passwordFocus.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  void _toggleLoginMethod(bool showTokenLogin) {
    if (_showTokenLogin == showTokenLogin || _viewModel.isLoading) {
      return;
    }

    FocusScope.of(context).unfocus();
    _viewModel.clearMessage();
    setState(() {
      _showTokenLogin = showTokenLogin;
    });
  }

  Future<void> _submit() => _logIn(
    _showTokenLogin
        ? _viewModel.loginWithToken
        : _viewModel.loginWithEmailPassword,
  );

  Future<void> _logIn(Future<bool> Function() action) async {
    FocusScope.of(context).unfocus();
    final bool isSuccess = await action();
    if (!mounted || !isSuccess) {
      return;
    }
    // Lets the phone offer to save the email and password.
    TextInput.finishAutofillContext();
    context.go('/main');
  }

  void _forgotPassword() {
    FocusScope.of(context).unfocus();
    _viewModel.sendPasswordReset();
  }

  Future<void> _pasteToken() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) {
      return;
    }
    _viewModel.pasteToken(data?.text ?? '');
  }

  Future<void> _scanToken() async {
    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();
    final String? scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ScanScreen(
          title: l10n.loginScanQr,
          instruction: l10n.loginScanInstruction,
          validate: (raw) =>
              LoginViewModel.isTokenQr(raw) ? null : l10n.loginScanInvalid,
          imageService: widget.qrImageService ?? QrImageService(),
        ),
      ),
    );
    if (!mounted || scanned == null) {
      return;
    }
    await _logIn(() => _viewModel.loginWithScannedToken(scanned));
  }

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);

    // Only the status bar: the header behind it is blue in both themes.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: c.background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final bool compact = constraints.maxHeight < _compactHeight;
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                children: [
                  Stack(
                    children: [
                      _LoginHeader(compact: compact),
                      const PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: SafeArea(child: _LanguageButton()),
                      ),
                    ],
                  ),
                  Transform.translate(
                    offset: const Offset(0, -_cardOverlap),
                    child: SafeArea(
                      top: false,
                      minimum: const EdgeInsets.symmetric(horizontal: 16),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: ListenableBuilder(
                          listenable: _viewModel,
                          builder: (context, _) => _buildCard(context, c),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context, AppColors c) {
    final l10n = AppLocalizations.of(context)!;
    final LoginError? error = _viewModel.error;
    final String? resetSentTo = _viewModel.resetSentTo;
    final bool showGoogle = widget.showGoogle;
    final bool showApple =
        widget.showApple && defaultTargetPlatform == TargetPlatform.iOS;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: c.shadowSubtle,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildMethodToggle(l10n, c),
          const SizedBox(height: 16),
          AnimatedSize(
            duration: _resizeDuration,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _showTokenLogin
                ? _buildTokenFields(l10n, c)
                : _buildEmailFields(l10n, c),
          ),
          if (error != null) ...[
            const SizedBox(height: 12),
            _LoginMessageBox(
              message: _errorText(l10n, error),
              icon: Icons.error_outline_rounded,
              color: c.error,
              background: c.errorLight,
            ),
          ] else if (resetSentTo != null) ...[
            const SizedBox(height: 12),
            _LoginMessageBox(
              message: l10n.loginResetSent(resetSentTo),
              icon: Icons.mark_email_read_outlined,
              color: c.success,
              background: c.successLight,
            ),
          ],
          const SizedBox(height: 16),
          _buildSubmitButton(l10n, c),
          if (_showTokenLogin || showGoogle || showApple) ...[
            const SizedBox(height: 12),
            _buildOrDivider(l10n, c),
            const SizedBox(height: 12),
          ],
          // Employees log in with a token; Google and Apple are for store users.
          if (_showTokenLogin)
            _buildAlternativeButton(
              c: c,
              icon: Icon(Icons.qr_code_scanner, color: c.primary, size: 20),
              label: l10n.loginScanQr,
              onPressed: _scanToken,
            )
          else ...[
            // The App Store requires it next to Google.
            if (showApple) _buildAppleButton(l10n, c),
            if (showApple && showGoogle) const SizedBox(height: 12),
            if (showGoogle)
              _buildAlternativeButton(
                c: c,
                icon: const GoogleLogo(),
                label: l10n.loginGoogle,
                onPressed: () => _logIn(_viewModel.loginWithGoogle),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildMethodToggle(AppLocalizations l10n, AppColors c) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildMethodOption(
              icon: Icons.mail_outline,
              label: l10n.loginEmail,
              isSelected: !_showTokenLogin,
              onTap: () => _toggleLoginMethod(false),
            ),
          ),
          Expanded(
            child: _buildMethodOption(
              icon: Icons.badge_outlined,
              label: l10n.loginToken,
              isSelected: _showTokenLogin,
              onTap: () => _toggleLoginMethod(true),
            ),
          ),
        ],
      ),
    );
  }

  /// A tab that screen readers announce as a button, selected or not.
  Widget _buildMethodOption({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isSelected,
        inMutuallyExclusiveGroup: true,
        child: SegmentedOption(
          icon: icon,
          label: label,
          isSelected: isSelected,
          onTap: onTap,
        ),
      ),
    );
  }

  Widget _buildEmailFields(AppLocalizations l10n, AppColors c) {
    final Widget fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildField(
          c: c,
          controller: _viewModel.emailController,
          hintText: l10n.loginEmail,
          prefixIcon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.username, AutofillHints.email],
          textInputAction: TextInputAction.next,
          onSubmitted: _passwordFocus.requestFocus,
        ),
        const SizedBox(height: 12),
        _buildField(
          c: c,
          controller: _viewModel.passwordController,
          focusNode: _passwordFocus,
          hintText: l10n.loginPassword,
          prefixIcon: Icons.lock_outline,
          obscureText: _obscurePassword,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.go,
          onSubmitted: _submit,
          suffix: IconButton(
            tooltip: _obscurePassword
                ? l10n.loginShowPassword
                : l10n.loginHidePassword,
            onPressed: _viewModel.isLoading
                ? null
                : () => setState(() => _obscurePassword = !_obscurePassword),
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: c.textSecondary,
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: _viewModel.isLoading ? null : _forgotPassword,
            child: Text(l10n.loginForgotPassword),
          ),
        ),
      ],
    );

    return AutofillGroup(
      key: const ValueKey('email-login'),
      // Only a successful login should offer to save the password.
      onDisposeAction: AutofillContextAction.cancel,
      child: fields,
    );
  }

  Widget _buildTokenFields(AppLocalizations l10n, AppColors c) {
    return Column(
      key: const ValueKey('token-login'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildField(
          c: c,
          controller: _viewModel.tokenController,
          hintText: l10n.loginTokenHint,
          prefixIcon: Icons.badge_outlined,
          // Tokens are random characters, so any correction breaks them.
          autocorrect: false,
          textInputAction: TextInputAction.go,
          onSubmitted: _submit,
          suffix: TextButton(
            onPressed: _viewModel.isLoading ? null : _pasteToken,
            child: Text(l10n.loginPaste),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.loginTokenHelp,
          style: TextStyle(fontSize: 12, color: c.textSecondary),
        ),
      ],
    );
  }

  Widget _buildField({
    required AppColors c,
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    required TextInputAction textInputAction,
    required VoidCallback onSubmitted,
    FocusNode? focusNode,
    TextInputType? keyboardType,
    Iterable<String>? autofillHints,
    bool obscureText = false,
    bool autocorrect = true,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: _fieldRadius,
          borderSide: BorderSide(color: color, width: width),
        );

    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: !_viewModel.isLoading,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      textInputAction: textInputAction,
      obscureText: obscureText,
      autocorrect: autocorrect,
      enableSuggestions: autocorrect,
      onChanged: (_) => _viewModel.clearMessage(),
      // Replaces the default, which would close the keyboard between fields.
      onEditingComplete: onSubmitted,
      style: TextStyle(color: c.textPrimary),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: c.textSecondary),
        filled: true,
        fillColor: c.fieldFill,
        prefixIcon: Icon(prefixIcon, color: c.primary, size: 20),
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: border(c.fieldBorder),
        focusedBorder: border(c.primary, 1.5),
        disabledBorder: border(c.fieldBorder.withValues(alpha: 0.7)),
      ),
    );
  }

  Widget _buildSubmitButton(AppLocalizations l10n, AppColors c) {
    return ElevatedButton(
      onPressed: _viewModel.isLoading ? null : _submit,
      style: ElevatedButton.styleFrom(
        backgroundColor: kBrandPrimary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: kBrandPrimary.withValues(alpha: 0.65),
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        textStyle: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      child: _viewModel.isLoading
          ? SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: Colors.white,
                semanticsLabel: l10n.loginInProgress,
              ),
            )
          : Text(l10n.loginButton),
    );
  }

  Widget _buildOrDivider(AppLocalizations l10n, AppColors c) {
    return Row(
      spacing: 12,
      children: [
        Expanded(child: Divider(height: 1, color: c.divider)),
        Text(
          l10n.loginOr,
          style: TextStyle(fontSize: 12, color: c.textSecondary),
        ),
        Expanded(child: Divider(height: 1, color: c.divider)),
      ],
    );
  }

  /// Apple only allows its logo and title in black or white.
  Widget _buildAppleButton(AppLocalizations l10n, AppColors c) {
    final Color color = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;
    return _buildAlternativeButton(
      c: c,
      foreground: color,
      icon: CustomPaint(
        size: const Size(17, 20),
        painter: AppleLogoPainter(color: color),
      ),
      label: l10n.loginApple,
      onPressed: () => _logIn(_viewModel.loginWithApple),
    );
  }

  Widget _buildAlternativeButton({
    required AppColors c,
    required Widget icon,
    required String label,
    required VoidCallback onPressed,
    Color? foreground,
  }) {
    return OutlinedButton.icon(
      onPressed: _viewModel.isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: foreground ?? c.textPrimary,
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        side: BorderSide(color: c.fieldBorder),
        textStyle: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      icon: icon,
      label: Text(label),
    );
  }

  String _errorText(AppLocalizations l10n, LoginError error) {
    return switch (error) {
      LoginError.missingCredentials => l10n.loginErrorMissingCredentials,
      LoginError.missingToken => l10n.loginErrorMissingToken,
      LoginError.missingEmail => l10n.loginErrorMissingEmail,
      LoginError.invalidEmail => l10n.loginErrorInvalidEmail,
      LoginError.wrongCredentials => l10n.loginErrorWrongCredentials,
      LoginError.deactivated => l10n.loginErrorDeactivated,
      LoginError.tooManyAttempts => l10n.loginErrorTooManyAttempts,
      LoginError.network => l10n.loginErrorNetwork,
      LoginError.tokenInvalid => l10n.loginErrorTokenInvalid,
      LoginError.tokenUsed => l10n.loginErrorTokenUsed,
      LoginError.tokenExpired => l10n.loginErrorTokenExpired,
      LoginError.unknown => l10n.loginErrorUnknown,
    };
  }
}

/// Brand header: the logo mark and a welcome line on the app's blue gradient.
/// [compact] keeps only a small mark.
class _LoginHeader extends StatelessWidget {
  const _LoginHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.primaryDark, c.primary],
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top,
        bottom: _cardOverlap,
      ),
      child: AnimatedSize(
        duration: _resizeDuration,
        curve: Curves.easeOutCubic,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: compact ? 8 : 24),
          child: Column(
            children: [
              _LogoMark(height: compact ? 40 : 88),
              if (!compact) ...[
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.loginWelcome,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The white logo mark, [height] tall. The launcher icon asset has wide empty
/// margins, which are cropped off here.
class _LogoMark extends StatelessWidget {
  const _LogoMark({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Align(
        widthFactor: 0.5,
        heightFactor: 0.6,
        child: Image.asset(
          'assets/icon_android_foreground.png',
          height: height / 0.6,
          width: height / 0.6,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

/// Switches between Khmer and English. Shows the language it switches to, in
/// that language, so it can be found without reading the current one.
class _LanguageButton extends StatelessWidget {
  const _LanguageButton();

  @override
  Widget build(BuildContext context) {
    final bool isKhmer = Localizations.localeOf(context).languageCode == 'km';
    return TextButton.icon(
      onPressed: () =>
          LocaleController.instance.setLocale(Locale(isKhmer ? 'en' : 'km')),
      style: TextButton.styleFrom(foregroundColor: Colors.white),
      icon: const Icon(Icons.language_outlined, size: 18),
      label: Text(isKhmer ? 'English' : 'ភាសាខ្មែរ'),
    );
  }
}

class _LoginMessageBox extends StatelessWidget {
  const _LoginMessageBox({
    required this.message,
    required this.icon,
    required this.color,
    required this.background,
  });

  final String message;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final c = appColors(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: _fieldRadius,
        ),
        child: Row(
          spacing: 10,
          children: [
            Icon(icon, color: color, size: 20),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
