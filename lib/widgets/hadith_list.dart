import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/hadith.dart';
import '../utils/database_helper.dart';
import '../utils/dorar_parser.dart';
import 'hadith_card.dart';

class HadithList extends StatefulWidget {
  final String keyword;
  final bool useDatabase;
  final String? sourceFilter;

  const HadithList({
    super.key,
    required this.keyword,
    this.useDatabase = false,
    this.sourceFilter,
  });

  @override
  State<HadithList> createState() => _HadithListState();
}

class _HadithListState extends State<HadithList> {
  final List<Hadith> _allHadiths = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  int _currentPage = 1;
  String _sortBy = 'number';
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void didUpdateWidget(covariant HadithList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.keyword != widget.keyword) {
      _loadInitialData();
    }
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _allHadiths.clear();
      _currentPage = 1;
    });

    try {
      List<Hadith> results;
      if (widget.useDatabase) {
        results = await _fetchFromDatabase();
      } else {
        results = await _fetchFromApi(widget.keyword, _currentPage);
      }
      
      setState(() {
        _allHadiths.addAll(results);
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading initial data: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<List<Hadith>> _fetchFromDatabase() async {
    return await _dbHelper.getHadithsBySource(
      widget.sourceFilter ?? '',
      query: widget.keyword.trim(),
    );
  }

  Future<List<Hadith>> _fetchFromApi(String keyword, int page) async {
    final searchKeyword = widget.sourceFilter != null && keyword.isEmpty
        ? widget.sourceFilter!
        : (widget.sourceFilter != null ? "${widget.sourceFilter} $keyword" : keyword);

    debugPrint('Searching API with: $searchKeyword, Page: $page');

    final url = 'https://dorar.net/dorar_api.json?skey=$searchKeyword&p=$page';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      List<Hadith> results = DorarParser.parse(response.body);
      
      // If we have a source filter, strictly apply it after parsing
      if (widget.sourceFilter != null) {
        debugPrint('Filtering for source: ${widget.sourceFilter}');
        results = results.where((h) {
          final match = h.source.contains(widget.sourceFilter!);
          if (!match) debugPrint('Excluded hadith from: ${h.source}');
          return match;
        }).toList();
      }
      
      return results;
    } else {
      throw Exception('Failed to load results from API');
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;

    setState(() => _isLoadingMore = true);

    try {
      _currentPage++;
      final newHadiths = await _fetchFromApi(widget.keyword, _currentPage);

      if (newHadiths.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('لا توجد نتائج إضافية')),
          );
        }
      } else {
        setState(() {
          _allHadiths.addAll(newHadiths);
        });
      }
    } catch (e) {
      debugPrint('Error loading more: $e');
      _currentPage--; 
    } finally {
      setState(() => _isLoadingMore = false);
    }
  }

  void _sortHadiths() {
    if (_sortBy == 'number') {
      _allHadiths.sort((a, b) => a.number.compareTo(b.number));
    } else if (_sortBy == 'rawi') {
      _allHadiths.sort((a, b) => a.rawi.compareTo(b.rawi));
    }
  }

  @override
  Widget build(BuildContext context) {
    _sortHadiths();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: Row(
            children: [
              const Spacer(),
              const Text('ترتيب حسب: '),
              DropdownButton<String>(
                value: _sortBy,
                items: const [
                  DropdownMenuItem(value: 'number', child: Text('الرقم')),
                  DropdownMenuItem(value: 'rawi', child: Text('الراوي')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _sortBy = value;
                    });
                  }
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoading && _allHadiths.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : _allHadiths.isEmpty
                  ? const Center(child: Text('لا توجد بيانات مطابقة.'))
                  : ListView.builder(
                      itemCount: _allHadiths.length + 1,
                      itemBuilder: (context, index) {
                        if (index < _allHadiths.length) {
                          return HadithCard(hadith: _allHadiths[index]);
                        } else {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: _isLoadingMore
                                ? const Center(child: CircularProgressIndicator())
                                : ElevatedButton.icon(
                                    onPressed: _loadMore,
                                    icon: const Icon(Icons.add),
                                    label: const Text('تحميل المزيد'),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      backgroundColor: Colors.amber[800],
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  ),
                          );
                        }
                      },
                    ),
        ),
      ],
    );
  }
}
