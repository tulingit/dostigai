import 'package:dostigai_flutter/models/achievement.dart';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/theme_provider.dart';
import '../data/achievements_data.dart';
import '../widgets/post_card.dart';

class PeopleScreen extends StatefulWidget {
  const PeopleScreen({super.key});

  @override
  State<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends State<PeopleScreen> {
  late Future<List<Achievement>> _achievementsFuture;
  final AchievementsRepository _repo = AchievementsRepository();

  String _selectedCategory = 'All';
  String _searchQuery = '';
  String _sortBy = 'date';

  final TextEditingController _searchController = TextEditingController();

  static const List<String> _categories = ['All', 'Sport', 'Life', 'Extreme'];

  @override
  void initState() {
    super.initState();
    _achievementsFuture = _repo.getAchievements();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    setState(() {
      _achievementsFuture = _repo.getAchievements();
    });
  }

  List<Achievement> _processAchievements(List<Achievement> items) {
    var result = List<Achievement>.from(items);

    if (_selectedCategory != 'All') {
      result = result
          .where((a) =>
              a.category.toLowerCase() == _selectedCategory.toLowerCase())
          .toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result
          .where((a) => a.title.toLowerCase().contains(query))
          .toList();
    }

    switch (_sortBy) {
      case 'likes':
        result.sort((a, b) => b.likes.compareTo(a.likes));
        break;
      case 'rarity':
        result.sort((a, b) => a.rarityPercent.compareTo(b.rarityPercent));
        break;
      case 'date':
      default:
        result.sort((a, b) => b.date.compareTo(a.date));
        break;
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Achievement>>(
      future: _achievementsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: ThemeProvider.accent(context)),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 64, color: Color(0xFF666666)),
                  const SizedBox(height: 16),
                  const Text(
                    'Ошибка загрузки',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _refreshData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeProvider.accent(context),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(
            child: Text('Нет данных',
                style: TextStyle(color: Color(0xFF666666))),
          );
        }

        final allItems = snapshot.data!;
        // Показываем только чужие достижения
        final otherItems = allItems.where((a) => a.userId != 'user1').toList();
        final processedItems = _processAchievements(otherItems);

        return _buildList(context, processedItems);
      },
    );
  }

  Widget _buildList(BuildContext context, List<Achievement> processedItems) {
    final searchBar = _buildSearchBar();
    final filterRow = _buildFilterRow();

    if (processedItems.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 16),
            searchBar,
            filterRow,
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.3,
              child: _buildEmptyState(),
            ),
            const SizedBox(height: 100),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 100),
        itemCount: processedItems.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) return searchBar;
          if (index == 1) return filterRow;
          final itemIndex = index - 2;
          final item = processedItems[itemIndex];
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 300 + (itemIndex * 50)),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return Transform.scale(
                scale: 0.95 + (0.05 * value),
                child: Opacity(
                  opacity: value,
                  child: child,
                ),
              );
            },
            child: PostCard(
              achievement: item,
              onLike: () async {
                final updatedList = await _repo.getAchievements();
                final target =
                    updatedList.firstWhere((a) => a.id == item.id);
                target.likes++;
                await _repo.saveAchievements(updatedList);
                setState(() {});
              },
              onRefresh: _refreshData,
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppTheme.textMainLight;
    final hintColor = isDark ? const Color(0xFF666666) : const Color(0xFF999999);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        style: TextStyle(color: textColor),
        decoration: InputDecoration(
          hintText: 'Поиск достижений...',
          hintStyle: TextStyle(color: hintColor),
          prefixIcon: Icon(Icons.search, color: hintColor, size: 22),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: hintColor, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: AppTheme.inputFill(context),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: ThemeProvider.accent(context), width: 1),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unselectedColor = isDark ? const Color(0xFF2A2A2A) : AppTheme.chipBackground(context);
    final unselectedBorder = isDark ? const Color(0xFF3A3A3A) : AppTheme.cardBorder(context);
    final unselectedText = isDark ? const Color(0xFFB3B3B3) : AppTheme.textSecondaryLight;
    final menuColor = isDark ? const Color(0xFF2A2A2A) : Colors.white;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((category) {
                  final isSelected = _selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => _selectedCategory = category),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? ThemeProvider.accent(context)
                              : unselectedColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? ThemeProvider.accent(context)
                                : unselectedBorder,
                          ),
                        ),
                        child: Text(
                          category == 'All' ? 'Все' : category,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : unselectedText,
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _sortBy = value),
            color: menuColor,
            icon: Icon(Icons.sort, color: unselectedText, size: 22),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            itemBuilder: (context) => [
              _buildSortOption('date', 'По дате', Icons.calendar_today),
              _buildSortOption('likes', 'По лайкам', Icons.favorite),
              _buildSortOption('rarity', 'По редкости', Icons.whatshot),
            ],
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildSortOption(
      String value, String label, IconData icon) {
    final isSelected = _sortBy == value;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: isSelected
                ? ThemeProvider.accent(context)
                : const Color(0xFFB3B3B3),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFFB3B3B3),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (isSelected) ...[
            const Spacer(),
            Icon(Icons.check, color: ThemeProvider.accent(context), size: 18),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final bool isSearchOrFilter =
        _searchQuery.isNotEmpty || _selectedCategory != 'All';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSearchOrFilter
                  ? Icons.search_off
                  : Icons.people_outline,
              size: 72,
              color: const Color(0xFF3A3A3A),
            ),
            const SizedBox(height: 20),
            Text(
              isSearchOrFilter ? 'Ничего не найдено' : 'Нет достижений',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isSearchOrFilter
                  ? 'Попробуйте изменить параметры поиска'
                  : 'У других пользователей пока нет достижений',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF666666),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}