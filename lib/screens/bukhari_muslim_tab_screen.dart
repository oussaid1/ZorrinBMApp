import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../widgets/custom_search_bar.dart';
import '../widgets/hadith_card.dart';
import '../models/hadith.dart';
import '../utils/dorar_parser.dart';
import '../utils/database_helper.dart';
import '../main.dart';

class BukhariMuslimTabScreen extends StatefulWidget {
  const BukhariMuslimTabScreen({super.key});

  @override
  State<BukhariMuslimTabScreen> createState() => _BukhariMuslimTabScreenState();
}

class _BukhariMuslimTabScreenState extends State<BukhariMuslimTabScreen> {
  final TextEditingController _tabSearchController = TextEditingController();
  
  // Track futures separately to control when they reload
  late Future<List<Hadith>> _bukhariFuture;
  late Future<List<Hadith>> _muslimFuture;

  @override
  void initState() {
    super.initState();
    // Load data immediately on widget creation
    _bukhariFuture = _fetchAndLogHadiths('صحيح البخاري');
    _muslimFuture = _fetchAndLogHadiths('صحيح مسلم');
  }

  void _onSearchTriggered() {
    setState(() {
      _bukhariFuture = _fetchAndLogHadiths('صحيح البخاري');
      _muslimFuture = _fetchAndLogHadiths('صحيح مسلم');
    });
  }

  Future<List<Hadith>> _fetchAndLogHadiths(String source) async {
    final keyword = _tabSearchController.text.trim();
    final searchKeyword = keyword.isEmpty ? source : "$source $keyword";
    final url = 'https://dorar.net/dorar_api.json?skey=$searchKeyword';
    
    debugPrint('--- API Fetch Start ---');
    debugPrint('Source: $source');
    debugPrint('URL: $url');

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        debugPrint('Response received successfully.');
        final hadiths = DorarParser.parse(response.body);
        
        debugPrint('Parsed Hadiths count: ${hadiths.length}');
        
        // Strict filtering by source as requested previously
        final filtered = hadiths.where((h) => h.source.contains(source)).toList();
        debugPrint('Filtered Hadiths count for "$source": ${filtered.length}');
        debugPrint('--- API Fetch End ---');
        return filtered;
      } else {
        debugPrint('API Error: ${response.statusCode}');
        throw Exception('Failed to load from API');
      }
    } catch (e) {
      debugPrint('Fetch Error: $e');
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    _onSearchTriggered();
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المصادر الحديثية'),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: Icon(isDark ? Icons.dark_mode : Icons.mode_night_outlined),
              onPressed: () => showThemeDialog(context),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(120),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: CustomSearchBar(
                    controller: _tabSearchController,
                    onSearch: (q) => _onSearchTriggered(),
                  ),
                ),
                const TabBar(
                  indicatorWeight: 3,
                  isScrollable: true,
                  tabs: [
                    Tab(text: 'البخاري'),
                    Tab(text: 'مسلم'),
                    Tab(text: 'مصادر أخرى'),
                  ],
                ),
              ],
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildApiTab(_bukhariFuture),
            _buildApiTab(_muslimFuture),
            const OtherSourcesTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildApiTab(Future<List<Hadith>> future) {
    return FutureBuilder<List<Hadith>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('خطأ: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('لا توجد نتائج مطابقة.'));
        }

        final hadiths = snapshot.data!;
        return ListView.builder(
          itemCount: hadiths.length,
          itemBuilder: (context, index) {
            return HadithCard(hadith: hadiths[index]);
          },
        );
      },
    );
  }
}

class OtherSourcesTab extends StatelessWidget {
  const OtherSourcesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final DatabaseHelper dbHelper = DatabaseHelper();

    return FutureBuilder<List<String>>(
      future: dbHelper.getAllSourcesExcept(['صحيح البخاري', 'صحيح مسلم']),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('لا توجد مصادر أخرى متاحة حالياً. يرجى المزامنة.'));
        }

        final sources = snapshot.data!;
        return ListView.builder(
          itemCount: sources.length,
          itemBuilder: (context, index) {
            return ListTile(
              title: Text(sources[index]),
              leading: const Icon(Icons.library_books, color: Colors.amber),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SourceHadithsScreen(source: sources[index]),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class SourceHadithsScreen extends StatelessWidget {
  final String source;
  const SourceHadithsScreen({super.key, required this.source});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(source),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Hadith>>(
        future: _fetchDirectly(source),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('خطأ: ${snapshot.error}'));
          }
          final hadiths = snapshot.data ?? [];
          return ListView.builder(
            itemCount: hadiths.length,
            itemBuilder: (context, index) => HadithCard(hadith: hadiths[index]),
          );
        },
      ),
    );
  }

  Future<List<Hadith>> _fetchDirectly(String source) async {
    final url = 'https://dorar.net/dorar_api.json?skey=$source';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final list = DorarParser.parse(response.body);
      return list.where((h) => h.source.contains(source)).toList();
    }
    return [];
  }
}
