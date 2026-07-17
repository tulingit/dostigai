import 'package:flutter/material.dart';
import 'dart:io';
import '../core/theme.dart';
import '../core/theme_provider.dart';
import 'package:image_picker/image_picker.dart';

class CreateScreen extends StatefulWidget {
  const CreateScreen({super.key});

  @override
  State<CreateScreen> createState() => _CreateScreenState();
}

class _CreateScreenState extends State<CreateScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _orgNameController = TextEditingController();
  final _regNumberController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();

  DateTime? _selectedDate;
  File? _imageFile;
  bool _isSubmitting = false;
  String _category = 'Sport';

  final List<String> _categories = ['Sport', 'Life', 'Extreme'];
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _fullNameController.dispose();
    _orgNameController.dispose();
    _regNumberController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setState(() => _imageFile = File(pickedFile.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Ошибка при выборе фото'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2000),
      lastDate: now,
      builder: (context, child) {
        final accent = ThemeProvider.accent(context);
        return Theme(
          data: Theme.of(context).copyWith(
            datePickerTheme: DatePickerThemeData(
              backgroundColor: const Color(0xFF1E1E1E),
              headerForegroundColor: Colors.white,
              headerBackgroundColor: accent,
              dayForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) return Colors.white;
                return Colors.white;
              }),
              dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return accent;
                }
                return null;
              }),
              todayForegroundColor: WidgetStateProperty.all(accent),
              surfaceTintColor: Colors.transparent,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Укажите дату проведения'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Добавьте фото-подтверждение'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    // Симуляция отправки администратору
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Row(
          children: [
            Icon(Icons.check_circle, color: ThemeProvider.accent(context), size: 28),
            const SizedBox(width: 10),
            const Text(
              'Заявка отправлена!',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
        content: Text(
          'Ваше достижение отправлено на проверку администратору.\n\n'
          'Процесс проверки:\n'
          '1️⃣ Администратор проверяет данные\n'
          '2️⃣ Запрашивает подтверждение у организации\n'
          '3️⃣ После подтверждения достижение появится в ленте\n\n'
          'Ожидайте уведомления.',
          style: const TextStyle(
            color: Color(0xFFB3B3B3),
            height: 1.5,
            fontSize: 13,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _clearForm();
            },
            child: Text(
              'Понятно',
              style: TextStyle(color: ThemeProvider.accent(context), fontSize: 16),
            ),
          ),
        ],
      ),
    );

    setState(() => _isSubmitting = false);
  }

  void _clearForm() {
    _fullNameController.clear();
    _orgNameController.clear();
    _regNumberController.clear();
    _phoneController.clear();
    _emailController.clear();
    _descriptionController.clear();
    _category = 'Sport';
    _selectedDate = null;
    setState(() => _imageFile = null);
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
          'Новое достижение',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Заголовок с иконкой ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [ThemeProvider.accent(context), ThemeProvider.accentSecondary(context)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.emoji_events,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Новое достижение',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Заполните форму для отправки\nна проверку администратору',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // --- Раздел: Личные данные ---
              _buildSectionTitle('Личные данные', secondaryColor),
              const SizedBox(height: 12),

              _buildTextField(
                controller: _fullNameController,
                label: 'ФИО',
                hint: 'Иванов Иван Иванович',
                icon: Icons.person,
                textColor: textColor,
                validator: (v) =>
                    v?.isEmpty ?? true ? 'Введите ФИО' : null,
              ),
              const SizedBox(height: 12),

              _buildTextField(
                controller: _regNumberController,
                label: 'Регистрационный номер',
                hint: 'Например: A-12345-24',
                icon: Icons.tag,
                textColor: textColor,
                validator: (v) =>
                    v?.isEmpty ?? true ? 'Введите номер' : null,
              ),
              const SizedBox(height: 12),

              _buildDatePicker(surfaceColor, textColor, secondaryColor),

              const SizedBox(height: 20),

              // --- Раздел: Организация ---
              _buildSectionTitle('Организация', secondaryColor),
              const SizedBox(height: 12),

              _buildTextField(
                controller: _orgNameController,
                label: 'Название организации',
                hint: 'Спортивный клуб "Вымпел"',
                icon: Icons.business,
                textColor: textColor,
                validator: (v) =>
                    v?.isEmpty ?? true ? 'Укажите организацию' : null,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _phoneController,
                      label: 'Телефон',
                      hint: '+7 (999) 123-45-67',
                      icon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      textColor: textColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      controller: _emailController,
                      label: 'Email',
                      hint: 'club@example.com',
                      icon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      textColor: textColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // --- Раздел: Достижение ---
              _buildSectionTitle('Достижение', secondaryColor),
              const SizedBox(height: 12),

              _buildCategorySelector(surfaceColor, textColor, secondaryColor),
              const SizedBox(height: 12),

              _buildTextField(
                controller: _descriptionController,
                label: 'Описание достижения',
                hint: 'Кратко опишите, что было сделано...',
                icon: Icons.description,
                maxLines: 3,
                textColor: textColor,
              ),

              const SizedBox(height: 20),

              // --- Раздел: Фото-подтверждение ---
              _buildSectionTitle('Фото-подтверждение', secondaryColor),
              const SizedBox(height: 12),

              _buildImagePicker(surfaceColor, textColor, secondaryColor),

              const SizedBox(height: 12),

              // Подсказка
              Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 16, color: ThemeProvider.accent(context)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Обязательно приложите фото диплома, сертификата или другого подтверждающего документа',
                      style: TextStyle(color: secondaryColor, fontSize: 11, height: 1.3),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // --- Кнопка отправки ---
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeProvider.accent(context),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.send, size: 20),
                            SizedBox(width: 10),
                            Text(
                              'Отправить на проверку',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 8),

              // Текст о проверке
              Center(
                child: Text(
                  'После отправки администратор проверит данные\nи свяжется с организацией для подтверждения',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: secondaryColor,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color color) {
    return Text(
      title,
      style: TextStyle(
        color: color,
        fontSize: 13,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color textColor,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    final accent = ThemeProvider.accent(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? const Color(0xFF1E1E1E) : AppTheme.inputFill(context);
    final hintColor = isDark ? const Color(0xFF666666) : AppTheme.textSecondaryLight;
    final labelColor = isDark ? const Color(0xFFB3B3B3) : AppTheme.textSecondaryLight;
    
    return Container(
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        style: TextStyle(color: textColor, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          hintStyle: TextStyle(color: hintColor, fontSize: 13),
          labelStyle: TextStyle(color: labelColor, fontSize: 13),
          prefixIcon: Icon(icon, color: accent, size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: accent, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.red, width: 1),
          ),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildDatePicker(Color surfaceColor, Color textColor, Color secondaryColor) {
    final accent = ThemeProvider.accent(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? const Color(0xFF1E1E1E) : AppTheme.inputFill(context);
    final hintColor = isDark ? const Color(0xFF666666) : AppTheme.textSecondaryLight;
    
    return Container(
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: _selectDate,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.calendar_today,
                  color: accent, size: 20),
              const SizedBox(width: 12),
              Text(
                _selectedDate == null ? 'Дата проведения' : '${_selectedDate!.day}.${_selectedDate!.month}.${_selectedDate!.year}',
                style: TextStyle(
                  color:
                      _selectedDate == null ? hintColor : (isDark ? Colors.white : AppTheme.textMainLight),
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              if (_selectedDate != null)
                GestureDetector(
                  onTap: () => setState(() => _selectedDate = null),
                  child: Icon(Icons.close,
                      color: hintColor, size: 18),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelector(
      Color surfaceColor, Color textColor, Color secondaryColor) {
    final accent = ThemeProvider.accent(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? const Color(0xFF1E1E1E) : AppTheme.inputFill(context);
    final unselectedColor = isDark ? const Color(0xFFB3B3B3) : AppTheme.textSecondaryLight;
    final unselectedBorder = isDark ? const Color(0xFF3A3A3A) : AppTheme.cardBorder(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Row(
              children: [
                Icon(Icons.category, color: accent, size: 20),
                const SizedBox(width: 12),
                Text(
                  'Категория',
                  style: TextStyle(color: secondaryColor, fontSize: 13),
                ),
              ],
            ),
          ),
          Row(
            children: _categories.map((cat) {
              final isSelected = _category == cat;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    onTap: () => setState(() => _category = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? accent
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? accent
                              : unselectedBorder,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            cat == 'Sport'
                                ? Icons.directions_run
                                : cat == 'Life'
                                    ? Icons.self_improvement
                                    : Icons.flash_on,
                            color: isSelected
                                ? Colors.white
                                : unselectedColor,
                            size: 22,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cat,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : unselectedColor,
                              fontSize: 11,
                              fontWeight: isSelected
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
      ),
    );
  }

  Widget _buildImagePicker(Color surfaceColor, Color textColor, Color secondaryColor) {
    final accent = ThemeProvider.accent(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillColor = isDark ? const Color(0xFF1E1E1E) : AppTheme.inputFill(context);
    final hintColor = isDark ? const Color(0xFFB3B3B3) : AppTheme.textSecondaryLight;
    
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(14),
        border: _imageFile == null
            ? Border.all(
                color: accent.withValues(alpha: 0.3),
                width: 1.5,
                strokeAlign: BorderSide.strokeAlignInside,
              )
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: _imageFile != null
          ? Stack(
              fit: StackFit.expand,
              children: [
                Image.file(
                  _imageFile!,
                  fit: BoxFit.cover,
                ),
                // Оверлей с кнопкой замены
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.edit,
                          color: Colors.white, size: 18),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle,
                            color: ThemeProvider.accent(context), size: 14),
                        const SizedBox(width: 4),
                        const Text(
                          'Фото прикреплено',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : GestureDetector(
              onTap: _pickImage,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ThemeProvider.accent(context).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.add_photo_alternate_outlined,
                      color: ThemeProvider.accent(context),
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Нажмите, чтобы загрузить фото',
                    style: TextStyle(
                      color: hintColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'JPG, PNG до 12 МБ',
                    style: TextStyle(
                      color: secondaryColor,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}