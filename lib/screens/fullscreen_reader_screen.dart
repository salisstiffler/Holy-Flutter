import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/user_data.dart';

class FullscreenReaderScreen extends StatefulWidget {
  const FullscreenReaderScreen({super.key});

  @override
  State<FullscreenReaderScreen> createState() => _FullscreenReaderScreenState();
}

class _FullscreenReaderScreenState extends State<FullscreenReaderScreen>
    with SingleTickerProviderStateMixin {
  bool _showUI = false;
  bool _showArcMenu = false;
  String _interactionMode = 'none'; // 'none', 'bookmark', 'note'

  // For pagination logic, we'll simluate logic using PageView
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final book = provider.currentBook;
    final chapterLines = provider.currentChapter;

    // Naive pagination: 10 verses per page for demo
    // In real implementation, we need text layout measuring
    final versesPerPage = 8;
    final totalPages = (chapterLines.length / versesPerPage).ceil();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          GestureDetector(
            onTapUp: (details) {
              final width = MediaQuery.of(context).size.width;
              final dx = details.globalPosition.dx;
              if (dx < width / 3) {
                // Prev Page
                if (_currentPage > 0) {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                }
              } else if (dx > (width * 2) / 3) {
                // Next Page
                if (_currentPage < totalPages - 1) {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                }
              } else {
                // Toggle UI
                setState(() {
                  _showUI = !_showUI;
                  _showArcMenu = false;
                });
              }
            },
            child: PageView.builder(
              controller: _pageController,
              itemCount: totalPages,
              physics: const NeverScrollableScrollPhysics(), // Handle via taps
              onPageChanged: (idx) => setState(() => _currentPage = idx),
              itemBuilder: (context, pageIndex) {
                final start = pageIndex * versesPerPage;
                final end = (start + versesPerPage < chapterLines.length)
                    ? start + versesPerPage
                    : chapterLines.length;
                final pageVerses = chapterLines.sublist(start, end);

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 80,
                  ),
                  color: Colors.transparent, // Hit test
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...pageVerses.asMap().entries.map((entry) {
                        final idx = start + entry.key;
                        final verseText = entry.value;
                        final verseNum = idx + 1;
                        final isBookmarked = provider.isVerseBookmarked(
                          book.id,
                          provider.currentChapterIndex + 1,
                          verseNum,
                        );
                        final hasNote =
                            provider.getNote(
                              book.id,
                              provider.currentChapterIndex + 1,
                              verseNum,
                            ) !=
                            null;

                        return GestureDetector(
                          onTap: () {
                            if (_interactionMode == 'bookmark') {
                              provider.toggleBookmark(
                                RangeBookmark(
                                  id: "${book.id} ${provider.currentChapterIndex + 1}:$verseNum",
                                  bookId: book.id,
                                  chapter: provider.currentChapterIndex + 1,
                                  startVerse: verseNum,
                                  endVerse: verseNum,
                                ),
                              );
                            } else if (_interactionMode == 'note') {
                              // Open helper
                              _showNoteDialog(
                                context,
                                provider,
                                book.id,
                                provider.currentChapterIndex + 1,
                                verseNum,
                                verseText,
                              );
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 24),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: (_interactionMode != 'none')
                                  ? Theme.of(
                                      context,
                                    ).primaryColor.withOpacity(0.05)
                                  : Colors.transparent,
                              border: Border.all(
                                color: (_interactionMode != 'none')
                                    ? Theme.of(
                                        context,
                                      ).primaryColor.withOpacity(0.2)
                                    : Colors.transparent,
                                style: BorderStyle.solid,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$verseNum',
                                  style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    height: 2,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: verseText,
                                          style: TextStyle(
                                            color: Theme.of(
                                              context,
                                            ).textTheme.bodyLarge?.color,
                                            fontSize: provider.fontSize,
                                            height: 1.8,
                                            fontFamily: 'Noto Serif SC',
                                          ),
                                        ),
                                        if (isBookmarked)
                                          WidgetSpan(
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                left: 8,
                                              ),
                                              child: Icon(
                                                LucideIcons.bookmark,
                                                size: 16,
                                                color: Theme.of(
                                                  context,
                                                ).primaryColor,
                                              ),
                                            ),
                                          ),
                                        if (hasNote)
                                          WidgetSpan(
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                left: 8,
                                              ),
                                              child: Icon(
                                                LucideIcons.stickyNote,
                                                size: 16,
                                                color: Colors.orange,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                );
              },
            ),
          ),

          // Header
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            top: _showUI ? 0 : -100,
            left: 0,
            right: 0,
            child: Container(
              height: 100,
              padding: const EdgeInsets.only(top: 40, left: 20, right: 20),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${book.name} • ${provider.currentChapterIndex + 1}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.playCircle),
                    onPressed: () {
                      // Play TTS logic
                    },
                  ),
                ],
              ),
            ),
          ),

          // Footer Page Indicator
          Positioned(
            bottom: 30,
            right: 40,
            child: Text(
              '${_currentPage + 1} / $totalPages',
              style: TextStyle(
                color: Theme.of(context).disabledColor.withOpacity(0.5),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // FAB / Arc Menu
          if (_showUI)
            Positioned(
              bottom: 40,
              right: 30,
              child: SizedBox(
                width: 200,
                height: 200,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    if (_showArcMenu) ...[
                      _buildArcBtn(
                        0,
                        LucideIcons.logOut,
                        Colors.red,
                        () => Navigator.pop(context),
                      ),
                      _buildArcBtn(
                        1,
                        LucideIcons.stickyNote,
                        Colors.orange,
                        () {
                          setState(() {
                            _interactionMode = _interactionMode == 'note'
                                ? 'none'
                                : 'note';
                            _showArcMenu = false;
                          });
                        },
                      ),
                      _buildArcBtn(2, LucideIcons.bookmark, Colors.indigo, () {
                        setState(() {
                          _interactionMode = _interactionMode == 'bookmark'
                              ? 'none'
                              : 'bookmark';
                          _showArcMenu = false;
                        });
                      }),
                    ],
                    FloatingActionButton(
                      onPressed: () {
                        if (_interactionMode != 'none') {
                          setState(() => _interactionMode = 'none');
                        } else {
                          setState(() => _showArcMenu = !_showArcMenu);
                        }
                      },
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Icon(
                        _interactionMode != 'none'
                            ? LucideIcons.check
                            : (_showArcMenu
                                  ? LucideIcons.x
                                  : LucideIcons.edit2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildArcBtn(
    int index,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    // Simple offset calculation
    // -90deg (top), -135deg (top-left), -180deg (left)
    final offsets = [
      const Offset(0, -90),
      const Offset(-65, -65),
      const Offset(-90, 0),
    ];

    return Positioned(
      bottom: 0,
      right: 0,
      child: Transform.translate(
        offset: offsets[index],
        child: FloatingActionButton.small(
          heroTag: 'arc_$index',
          onPressed: onTap,
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }

  void _showNoteDialog(
    BuildContext context,
    AppProvider provider,
    String bookId,
    int chapter,
    int verse,
    String verseText,
  ) {
    final existingNote = provider.getNote(bookId, chapter, verse);
    String noteContent = existingNote?.text ?? "";
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('$bookId $chapter:$verse 笔记'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                verseText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Theme.of(context).disabledColor,
                  fontStyle: FontStyle.italic,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(text: noteContent),
                autofocus: true,
                maxLines: 5,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: '输入您的笔记...',
                ),
                onChanged: (val) => noteContent = val,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                provider.saveNote(
                  RangeNote(
                    id: existingNote?.id ?? DateTime.now().toIso8601String(),
                    bookId: bookId,
                    chapter: chapter,
                    startVerse: verse,
                    endVerse: verse,
                    text: noteContent,
                  ),
                );
                Navigator.pop(context);
                setState(() {
                  _interactionMode = 'none';
                  _showArcMenu = false;
                });
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }
}
