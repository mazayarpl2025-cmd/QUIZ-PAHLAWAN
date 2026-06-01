import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _prefillLastEmail();
  }

  Future<void> _prefillLastEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('user_email') ?? '';
      if (!mounted) return;
      if (_emailController.text.trim().isEmpty && email.isNotEmpty) {
        _emailController.text = email;
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty) {
      Get.snackbar('Error', 'Email tidak boleh kosong',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (password.isEmpty) {
      Get.snackbar('Error', 'Password tidak boleh kosong',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    setState(() => _isLoading = true);

    final user = await AuthService.loginWithEmail(
      email: email,
      password: password,
    );

    setState(() => _isLoading = false);

    if (user != null) {
      Get.offAllNamed('/home');
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);

    final user = await AuthService.signInWithGoogle();

    setState(() => _isLoading = false);

    if (user != null) {
      Get.offAllNamed('/home');
    }
  }

  Future<void> _handleFacebookSignIn() async {
    setState(() => _isLoading = true);

    final user = await AuthService.signInWithFacebook();

    setState(() => _isLoading = false);

    if (user != null) {
      Get.offAllNamed('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final card = Theme.of(context).cardColor;
    final textColor =
        Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final hintColor =
        Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.8) ??
            Colors.black54;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 60),

              // LOGO
              Image.asset(
                Theme.of(context).brightness == Brightness.light
                    ? 'assets/logo.lightmode.png'
                    : 'assets/logo.darkmode.png',
                width: 100,
              ),

              const SizedBox(height: 20),

              // TITLE
              Text(
                'Login Ke Akun Anda',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
              ),

              const SizedBox(height: 8),
              Text(
                'Masukkan email dan password Anda',
                style: TextStyle(color: hintColor, fontSize: 13),
              ),

              const SizedBox(height: 30),

              // EMAIL
              _inputField(
                context: context,
                controller: _emailController,
                icon: Icons.email_outlined,
                hint: 'Email',
                keyboardType: TextInputType.emailAddress,
              ),

              const SizedBox(height: 15),

              // PASSWORD
              _inputField(
                context: context,
                controller: _passwordController,
                icon: Icons.lock_outline,
                hint: 'Password',
                obscure: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: hintColor,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
              ),

              const SizedBox(height: 25),

              // LOGIN BUTTON
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'LOGIN',
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                        ),
                ),
              ),

              const SizedBox(height: 12),

              // FORGOT PASSWORD
              TextButton(
                onPressed: () {
                  Get.snackbar('Info', 'Fitur lupa password akan segera hadir',
                      snackPosition: SnackPosition.BOTTOM);
                },
                child: Text(
                  'Lupa Password ?',
                  style: TextStyle(color: hintColor),
                ),
              ),

              const SizedBox(height: 20),

              // OR LINE - MOVED ABOVE SOCIAL BUTTONS
              Row(
                children: [
                  Expanded(child: Divider(color: hintColor)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text('atau', style: TextStyle(color: hintColor)),
                  ),
                  Expanded(child: Divider(color: hintColor)),
                ],
              ),

              const SizedBox(height: 20),

              // SOCIAL LOGIN - GOOGLE & FACEBOOK IN ONE ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _socialButton(
                    context,
                    Icons.g_mobiledata_rounded,
                    Colors.red.shade600,
                    'Google',
                    onTap: _isLoading ? null : _handleGoogleSignIn,
                  ),
                  const SizedBox(width: 16),
                  _socialButton(
                    context,
                    Icons.facebook,
                    Colors.blue.shade700,
                    'Facebook',
                    onTap: _isLoading ? null : _handleFacebookSignIn,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // SIGN UP LINK
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Belum punya akun? ',
                    style: TextStyle(color: hintColor),
                  ),
                  TextButton(
                    onPressed: () {
                      Get.toNamed('/signup');
                    },
                    child: Text(
                      'Daftar',
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required BuildContext context,
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    final card = Theme.of(context).cardColor;
    final textColor =
        Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final hintColor =
        Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.8) ??
            Colors.black54;

    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: textColor),
        hintText: hint,
        hintStyle: TextStyle(color: hintColor),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: card.withOpacity(0.95),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _socialButton(
    BuildContext context,
    IconData icon,
    Color iconColor,
    String label, {
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _isLoading ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: theme.textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
