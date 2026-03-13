import 'package:flutter/material.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/category_card.dart';
import 'bukhari_muslim_tab_screen.dart';
import 'search_results_screen.dart';
import '../main.dart'; // To access _showThemeDialog or we can move it to utils

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  void _search(String query) {
    if (query.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Directionality(
          textDirection: TextDirection.rtl,
          child: SearchResultsScreen(keyword: query),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(isDark ? Icons.dark_mode : Icons.mode_night_outlined),
          onPressed: () => showThemeDialog(context),
        ),
        title: const Text(
          'الموسوعة الحديثية',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {},
          ),
        ],
      ),
      body: Stack(
        children: [
          Opacity(
            opacity: isDark ? 0.05 : 0.03,
            child: Center(
              child: Icon(Icons.brightness_low,
                  size: 400, color: isDark ? Colors.green[700] : Colors.green[900]),
            ),
          ),
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: CustomSearchBar(
                    controller: _searchController,
                    onSearch: _search,
                  ),
                ),
                const SizedBox(height: 20),
                CategoryCard(
                  title: 'البخاري ومسلم',
                  icon: Icons.menu_book_rounded,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Directionality(
                          textDirection: TextDirection.rtl,
                          child: BukhariMuslimTabScreen(),
                        ),
                      ),
                    );
                  },
                ),
                CategoryCard(
                  title: 'أحاديث منتشرة لا تصح',
                  icon: Icons.assignment_late_outlined,
                  onTap: () => _search('أحاديث منتشرة لا تصح'),
                ),
                CategoryCard(
                  title: 'Bukhari and Muslim',
                  icon: Icons.menu_book_rounded,
                  onTap: () => _search('Bukhari and Muslim'),
                ),
                CategoryCard(
                  title: 'اختبر معلوماتك',
                  icon: Icons.workspace_premium_outlined,
                  onTap: () {},
                ),
                CategoryCard(
                  title: 'المفضلة',
                  icon: Icons.bookmark_outline_rounded,
                  onTap: () {},
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
