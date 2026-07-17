import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  final ThemeModeSetting currentTheme;
  final AccentColors? currentAccentColors;
  final ValueChanged<ThemeModeSetting>? onThemeChanged;
  final ValueChanged<AccentColors>? onAccentColorsChanged;

  const SettingsScreen({
    super.key,
    this.currentTheme = ThemeModeSetting.dark,
    this.currentAccentColors,
    this.onThemeChanged,
    this.onAccentColorsChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ThemeModeSetting _selectedTheme = ThemeModeSetting.dark;
  AccentColors _selectedAccent = AccentColors.orange;

  // Для RGB слайдера
  double _r = 255;
  double _g = 94;
  double _b = 0;
  bool _useCustomColor = false;

  @override
  void initState() {
    super.initState();
    // Безопасно инициализируем значениями по умолчанию
    _selectedTheme = widget.currentTheme;
    _selectedAccent = widget.currentAccentColors ?? AccentColors.orange;
    _r = _selectedAccent.primary.r.toInt().toDouble();
    _g = _selectedAccent.primary.g.toInt().toDouble();
    _b = _selectedAccent.primary.b.toInt().toDouble();
  }

  void _applyTheme(ThemeModeSetting mode) {
    setState(() => _selectedTheme = mode);
    // Вызываем callback если передан, иначе обращаемся к ThemeProvider напрямую
    widget.onThemeChanged?.call(mode);
    final provider = ThemeProvider.of(context);
    provider?.onThemeChanged(mode);
  }

  void _applyAccent(AccentColors colors) {
    setState(() {
      _selectedAccent = colors;
      _useCustomColor = false;
      _r = colors.primary.r.toInt().toDouble();
      _g = colors.primary.g.toInt().toDouble();
      _b = colors.primary.b.toInt().toDouble();
    });
    final provider = ThemeProvider.of(context);
    provider?.onAccentColorsChanged(colors);
  }

  void _applyCustomAccent() {
    final colors = AccentColors.fromRGB(_r.round(), _g.round(), _b.round());
    setState(() {
      _selectedAccent = colors;
      _useCustomColor = true;
    });
    final provider = ThemeProvider.of(context);
    provider?.onAccentColorsChanged(colors);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.primaryDark : AppTheme.primaryLight;
    final surfaceColor = isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight;
    final textColor = isDark ? AppTheme.textMain : AppTheme.textMainLight;
    final secondaryColor =
        isDark ? AppTheme.textSecondary : AppTheme.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text(
          'Настройки',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // ── РАЗДЕЛ: ТЕМА ──
          _sectionHeader('Тема оформления', secondaryColor),
          const SizedBox(height: 12),
          _buildThemeSelector(textColor, surfaceColor),
          const SizedBox(height: 28),

          // ── РАЗДЕЛ: ЦВЕТОВАЯ ГАММА (предустановки) ──
          _sectionHeader('Цветовая гамма', secondaryColor),
          const SizedBox(height: 12),
          _buildPresetColors(textColor, surfaceColor),
          const SizedBox(height: 20),

          // ── РАЗДЕЛ: СВОЙ ЦВЕТ (RGB) ──
          _sectionHeader('Свой цвет (RGB)', secondaryColor),
          const SizedBox(height: 12),
          _buildRgbPicker(textColor, surfaceColor),
          const SizedBox(height: 24),

          // ── ПРЕДПРОСМОТР ──
          _sectionHeader('Предпросмотр', secondaryColor),
          const SizedBox(height: 12),
          _buildPreview(textColor, surfaceColor),
          const SizedBox(height: 28),

          // ── РАЗДЕЛ: УВЕДОМЛЕНИЯ ──
          _sectionHeader('Уведомления', secondaryColor),
          const SizedBox(height: 12),
          _buildNotificationTiles(textColor, surfaceColor),
          const SizedBox(height: 28),

          // ── РАЗДЕЛ: ЯЗЫК ──
          _sectionHeader('Язык', secondaryColor),
          const SizedBox(height: 12),
          _buildLanguageTile(textColor, surfaceColor),
          const SizedBox(height: 28),

          // ── РАЗДЕЛ: О ПРИЛОЖЕНИИ ──
          _sectionHeader('О приложении', secondaryColor),
          const SizedBox(height: 12),
          _buildAboutTile(textColor, surfaceColor),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.8,
      ),
    );
  }

  // ── СЕЛЕКТОР ТЕМЫ ──

  Widget _buildThemeSelector(Color textColor, Color surfaceColor) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: ThemeModeSetting.values.map((mode) {
          final isSelected = _selectedTheme == mode;
          return Expanded(
            child: GestureDetector(
              onTap: () => _applyTheme(mode),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? ThemeProvider.accent(context).withValues(alpha: 0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      mode.icon,
                      color: isSelected
                          ? ThemeProvider.accent(context)
                          : const Color(0xFF666666),
                      size: 26,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mode.label,
                      style: TextStyle(
                        color: isSelected
                            ? ThemeProvider.accent(context)
                            : const Color(0xFFB3B3B3),
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── ПРЕДУСТАНОВКИ ЦВЕТОВ ──

  Widget _buildPresetColors(Color textColor, Color surfaceColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Выберите цветовую схему',
            style: TextStyle(color: textColor, fontSize: 13),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: AccentColors.presets.map((colors) {
              final isSelected = _selectedAccent.primary.toARGB32() == colors.primary.toARGB32() &&
                  !_useCustomColor;
              return GestureDetector(
                onTap: () => _applyAccent(colors),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colors.primary, colors.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: colors.primary.withValues(alpha: 0.5),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 28)
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── RGB ПИКЕР ──

  Widget _buildRgbPicker(Color textColor, Color surfaceColor) {
    final previewColor = Color.fromARGB(255, _r.round(), _g.round(), _b.round());

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Превью цвета
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: previewColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: previewColor.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RGB (${_r.round()}, ${_g.round()}, ${_b.round()})',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '#${previewColor.toARGB32().toRadixString(16).substring(2).toUpperCase().padLeft(6, '0')}',
                      style: const TextStyle(
                        color: Color(0xFF666666),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Кнопка "Применить"
              GestureDetector(
                onTap: _applyCustomAccent,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: ThemeProvider.accent(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Применить',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // R
          _rgbSlider(
            label: 'R',
            value: _r,
            color: Colors.red,
            onChanged: (v) => setState(() => _r = v),
          ),
          const SizedBox(height: 4),

          // G
          _rgbSlider(
            label: 'G',
            value: _g,
            color: Colors.green,
            onChanged: (v) => setState(() => _g = v),
          ),
          const SizedBox(height: 4),

          // B
          _rgbSlider(
            label: 'B',
            value: _b,
            color: Colors.blue,
            onChanged: (v) => setState(() => _b = v),
          ),
        ],
      ),
    );
  }

  Widget _rgbSlider({
    required String label,
    required double value,
    required Color color,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 20,
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFFB3B3B3),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 6,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayShape:
                  const RoundSliderOverlayShape(overlayRadius: 20),
              activeTrackColor: color,
              inactiveTrackColor: const Color(0xFF2A2A2A),
              thumbColor: color,
              overlayColor: color.withValues(alpha: 0.12),
            ),
            child: Slider(
              value: value,
              min: 0,
              max: 255,
              divisions: 255,
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 36,
          child: Text(
            '${value.round()}',
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // ── ПРЕДПРОСМОТР ЭЛЕМЕНТОВ ──

  Widget _buildPreview(Color textColor, Color surfaceColor) {
    final accent = ThemeProvider.accent(context);
    final accentSec = ThemeProvider.accentSecondary(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Кнопка
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [accent, accentSec],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'Основная кнопка',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Аутлайн кнопка
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: accent, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      'Контурная',
                      style: TextStyle(
                        color: accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // Заливной чип
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent, accentSec],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Активный',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Контурный чип
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent, width: 1),
                  color: accent.withValues(alpha: 0.08),
                ),
                child: Text(
                  'Неактивный',
                  style: TextStyle(
                    color: accent,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Иконка в круге
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent, accentSec],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child:
                    const Icon(Icons.star, color: Colors.black, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── УВЕДОМЛЕНИЯ ──

  Widget _buildNotificationTiles(Color textColor, Color surfaceColor) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _switchTile(
            icon: Icons.notifications_outlined,
            title: 'Push-уведомления',
            subtitle: 'О новых достижениях и лайках',
            value: true,
            onChanged: (_) {},
            textColor: textColor,
          ),
          const Divider(
              color: Color(0xFF2A2A2A), height: 1, indent: 52),
          _switchTile(
            icon: Icons.mail_outline,
            title: 'Email-рассылка',
            subtitle: 'Еженедельный дайджест',
            value: false,
            onChanged: (_) {},
            textColor: textColor,
          ),
          const Divider(
              color: Color(0xFF2A2A2A), height: 1, indent: 52),
          _switchTile(
            icon: Icons.emoji_events_outlined,
            title: 'Челленджи',
            subtitle: 'Уведомления о новых испытаниях',
            value: true,
            onChanged: (_) {},
            textColor: textColor,
          ),
        ],
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color textColor,
  }) {
    final accent = ThemeProvider.accent(context);
    return SwitchListTile(
      secondary: Icon(icon, color: accent, size: 22),
      title: Text(title,
          style: TextStyle(color: textColor, fontSize: 14)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: Color(0xFF666666), fontSize: 11)),
      value: value,
      onChanged: onChanged,
      activeThumbColor: accent,
      activeTrackColor: accent.withValues(alpha: 0.3),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }

  // ── ЯЗЫК ──

  Widget _buildLanguageTile(Color textColor, Color surfaceColor) {
    final accent = ThemeProvider.accent(context);
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: const Icon(Icons.language, color: Color(0xFFFF5E00), size: 22),
        title: Text('Язык', style: TextStyle(color: textColor, fontSize: 14)),
        subtitle: const Text('Русский',
            style: TextStyle(color: Color(0xFF666666), fontSize: 11)),
        trailing: Icon(Icons.arrow_forward_ios,
            color: accent, size: 16),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // ── О ПРИЛОЖЕНИИ ──

  Widget _buildAboutTile(Color textColor, Color surfaceColor) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info_outline,
                color: Color(0xFFFF5E00), size: 22),
            title: Text('Версия',
                style: TextStyle(color: textColor, fontSize: 14)),
            trailing: const Text('1.0.0',
                style: TextStyle(color: Color(0xFF666666), fontSize: 13)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          ),
          const Divider(
              color: Color(0xFF2A2A2A), height: 1, indent: 52),
          ListTile(
            leading: const Icon(Icons.description_outlined,
                color: Color(0xFFFF5E00), size: 22),
            title: Text('Пользовательское соглашение',
                style: TextStyle(color: textColor, fontSize: 14)),
            trailing: const Icon(Icons.arrow_forward_ios,
                color: Color(0xFF666666), size: 16),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          ),
          const Divider(
              color: Color(0xFF2A2A2A), height: 1, indent: 52),
          ListTile(
            leading: const Icon(Icons.shield_outlined,
                color: Color(0xFFFF5E00), size: 22),
            title: Text('Политика конфиденциальности',
                style: TextStyle(color: textColor, fontSize: 14)),
            trailing: const Icon(Icons.arrow_forward_ios,
                color: Color(0xFF666666), size: 16),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          ),
        ],
      ),
    );
  }
}