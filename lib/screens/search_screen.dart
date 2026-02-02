import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _searchTerm = '';
  bool _isSearching = false;
  List<Map<String, dynamic>> _results = [];

  void _performSearch(AppProvider provider) async {
    if (_searchTerm.trim().isEmpty) {
      setState(() => _results = []);
      return;
    }

    setState(() => _isSearching = true);

    // Simulate async search to not block UI
    await Future.delayed(const Duration(milliseconds: 100));

    final term = _searchTerm.toLowerCase();
    final results = <Map<String, dynamic>>[];

    // Naive search implementation
    // In a real app with large text, isolate or optimized index is needed
    for (var b = 0; b < provider.bibleData.length; b++) {
      final book = provider.bibleData[b];
      for (var c = 0; c < book.chapters.length; c++) {
        final chapter = book.chapters[c];
        for (var v = 0; v < chapter.length; v++) {
          final verseText = chapter[v];
          if (verseText.toLowerCase().contains(term)) {
            results.add({
              'bookIndex': b,
              'chapterIndex': c,
              'verseIndex': v,
              'bookName': book.name,
              'chapterNum': c + 1,
              'verseNum': v + 1,
              'text': verseText,
            });

            // Limit results for performance
            if (results.length >= 100) break;
          }
        }
        if (results.length >= 100) break;
      }
      if (results.length >= 100) break;
    }

    setState(() {
      _results = results;
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).primaryColor,
                          const Color(0xFF818CF8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(
                            context,
                          ).primaryColor.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      LucideIcons.search,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Global Search',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                      Text(
                        'Search across the entire Bible',
                        style: TextStyle(
                          color: Theme.of(context).disabledColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Search Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                onChanged: (val) {
                  _searchTerm = val;
                  if (val.isEmpty) setState(() => _results = []);
                },
                onSubmitted: (_) => _performSearch(provider),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Type to search...',
                  prefixIcon: const Icon(LucideIcons.search),
                  suffixIcon: _searchTerm.isNotEmpty
                      ? IconButton(
                          icon: const Icon(LucideIcons.x),
                          onPressed: () => setState(() {
                            _searchTerm = '';
                            _results = [];
                          }),
                        )
                      : null,
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(18),
                ),
              ),
            ),

            // Results
            Expanded(
              child: _isSearching
                  ? const Center(child: CircularProgressIndicator())
                  : _results.isEmpty && _searchTerm.isNotEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.bookOpen,
                            size: 48,
                            color: Theme.of(
                              context,
                            ).disabledColor.withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No matches found for "$_searchTerm"',
                            style: TextStyle(
                              color: Theme.of(context).disabledColor,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: _results.length,
                      itemBuilder: (context, index) {
                        final res = _results[index];
                        return GestureDetector(
                          onTap: () {
                            provider.navigateTo(
                              res['bookIndex'],
                              res['chapterIndex'],
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Theme.of(context).dividerColor,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${res['bookName']} ${res['chapterNum']}:${res['verseNum']}',
                                      style: TextStyle(
                                        color: Theme.of(context).primaryColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Icon(
                                      LucideIcons.chevronRight,
                                      size: 16,
                                      color: Theme.of(context).disabledColor,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                RichText(
                                  text: TextSpan(
                                    style: TextStyle(
                                      fontFamily: 'Noto Serif SC',
                                      fontSize: 16,
                                      height: 1.6,
                                      color: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium?.color,
                                    ),
                                    children: _highlightBorders(
                                      res['text'],
                                      _searchTerm,
                                      Theme.of(context).primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<TextSpan> _highlightBorders(String text, String term, Color color) {
    if (term.isEmpty) return [TextSpan(text: text)];
    final matches = term.allMatches(text.toLowerCase());

    // Simple naive split for now
    // A robust regex approach preserves case
    final lowerText = text.toLowerCase();
    final lowerTerm = term.toLowerCase();

    List<TextSpan> spans = [];
    int start = 0;
    int index = lowerText.indexOf(lowerTerm);

    while (index != -1) {
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + term.length),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            backgroundColor: color.withOpacity(0.1),
          ),
        ),
      );
      start = index + term.length;
      index = lowerText.indexOf(lowerTerm, start);
    }

    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }

    return spans.isEmpty ? [TextSpan(text: text)] : spans;
  }
}
