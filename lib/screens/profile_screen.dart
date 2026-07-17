import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../core/theme.dart';
import '../core/theme_provider.dart';
import 'settings_screen.dart';

/// Категория-интерес пользователя
class _Interest {
  final String name;
  final String label;
  final IconData icon;
  final LinearGradient gradient;
  bool selected;

  _Interest({
    required this.name,
    required this.label,
    required this.icon,
    required this.gradient,
    this.selected = false,
  });
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _avatarFile;
  bool _isEditing = false;

  // Данные профиля
  final _nameController = TextEditingController(text: 'Михаил');
  final _statusController = TextEditingController(text: 'Достигай и побеждай');
  String _location = 'Санкт-Петербург';

  // Интересы
  late List<_Interest> _interests;

  final ImagePicker _picker = ImagePicker();

  // Статистика
  static const int _totalAchievements = 12;
  static const double _averageRarity = 43.7;
  static const double _progressPercent = 68.5;
  final int _totalLikes = 170;

  @override
  void initState() {
    super.initState();
    _interests = [
      _Interest(
        name: 'Sport',
        label: 'Спорт',
        icon: Icons.directions_run,
        gradient: AppTheme.gradientSport,
        selected: true,
      ),
      _Interest(
        name: 'Life',
        label: 'Жизнь',
        icon: Icons.self_improvement,
        gradient: AppTheme.gradientLife,
        selected: true,
      ),
      _Interest(
        name: 'Extreme',
        label: 'Экстрим',
        icon: Icons.flash_on,
        gradient: AppTheme.gradientExtreme,
        selected: false,
      ),
    ];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 90,
      );
      if (pickedFile != null) {
        setState(() => _avatarFile = File(pickedFile.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ошибка при выборе фото'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _toggleEdit() {
    setState(() => _isEditing = !_isEditing);
    if (!_isEditing) {
      // Сохранить (заглушка)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Профиль сохранён'),
          backgroundColor: Color(0xFFFF5E00),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor =
        isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;
    final surfaceColor = isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight;
    final bgColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // --- Шапка с градиентом ---
          _buildGradientHeader(textColor, secondaryColor),

          // --- Контент ---
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Аватар + имя + настройки
                  _buildProfileHeader(textColor, secondaryColor, surfaceColor),
                  const SizedBox(height: 16),

                  if (_isEditing) ...[
                    // Режим редактирования
                    _buildEditForm(textColor, secondaryColor, surfaceColor),
                  ] else ...[
                    // Режим просмотра
                    _buildStatus(textColor, secondaryColor),
                    const SizedBox(height: 16),

                    // Местоположение
                    _buildLocationChip(textColor, secondaryColor),
                    const SizedBox(height: 20),

                    // Интересы
                    _buildInterestsSection(textColor, surfaceColor),
                    const SizedBox(height: 20),

                    // Статистика
                    _buildStatsGrid(textColor, surfaceColor, secondaryColor),
                    const SizedBox(height: 20),

                    // Прогресс
                    _buildProgressCard(textColor, surfaceColor, secondaryColor),
                    const SizedBox(height: 24),

                    // Последние достижения (мини-галерея)
                    _buildRecentAchievements(textColor, surfaceColor),
                    const SizedBox(height: 24),

                    // Кнопка редактирования
                    _buildEditButton(secondaryColor),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────── ГРАДИЕНТНАЯ ШАПКА ───────────────

  Widget _buildGradientHeader(Color textColor, Color secondaryColor) {
    return SliverAppBar(
      expandedHeight: 180,
      pinned: false,
      floating: false,
      stretch: true,
      backgroundColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                ThemeProvider.accent(context),
                ThemeProvider.accentSecondary(context).withValues(alpha: 0.8),
                const Color(0xFF121212).withValues(alpha: 0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.4, 1.0],
            ),
          ),
          child: Stack(
            children: [
              // Декоративные круги
              Positioned(
                top: -40,
                right: -20,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFFF5E00).withValues(alpha: 0.15),
                        Colors.transparent,
                      ],
                      begin: Alignment.center,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 20,
                left: -30,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFFFAB00).withValues(alpha: 0.1),
                        Colors.transparent,
                      ],
                      begin: Alignment.center,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              // Кнопка настроек
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                right: 12,
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.settings_outlined,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  onPressed: () {
                    final provider = ThemeProvider.of(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SettingsScreen(
                          currentTheme: provider?.themeMode ?? ThemeModeSetting.dark,
                          currentAccentColors: provider?.accentColors,
                          onThemeChanged: (mode) => provider?.onThemeChanged(mode),
                          onAccentColorsChanged: (colors) => provider?.onAccentColorsChanged(colors),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────── ПРОФИЛЬ: АВАТАР + ИМЯ ───────────────

  Widget _buildProfileHeader(
      Color textColor, Color secondaryColor, Color surfaceColor) {
    return Row(
      children: [
        // Аватар
        GestureDetector(
          onTap: _isEditing ? _pickAvatar : null,
          child: Stack(
            children: [
              Container(
                width: 88,
                height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [ThemeProvider.accent(context), ThemeProvider.accentSecondary(context)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: ThemeProvider.accent(context).withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
                child: ClipOval(
                  child: _avatarFile != null
                      ? Image.file(
                          _avatarFile!,
                          fit: BoxFit.cover,
                          width: 88,
                          height: 88,
                        )
                      : const Icon(
                          Icons.person,
                          size: 44,
                          color: Colors.white,
                        ),
                ),
              ),
              if (_isEditing)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: ThemeProvider.accent(context),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF121212), width: 2),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 18),
        // Имя + статистика
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _nameController.text,
                style: TextStyle(
                  color: textColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  _miniStat(Icons.emoji_events, '$_totalAchievements', 'дост.'),
                  const SizedBox(width: 16),
                  _miniStat(Icons.favorite, '$_totalLikes', 'лайки'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniStat(IconData icon, String value, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryColor = isDark ? const Color(0xFFB3B3B3) : AppTheme.textSecondaryLight;
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: ThemeProvider.accent(context)),
        const SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            color: isDark ? Colors.white : AppTheme.textMainLight,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: secondaryColor,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ─────────────── СТАТУС ───────────────

  Widget _buildStatus(Color textColor, Color secondaryColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.format_quote,
              color: ThemeProvider.accent(context), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _statusController.text,
              style: TextStyle(
                color: secondaryColor,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────── ЛОКАЦИЯ ───────────────

  Widget _buildLocationChip(Color textColor, Color secondaryColor) {
    return Row(
      children: [
        Icon(Icons.location_on_outlined,
            color: ThemeProvider.accent(context), size: 16),
        const SizedBox(width: 6),
        Text(
          _location,
          style: TextStyle(color: secondaryColor, fontSize: 13),
        ),
      ],
    );
  }

  // ─────────────── ИНТЕРЕСЫ ───────────────

  Widget _buildInterestsSection(Color textColor, Color surfaceColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unselectedColor = isDark ? const Color(0xFF2A2A2A) : AppTheme.chipBackground(context);
    final unselectedBorder = isDark ? const Color(0xFF3A3A3A) : AppTheme.cardBorder(context);
    final unselectedIcon = isDark ? const Color(0xFF666666) : AppTheme.textSecondaryLight;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Мои интересы',
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_isEditing)
              GestureDetector(
                onTap: _toggleEdit,
                child: Text(
                  'Готово',
                  style: TextStyle(
                    color: ThemeProvider.accent(context),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: _interests.map((interest) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: _isEditing
                      ? () => setState(
                          () => interest.selected = !interest.selected)
                      : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: interest.selected
                          ? interest.gradient
                          : null,
                      color: interest.selected
                          ? null
                          : unselectedColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: interest.selected
                            ? Colors.transparent
                            : unselectedBorder,
                      ),
                      boxShadow: interest.selected
                          ? [
                              BoxShadow(
                                color: interest.gradient.colors[0]
                                    .withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          interest.icon,
                          color: interest.selected
                              ? Colors.white
                              : unselectedIcon,
                          size: 28,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          interest.label,
                          style: TextStyle(
                            color: interest.selected
                                ? Colors.white
                                : unselectedIcon,
                            fontSize: 12,
                            fontWeight: interest.selected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ─────────────── СТАТИСТИКА ───────────────

  Widget _buildStatsGrid(
      Color textColor, Color surfaceColor, Color secondaryColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Статистика',
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _statCard(
                icon: Icons.emoji_events,
                value: '$_totalAchievements',
                label: 'Достижений',
                gradient: AppTheme.gradientSport,
                textColor: textColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                icon: Icons.favorite,
                value: '$_totalLikes',
                label: 'Лайков',
                gradient: AppTheme.gradientExtreme,
                textColor: textColor,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                icon: Icons.whatshot,
                value: '${_averageRarity.toStringAsFixed(0)}%',
                label: 'Редкость',
                gradient: AppTheme.gradientLife,
                textColor: textColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCard({
    required IconData icon,
    required String value,
    required String label,
    required LinearGradient gradient,
    required Color textColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryColor = isDark ? const Color(0xFF666666) : AppTheme.textSecondaryLight;
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
            ),
            child: Icon(icon, color: Colors.black, size: 18),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: secondaryColor,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────── ПРОГРЕСС ───────────────

  Widget _buildProgressCard(
      Color textColor, Color surfaceColor, Color secondaryColor) {
    final color = _progressPercent > 70
        ? ThemeProvider.accent(context)
        : (_progressPercent > 40
            ? const Color(0xFF00C8FF)
            : const Color(0xFF6C63FF));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progressBg = isDark ? const Color(0xFF2A2A2A) : AppTheme.chipBackground(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Общий прогресс',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textColor),
              ),
              Row(
                children: [
                  Text(
                    '${_progressPercent.toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_upward,
                      color: color, size: 16),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: _progressPercent / 100,
              backgroundColor: progressBg,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.info_outline,
                  size: 12, color: const Color(0xFFFF5E00)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Осталось ${(100 - _progressPercent).toStringAsFixed(0)}% до полного профиля',
                  style: TextStyle(color: secondaryColor, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────── НЕДАВНИЕ ДОСТИЖЕНИЯ ───────────────

  Widget _buildRecentAchievements(Color textColor, Color surfaceColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Недавние достижения',
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _miniAchievementCard(AppTheme.gradientSport, 'Марафон', '42 км'),
              const SizedBox(width: 10),
              _miniAchievementCard(AppTheme.gradientLife, 'ЗОЖ', '30 дней'),
              const SizedBox(width: 10),
              _miniAchievementCard(AppTheme.gradientExtreme, 'Парашют', '4000м'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniAchievementCard(
      LinearGradient gradient, String title, String subtitle) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppTheme.textMainLight;
    final secondaryColor = isDark ? const Color(0xFF666666) : AppTheme.textSecondaryLight;
    
    return Container(
      width: 110,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardSurface(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
            ),
            child: const Icon(Icons.star, color: Colors.black, size: 16),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: secondaryColor,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────── КНОПКА РЕДАКТИРОВАНИЯ ───────────────

  Widget _buildEditButton(Color secondaryColor) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: _toggleEdit,
        icon: Icon(Icons.edit_outlined, size: 20, color: ThemeProvider.accent(context)),
        label: Text('Редактировать профиль', style: TextStyle(color: ThemeProvider.accent(context))),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: ThemeProvider.accent(context)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  // ─────────────── ФОРМА РЕДАКТИРОВАНИЯ ───────────────

  Widget _buildEditForm(
      Color textColor, Color secondaryColor, Color surfaceColor) {
    final accent = ThemeProvider.accent(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? const Color(0xFF1E1E1E) : AppTheme.inputFill(context);
    final hintColor = isDark ? const Color(0xFF666666) : AppTheme.textSecondaryLight;
    final labelColor = isDark ? const Color(0xFFB3B3B3) : AppTheme.textSecondaryLight;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        // Имя
        _editField(
          controller: _nameController,
          label: 'Имя',
          icon: Icons.person,
          textColor: textColor,
          fillColor: fillColor,
          hintColor: hintColor,
          labelColor: labelColor,
        ),
        const SizedBox(height: 12),
        // Статус
        _editField(
          controller: _statusController,
          label: 'Статус',
          icon: Icons.edit_note,
          maxLines: 2,
          textColor: textColor,
          fillColor: fillColor,
          hintColor: hintColor,
          labelColor: labelColor,
        ),
        const SizedBox(height: 12),
        // Местоположение
        Container(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: InkWell(
            onTap: _pickLocation,
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      color: accent, size: 22),
                  const SizedBox(width: 12),
                  Text(
                    _location,
                    style: TextStyle(color: textColor, fontSize: 14),
                  ),
                  const Spacer(),
                  Icon(Icons.arrow_drop_down,
                      color: hintColor, size: 22),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Интересы (редактируемые)
        _buildInterestsSection(textColor, surfaceColor),
        const SizedBox(height: 24),

        // Кнопки
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  _clearEdit();
                  _toggleEdit();
                },
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppTheme.cardBorder(context)),
                  foregroundColor: hintColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Отмена'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _toggleEdit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text(
                  'Сохранить',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _editField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color textColor,
    required Color fillColor,
    required Color hintColor,
    required Color labelColor,
    int maxLines = 1,
  }) {
    final accent = ThemeProvider.accent(context);
    return Container(
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(color: textColor, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: labelColor, fontSize: 13),
          prefixIcon: Icon(icon, color: accent, size: 22),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: accent, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  void _pickLocation() {
    const cities = [
      'Москва',
      'Санкт-Петербург',
      'Казань',
      'Екатеринбург',
      'Новосибирск',
      'Краснодар',
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Выберите город',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...cities.map(
                (city) => ListTile(
                  title: Text(
                    city,
                    style: TextStyle(
                      color: _location == city
                          ? ThemeProvider.accent(context)
                          : Colors.white,
                      fontWeight: _location == city
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  leading: Icon(
                    _location == city
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: _location == city
                        ? ThemeProvider.accent(context)
                        : const Color(0xFF666666),
                  ),
                  onTap: () {
                    setState(() => _location = city);
                    Navigator.of(ctx).pop();
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _clearEdit() {
    _nameController.text = 'Михаил';
    _statusController.text = 'Достигай и побеждай';
    _location = 'Санкт-Петербург';
    for (final interest in _interests) {
      interest.selected = ['Sport', 'Life'].contains(interest.name);
    }
  }
}