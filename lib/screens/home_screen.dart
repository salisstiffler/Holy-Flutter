import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'reader_screen.dart';
import 'settings_screen.dart';
import 'bookmarks_screen.dart';
import 'notes_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ReaderScreen(),
    const BookmarksScreen(),
    const NotesScreen(),
    const SearchScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // SafeArea handled by screens mostly, but Reader needs it
      body: SafeArea(
        child: IndexedStack(index: _currentIndex, children: _screens),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Theme.of(
            context,
          ).scaffoldBackgroundColor, // Ensure matches theme
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.bookOpen),
              label: '阅读',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.bookmark),
              label: '书签',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.pencil),
              label: '笔记',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.search),
              label: '搜索',
            ),
            BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: '我的'),
          ],
        ),
      ),
    );
  }
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  const PlaceholderScreen({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).disabledColor),
            const SizedBox(height: 16),
            Text(
              '$title Coming Soon',
              style: TextStyle(
                color: Theme.of(context).disabledColor,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
