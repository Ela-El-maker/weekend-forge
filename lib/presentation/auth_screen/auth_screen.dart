import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';
import '../providers/auth_notifier.dart';
import '../../services/terminal_effects_service.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  bool _isLogin = true;
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _obscurePassword = true;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    HapticFeedback.mediumImpact();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    final name = _nameCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) return;
    if (!_isLogin && name.isEmpty) return;

    if (_isLogin) {
      await ref.read(authNotifierProvider.notifier).login(email, password);
    } else {
      await ref.read(authNotifierProvider.notifier).register(name, email, password);
    }

    if (!mounted) return;
    
    final authState = ref.read(authNotifierProvider);
    if (authState.isAuthenticated && authState.error == null) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.homeScreen,
        (r) => false,
      );
    }
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
    });
    _animController.reset();
    _animController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        children: [
          ScanlineOverlay(
            child: SafeArea(
              child: Builder(
                builder: (context) {
                  final authState = ref.watch(authNotifierProvider);
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 40),
                          _buildHeader(),
                          const SizedBox(height: 40),
                          _buildForm(),
                          const SizedBox(height: 16),
                          if (authState.error != null) _buildError(authState.error!),
                          const SizedBox(height: 24),
                          _buildSubmitBtn(authState.isLoading),
                          const SizedBox(height: 20),
                          _buildToggle(),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'WEEKEND_FORGE',
          style: TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 22,
            color: AppTheme.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _isLogin ? '// AUTHENTICATE_USER' : '// REGISTER_NEW_USER',
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 11,
            color: AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 16),
        Container(height: 1, color: AppTheme.border),
      ],
    );
  }

  Widget _buildForm() {
    return Column(
      children: [
        if (!_isLogin) ...[
          _buildField(
            controller: _nameCtrl,
            label: 'DISPLAY_NAME',
            hint: 'your_name',
          ),
          const SizedBox(height: 12),
        ],
        _buildField(
          controller: _emailCtrl,
          label: 'EMAIL_ADDRESS',
          hint: 'user@domain.com',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 12),
        _buildField(
          controller: _passwordCtrl,
          label: 'PASSWORD',
          hint: '••••••••',
          obscureText: _obscurePassword,
          suffix: GestureDetector(
            onTap: () => setState(() => _obscurePassword = !_obscurePassword),
            child: Text(
              _obscurePassword ? '[SHOW]' : '[HIDE]',
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 10,
                color: AppTheme.textMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 10,
            color: AppTheme.textMuted,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '>',
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 14,
                    color: AppTheme.primary,
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  obscureText: obscureText,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: const TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                      color: AppTheme.textMuted,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (suffix != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: suffix,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildError(String errorMsg) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.errorMuted,
        border: Border.all(color: AppTheme.error),
      ),
      child: Row(
        children: [
          const Text(
            '!ERR ',
            style: TextStyle(
              fontFamily: 'JetBrains Mono',
              fontSize: 11,
              color: AppTheme.error,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Text(
              errorMsg,
              style: const TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 11,
                color: AppTheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitBtn(bool isLoading) {
    return GestureDetector(
      onTap: isLoading ? null : _submit,
      child: Container(
        width: double.infinity,
        height: 48,
        color: isLoading ? AppTheme.primaryMuted : AppTheme.primary,
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: AppTheme.background,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  _isLogin ? '> AUTHENTICATE' : '> CREATE_ACCOUNT',
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 13,
                    color: AppTheme.background,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildToggle() {
    return Center(
      child: GestureDetector(
        onTap: _toggleMode,
        child: RichText(
          text: TextSpan(
            style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 11),
            children: [
              TextSpan(
                text: _isLogin ? 'No account? ' : 'Have account? ',
                style: const TextStyle(color: AppTheme.textMuted),
              ),
              TextSpan(
                text: _isLogin ? '[REGISTER]' : '[LOGIN]',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}