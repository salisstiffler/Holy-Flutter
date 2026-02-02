import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/app_provider.dart';
import '../models/user_data.dart';
import 'fullscreen_reader_screen.dart';
import '../widgets/bible_drawer.dart';

class ReaderScreen extends StatelessWidget {
  const ReaderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.bibleData.isEmpty) {
      return const Center(child: Text("No Bible Data Loaded"));
    }

    final book = provider.currentBook;
    final chapterLines = provider.currentChapter;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1), // Indigo
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                LucideIcons.bookOpen,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              '圣经阅读',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
          ],
        ),
        elevation: 0,
        centerTitle: false,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(LucideIcons.menu, size: 22),
              onPressed: () => Scaffold.of(context).openDrawer(),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.maximize2, size: 20),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const FullscreenReaderScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const BibleDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Play chapter
        },
        backgroundColor: const Color(0xFF6366F1), // Indigo
        icon: const Icon(LucideIcons.playCircle, color: Colors.white),
        label: const Text(
          "播全章",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // This should match Image 1 with clean selector
          // The selector is already modified in previous steps, but we need to ensure it's below Daily Verse if strictly following design,
          // OR it stays sticky at top. Image 1 shows it below a large Daily Wisdom card.
          // But our current implementation has Daily Verse INSIDE ListView item 0.
          // Let's modify index 0 to include the selector bar below the Daily Card, inside the scrollable area?
          // OR keep it sticky. Image 1: The header "Creation . Chapter 1" looks sticky?
          // Actually, in Image 1, "Genesis . Chapter 1" is in a rounded card below the blue Daily Card.
          // So it scrolls with content.
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                80,
              ), // Add bottom padding for FAB
              itemCount: chapterLines.length + 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    children: [
                      // Daily Verse
                      if (provider.dailyVerse.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6366F1).withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      "今日灵修经文",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '"${provider.dailyVerse['text']}"',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '— ${provider.dailyVerse['book']} ${provider.dailyVerse['chapter']}:${provider.dailyVerse['verse']}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Chapter Selector Card
                      GestureDetector(
                        onTap: () => _showChapterSelector(context, provider),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Theme.of(context).dividerColor,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    LucideIcons.bookOpen,
                                    color: Theme.of(context).primaryColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    '${book.name} • 第 ${provider.currentChapterIndex + 1} 章',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                              Icon(
                                LucideIcons.chevronDown,
                                color: Theme.of(context).disabledColor,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Range Select button row (optional based on image)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () {
                              // Range select mode toggle?
                            },
                            icon: const Icon(LucideIcons.checkSquare, size: 16),
                            label: const Text("范围选择"),
                            style: TextButton.styleFrom(
                              backgroundColor: Theme.of(context).cardColor,
                              foregroundColor: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.color,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                final verseIndex = index - 1;

                if (verseIndex == chapterLines.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: provider.prevChapter,
                          icon: const Icon(LucideIcons.chevronLeft),
                          label: const Text('Prev'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).cardColor,
                            foregroundColor: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.color,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: Theme.of(context).dividerColor,
                              ),
                            ),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: provider.nextChapter,
                          icon: const Icon(LucideIcons.chevronRight),
                          label: const Text('Next'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).cardColor,
                            foregroundColor: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.color,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: Theme.of(context).dividerColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final verseText = chapterLines[verseIndex];
                final verseNum = verseIndex + 1;
                // Check if bookmarked
                final isBookmarked = provider.isVerseBookmarked(
                  book.id,
                  provider.currentChapterIndex + 1,
                  verseNum,
                );

                return GestureDetector(
                  onTap: () {
                    // Keep optional tap for range selection or other future features
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 24.0),
                    color: Colors.transparent, // Hit test
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: SizedBox(
                            width: 30,
                            child: Column(
                              children: [
                                Text(
                                  '$verseNum',
                                  style: TextStyle(
                                    color: isBookmarked
                                        ? Colors.red
                                        : Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: provider.fontSize * 0.75,
                                  ),
                                ),
                                if (isBookmarked)
                                  const Icon(
                                    LucideIcons.bookmark,
                                    size: 10,
                                    color: Colors.red,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                verseText,
                                style: GoogleFonts.notoSerifSc(
                                  fontSize: provider.fontSize,
                                  height: 1.8,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.5,
                                  color: isBookmarked
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.color,
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Action Row
                              Row(
                                children: [
                                  // TTS
                                  _VerseActionButton(
                                    icon: LucideIcons.volume2,
                                    label: "朗读",
                                    onTap: () {
                                      // Handle TTS
                                    },
                                  ),
                                  const SizedBox(width: 16),
                                  // Bookmark
                                  _VerseActionButton(
                                    icon: isBookmarked
                                        ? LucideIcons.bookmarkMinus
                                        : LucideIcons.bookmark,
                                    label: "收藏",
                                    isActive: isBookmarked,
                                    onTap: () {
                                      provider.toggleBookmark(
                                        RangeBookmark(
                                          id: "${book.id} ${provider.currentChapterIndex + 1}:$verseNum",
                                          bookId: book.id,
                                          chapter:
                                              provider.currentChapterIndex + 1,
                                          startVerse: verseNum,
                                          endVerse: verseNum,
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 16),
                                  // Share
                                  _VerseActionButton(
                                    icon: LucideIcons.share2,
                                    label: "分享",
                                    onTap: () {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "分享: ${book.id} ${provider.currentChapterIndex + 1}:$verseNum",
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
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
        ],
      ),
    );
  }

  void _showVerseOptions(
    BuildContext context,
    AppProvider provider,
    String bookId,
    String bookName,
    int chapter,
    int verse,
    String text,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isBookmarked = provider.isVerseBookmarked(bookId, chapter, verse);
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$bookName $chapter:$verse',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildOption(
                    context,
                    icon: isBookmarked
                        ? LucideIcons.bookmarkMinus
                        : LucideIcons.bookmarkPlus,
                    label: isBookmarked ? 'Remove Bookmark' : 'Bookmark',
                    color: isBookmarked
                        ? Colors.red
                        : Theme.of(context).primaryColor,
                    onTap: () {
                      provider.toggleBookmark(
                        RangeBookmark(
                          id: "$bookId $chapter:$verse",
                          bookId: bookId,
                          chapter: chapter,
                          startVerse: verse,
                          endVerse: verse,
                        ),
                      );
                      Navigator.pop(context);
                    },
                  ),
                  _buildOption(
                    context,
                    icon: LucideIcons.stickyNote,
                    label: 'Note',
                    color: Colors.green,
                    onTap: () {
                      Navigator.pop(context);
                      _showNoteEditor(
                        context,
                        provider,
                        bookId,
                        chapter,
                        verse,
                        text,
                      );
                    },
                  ),
                  _buildOption(
                    context,
                    icon: LucideIcons.copy,
                    label: 'Copy',
                    color: Colors.blue,
                    onTap: () {
                      // Copy to clipboard (requires service)
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Copied to clipboard')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  void _showNoteEditor(
    BuildContext context,
    AppProvider provider,
    String bookId,
    int chapter,
    int verse,
    String verseText,
  ) {
    // Check existing note
    final existingNote = provider.getNote(bookId, chapter, verse);
    String noteContent = existingNote?.text ?? "";
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Note for $bookId $chapter:$verse'),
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
                  hintText: 'Enter your thoughts...',
                ),
                onChanged: (val) => noteContent = val,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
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
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showChapterSelector(BuildContext context, AppProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ChapterSelectorModal(provider: provider),
    );
  }
}

class _ChapterSelectorModal extends StatefulWidget {
  final AppProvider provider;

  const _ChapterSelectorModal({required this.provider});

  @override
  State<_ChapterSelectorModal> createState() => _ChapterSelectorModalState();
}

class _ChapterSelectorModalState extends State<_ChapterSelectorModal> {
  late int _selectedBookIndex;
  late ScrollController _bookScrollController;
  late ScrollController _chapterScrollController;
  Map<int, GlobalKey> _bookKeys = {};

  @override
  void initState() {
    super.initState();
    _selectedBookIndex = widget.provider.currentBookIndex;
    _bookScrollController = ScrollController();
    _chapterScrollController = ScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrent();
    });
  }

  void _scrollToCurrent() {
    if (!mounted) return;

    // Auto-scroll books sidebar to TOP
    if (_bookScrollController.hasClients) {
      final double bookOffset = _selectedBookIndex * 48.0;
      _bookScrollController.animateTo(
        bookOffset.clamp(0, _bookScrollController.position.maxScrollExtent),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }

    // Chapters grid scrolling logic
    if (_chapterScrollController.hasClients) {
      if (_selectedBookIndex == widget.provider.currentBookIndex) {
        final int rowIndex = widget.provider.currentChapterIndex ~/ 4;
        // 20.0 is grid top padding. 60.0 is row height (44 item + 16 spacing)
        final double chapterOffset = 20.0 + (rowIndex * 60.0);
        _chapterScrollController.animateTo(
          chapterOffset.clamp(
            0,
            _chapterScrollController.position.maxScrollExtent,
          ),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        // Different book selected: Reset to top (Chapter 1)
        _chapterScrollController.animateTo(
          0.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    }
  }

  @override
  void dispose() {
    _bookScrollController.dispose();
    _chapterScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header / Handle
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).dividerColor.withOpacity(0.5),
                ),
              ),
            ),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).disabledColor.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          Expanded(
            child: Row(
              children: [
                // sidebar (Books)
                Expanded(
                  flex: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? Colors.black12
                          : const Color(0xFFF5F7FA), // Soft grey background
                      border: Border(
                        right: BorderSide(
                          color: Theme.of(
                            context,
                          ).dividerColor.withOpacity(0.5),
                        ),
                      ),
                    ),
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        controller: _bookScrollController,
                        itemCount: widget.provider.bibleData.length,
                        itemBuilder: (context, index) {
                          final book = widget.provider.bibleData[index];
                          final isSelected = index == _selectedBookIndex;

                          _bookKeys[index] ??= GlobalKey();

                          return SizedBox(
                            key: _bookKeys[index],
                            height: 48,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedBookIndex = index;
                                });
                                // Update the background reader content immediately
                                widget.provider.navigateTo(index, 0);

                                // Ensure the sidebar scrolls to the new selection
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  _scrollToCurrent();
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(
                                  vertical: 2,
                                  horizontal: 8,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                alignment: Alignment.centerLeft,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Theme.of(context).primaryColor
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  book.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.color
                                              ?.withOpacity(0.8),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // Main Content (Chapters)
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                        child: Text(
                          widget.provider.bibleData[_selectedBookIndex].name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      Expanded(
                        child: GridView.builder(
                          controller: _chapterScrollController,
                          padding: const EdgeInsets.all(20),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                childAspectRatio: 1.0,
                              ),
                          itemCount: widget
                              .provider
                              .bibleData[_selectedBookIndex]
                              .chapters
                              .length,
                          itemBuilder: (context, index) {
                            final isCurrentGlobalChapter =
                                _selectedBookIndex ==
                                    widget.provider.currentBookIndex &&
                                index == widget.provider.currentChapterIndex;

                            // Highlight chapter 1 by default if it's a different book
                            final isHighlight =
                                isCurrentGlobalChapter ||
                                (_selectedBookIndex !=
                                        widget.provider.currentBookIndex &&
                                    index == 0);

                            return MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: () {
                                  widget.provider.navigateTo(
                                    _selectedBookIndex,
                                    index,
                                  );
                                  Navigator.pop(context);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: isHighlight
                                        ? Theme.of(
                                            context,
                                          ).primaryColor.withOpacity(0.1)
                                        : Theme.of(context).cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isHighlight
                                          ? Theme.of(context).primaryColor
                                          : Theme.of(
                                              context,
                                            ).dividerColor.withOpacity(0.5),
                                      width: isHighlight ? 2 : 1,
                                    ),
                                    boxShadow: isHighlight
                                        ? []
                                        : [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.02,
                                              ),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isHighlight
                                          ? FontWeight.bold
                                          : FontWeight.w600,
                                      color: isHighlight
                                          ? Theme.of(context).primaryColor
                                          : Theme.of(
                                              context,
                                            ).textTheme.bodyMedium?.color,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerseActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  const _VerseActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: isActive
                ? Theme.of(context).primaryColor
                : Theme.of(context).disabledColor,
          ),
          // const SizedBox(width: 4),
          // Text(label, style: TextStyle(fontSize: 12, color: isActive ? Theme.of(context).primaryColor : Theme.of(context).disabledColor))
        ],
      ),
    );
  }
}
