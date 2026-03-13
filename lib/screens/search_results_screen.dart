import 'package:flutter/material.dart';
import '../widgets/hadith_list.dart';
import '../main.dart';

class SearchResultsScreen extends StatelessWidget {
  final String keyword;
  const SearchResultsScreen({super.key, required this.keyword});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('نتائج البحث'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
          IconButton(
            icon: Icon(isDark ? Icons.dark_mode : Icons.mode_night_outlined),
            onPressed: () => showThemeDialog(context),
          ),
        ],
      ),
      body: HadithList(keyword: keyword),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: isDark ? Colors.green[300] : Colors.black,
        unselectedItemColor: isDark ? Colors.white54 : Colors.black54,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.text_fields), label: 'حجم الخط'),
          BottomNavigationBarItem(icon: Icon(Icons.search_sharp), label: 'بحث متقدم'),
          BottomNavigationBarItem(icon: Icon(Icons.nightlight_round), label: 'قراءة ليلية'),
          BottomNavigationBarItem(icon: Icon(Icons.translate), label: 'تشكيل'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_none), label: 'تنبيهات علمية'),
        ],
      ),
    );
  }
}
