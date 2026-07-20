import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/theme_provider.dart';
import '../core/page_transitions.dart';
import '../data/auth_data.dart';
import '../widgets/bottom_nav.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthRepository _authRepo = AuthRepository();

  /// Имитация входа через соцсеть
  Future<void> _socialLogin(String method, String name) async {
    await _authRepo.setLoggedIn(
      userName: name,
      email: '',
      authMethod: method,
    );
    if (mounted) {
      Navigator.of(context).pushReplacement(
        SmoothPageTransitions.fadeScale(
          page: const BottomNav(),
        ),
      );
    }
  }

  /// Переход на экран регистрации
  void _goToRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const RegisterScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor =
        isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;
    final bgColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 60),

              // Логотип
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: ThemeProvider.primaryGradient(context),
                  boxShadow: [
                    BoxShadow(
                      color: ThemeProvider.accent(context).withValues(alpha: 0.4),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(Icons.emoji_events, color: Colors.white, size: 50),
                ),
              ),
              const SizedBox(height: 24),

              // Название
              Text(
                'Достигай',
                style: TextStyle(
                  color: textColor,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Достигай новых высот каждый день',
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 48),

              // Кнопка VK
              _buildSocialButton(
                label: 'Войти через VK ID',
                icon: Icons.videocam,
                color: const Color(0xFF0077FF),
                onTap: () => _socialLogin('vk', 'Пользователь VK'),
              ),
              const SizedBox(height: 12),

              // Кнопка Яндекс
              _buildSocialButton(
                label: 'Войти через Яндекс ID',
                icon: Icons.yard,
                color: const Color(0xFFFFCC00),
                textColor: Colors.black,
                onTap: () => _socialLogin('yandex', 'Пользователь Яндекса'),
              ),
              const SizedBox(height: 12),

              // Кнопка Google
              _buildSocialButton(
                label: 'Войти через Google',
                icon: Icons.g_mobiledata,
                color: const Color(0xFF4285F4),
                onTap: () => _socialLogin('google', 'Пользователь Google'),
              ),
              const SizedBox(height: 12),

              // Разделитель
              Row(
                children: [
                  Expanded(child: Divider(color: secondaryColor.withValues(alpha: 0.3))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('или', style: TextStyle(color: secondaryColor, fontSize: 13)),
                  ),
                  Expanded(child: Divider(color: secondaryColor.withValues(alpha: 0.3))),
                ],
              ),
              const SizedBox(height: 12),

              // Кнопка Email
              _buildEmailButton(textColor, secondaryColor),

              const SizedBox(height: 24),

              // Регистрация
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Нет аккаунта? ',
                    style: TextStyle(color: secondaryColor, fontSize: 13),
                  ),
                  GestureDetector(
                    onTap: _goToRegister,
                    child: Text(
                      'Зарегистрироваться',
                      style: TextStyle(
                        color: ThemeProvider.accent(context),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required String label,
    required IconData icon,
    required Color color,
    Color textColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: textColor, size: 24),
        label: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildEmailButton(Color textColor, Color secondaryColor) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: _goToRegister,
        icon: Icon(Icons.email_outlined, color: ThemeProvider.accent(context), size: 22),
        label: Text(
          'Войти по email',
          style: TextStyle(
            color: ThemeProvider.accent(context),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: ThemeProvider.accent(context)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}