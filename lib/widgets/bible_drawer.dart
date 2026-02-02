import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'package:lucide_icons/lucide_icons.dart';

class BibleDrawer extends StatefulWidget {
  const BibleDrawer({super.key});

  @override
  State<BibleDrawer> createState() => _BibleDrawerState();
}

class _BibleDrawerState extends State<BibleDrawer> {
  late ScrollController _scrollController;
  final double _itemHeight =
      48.0; // Dense ListTile height for exact scroll calculation

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // Auto-scroll to selection after drawer opens
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final provider = Provider.of<AppProvider>(context, listen: false);
      if (_scrollController.hasClients) {
        // Calculate offset based on collapsed items above
        final double offset = provider.currentBookIndex * _itemHeight;
        _scrollController.animateTo(
          offset.clamp(0.0, _scrollController.position.maxScrollExtent),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Drawer(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(top: 50, left: 20, bottom: 20),
            width: double.infinity,
            color: Theme.of(context).cardColor,
            child: Row(
              children: [
                Icon(
                  LucideIcons.bookOpen,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 10),
                const Text(
                  "目录",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: ListView.builder(
                padding: EdgeInsets.zero,
                controller: _scrollController,
                itemCount: provider.bibleData.length,
                itemBuilder: (context, index) {
                  final book = provider.bibleData[index];
                  final isSelected = index == provider.currentBookIndex;

                  return Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent,
                      listTileTheme: ListTileThemeData(
                        dense: true,
                        minVerticalPadding: 0,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                      ),
                    ),
                    child: SizedBox(
                      height: isSelected ? null : _itemHeight,
                      child: Container(
                        constraints: BoxConstraints(minHeight: _itemHeight),
                        child: ExpansionTile(
                          key: PageStorageKey('${book.id}-$isSelected'),
                          initiallyExpanded: isSelected,
                          onExpansionChanged: (expanded) {
                            if (expanded) {
                              provider.navigateTo(index, 0);
                            }
                          },
                          textColor: Theme.of(context).primaryColor,
                          iconColor: Theme.of(context).primaryColor,
                          collapsedTextColor: isSelected
                              ? Theme.of(context).primaryColor
                              : null,
                          backgroundColor: isSelected
                              ? Theme.of(context).primaryColor.withOpacity(0.05)
                              : null,
                          collapsedBackgroundColor: isSelected
                              ? Theme.of(context).primaryColor.withOpacity(0.05)
                              : null,
                          trailing: isSelected
                              ? Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    shape: BoxShape.circle,
                                  ),
                                )
                              : const SizedBox.shrink(),
                          title: Text(
                            book.name,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                alignment: WrapAlignment.start,
                                children: List.generate(book.chapters.length, (
                                  chapterIndex,
                                ) {
                                  final isCurrentChapter =
                                      isSelected &&
                                      chapterIndex ==
                                          provider.currentChapterIndex;
                                  return GestureDetector(
                                    onTap: () {
                                      provider.navigateTo(index, chapterIndex);
                                      Navigator.pop(context);
                                    },
                                    child: Container(
                                      width: 44,
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isCurrentChapter
                                            ? Theme.of(context).primaryColor
                                            : Theme.of(context).cardColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isCurrentChapter
                                              ? Colors.transparent
                                              : Theme.of(context).dividerColor,
                                        ),
                                      ),
                                      child: Text(
                                        "${chapterIndex + 1}",
                                        style: TextStyle(
                                          color: isCurrentChapter
                                              ? Colors.white
                                              : null,
                                          fontWeight: isCurrentChapter
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
