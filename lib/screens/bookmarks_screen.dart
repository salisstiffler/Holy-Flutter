import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';
import '../models/user_data.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  String _searchTerm = '';
  Set<String> _expandedIds = {};
  bool _isEditMode = false;
  Set<String> _selectedIds = {};

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final bookmarks = provider.bookmarks;

    // Filter logic
    final filteredBookmarks = bookmarks.where((b) {
      if (_searchTerm.isEmpty) return true;
      // In real implementation, we would also search text content, but we need async lookup for that
      // For now, just search IDs or book names if available in provider lookup
      return b.id.toLowerCase().contains(_searchTerm.toLowerCase()) ||
          b.bookId.toLowerCase().contains(_searchTerm.toLowerCase());
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).primaryColor,
                              Theme.of(context).primaryColor.withOpacity(0.7),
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
                          LucideIcons.bookmark,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bookmarks',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.color,
                            ),
                          ),
                          Text(
                            _isEditMode
                                ? '${_selectedIds.length} Selected'
                                : '${filteredBookmarks.length} saved',
                            style: TextStyle(
                              color: Theme.of(context).disabledColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (bookmarks.isNotEmpty)
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _isEditMode = !_isEditMode;
                          _selectedIds.clear();
                        });
                      },
                      icon: Icon(
                        _isEditMode ? LucideIcons.x : LucideIcons.edit2,
                        size: 18,
                      ),
                      label: Text(_isEditMode ? 'Cancel' : 'Edit'),
                      style: TextButton.styleFrom(
                        backgroundColor: Theme.of(context).cardColor,
                        foregroundColor: _isEditMode
                            ? Theme.of(context).textTheme.bodyMedium?.color
                            : Theme.of(context).primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Search
            if (!_isEditMode)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: TextField(
                  onChanged: (val) => setState(() => _searchTerm = val),
                  decoration: InputDecoration(
                    hintText: 'Search bookmarks...',
                    prefixIcon: const Icon(LucideIcons.search),
                    filled: true,
                    fillColor: Theme.of(context).cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 20,
                    ),
                  ),
                ),
              ),

            // List
            Expanded(
              child: filteredBookmarks.isEmpty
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
                            'No bookmarks found',
                            style: TextStyle(
                              color: Theme.of(context).disabledColor,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: filteredBookmarks.length,
                      itemBuilder: (context, index) {
                        final bookmark = filteredBookmarks[index];
                        final isSelected = _selectedIds.contains(bookmark.id);

                        return GestureDetector(
                          onTap: () {
                            if (_isEditMode) {
                              setState(() {
                                if (isSelected)
                                  _selectedIds.remove(bookmark.id);
                                else
                                  _selectedIds.add(bookmark.id);
                              });
                            } else {
                              // Navigate to verse
                              final bookIdx = provider.bibleData.indexWhere(
                                (b) =>
                                    b.id == bookmark.bookId ||
                                    b.name == bookmark.bookId,
                              );
                              if (bookIdx >= 0) {
                                provider.navigateTo(
                                  bookIdx,
                                  bookmark.chapter - 1,
                                );
                                // Switch to Reader tab (index 0)
                                // This requires access to Home Screen state controller,
                                // For now we just update provider and expect user to switch or we implement a global navigationcontroller event
                                // Or standard solution: provider field for 'activeTab'
                              }
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Theme.of(
                                      context,
                                    ).primaryColor.withOpacity(0.05)
                                  : Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isSelected
                                    ? Theme.of(context).primaryColor
                                    : Theme.of(context).dividerColor,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                if (_isEditMode)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 16),
                                    child: Icon(
                                      isSelected
                                          ? LucideIcons.checkSquare
                                          : LucideIcons.square,
                                      color: isSelected
                                          ? Theme.of(context).primaryColor
                                          : Theme.of(context).dividerColor,
                                    ),
                                  ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Theme.of(
                                                context,
                                              ).primaryColor.withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '${bookmark.bookId} ${bookmark.chapter}:${bookmark.startVerse}${bookmark.endVerse > bookmark.startVerse ? '-${bookmark.endVerse}' : ''}',
                                              style: TextStyle(
                                                color: Theme.of(
                                                  context,
                                                ).primaryColor,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          if (!_isEditMode)
                                            GestureDetector(
                                              onTap: () {
                                                // Delete single
                                                provider.toggleBookmark(
                                                  bookmark,
                                                );
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  8,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.red.withOpacity(
                                                    0.1,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: const Icon(
                                                  LucideIcons.trash2,
                                                  size: 16,
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        // In real app, we need to fetch text asynchronously or store snippet
                                        "Verse text preview...",
                                        style: TextStyle(
                                          fontFamily:
                                              'Noto Serif SC', // Simplified
                                          fontSize: 16,
                                          height: 1.6,
                                          color: Theme.of(
                                            context,
                                          ).textTheme.bodyMedium?.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // Batch Action Bar
            if (_isEditMode && _selectedIds.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton.icon(
                  onPressed: () {
                    for (var id in _selectedIds) {
                      final b = bookmarks.firstWhere((x) => x.id == id);
                      provider.toggleBookmark(b);
                    }
                    setState(() {
                      _selectedIds.clear();
                      _isEditMode = false;
                    });
                  },
                  icon: const Icon(LucideIcons.trash2),
                  label: Text('Delete ${_selectedIds.length} bookmarks'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
