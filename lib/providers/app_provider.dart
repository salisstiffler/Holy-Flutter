import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bible_data.dart';
import '../models/user_data.dart';
import '../theme.dart';

class AppProvider with ChangeNotifier {
  List<BibleBook> _bibleData = [];
  bool _isLoading = true;

  AppThemeMode _themeMode = AppThemeMode.light;
  int _currentBookIndex = 0;
  int _currentChapterIndex = 0;
  double _fontSize = 18.0;

  List<RangeBookmark> _bookmarks = [];
  List<RangeNote> _notes = [];
  List<RangeHighlight> _highlights = [];

  List<BibleBook> get bibleData => _bibleData;
  bool get isLoading => _isLoading;
  AppThemeMode get themeMode => _themeMode;
  int get currentBookIndex => _currentBookIndex;
  int get currentChapterIndex => _currentChapterIndex;
  double get fontSize => _fontSize;

  List<RangeBookmark> get bookmarks => _bookmarks;
  List<RangeNote> get notes => _notes;
  List<RangeHighlight> get highlights => _highlights;

  BibleBook get currentBook => _bibleData.isNotEmpty
      ? _bibleData[_currentBookIndex]
      : BibleBook(id: 'loading', name: 'Loading...', chapters: []);
  List<String> get currentChapter =>
      (currentBook.chapters.isNotEmpty &&
          _currentChapterIndex < currentBook.chapters.length)
      ? currentBook.chapters[_currentChapterIndex]
      : [];

  AppProvider() {
    _loadSettings();
    _loadBibleData();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt('themeMode') ?? 0;
    if (themeIndex >= 0 && themeIndex < AppThemeMode.values.length) {
      _themeMode = AppThemeMode.values[themeIndex];
    }
    _fontSize = prefs.getDouble('fontSize') ?? 18.0;
    _currentBookIndex = prefs.getInt('bookIndex') ?? 0;
    _currentChapterIndex = prefs.getInt('chapterIndex') ?? 0;

    final bookmarksJson = prefs.getString('bookmarks');
    if (bookmarksJson != null) {
      _bookmarks = (json.decode(bookmarksJson) as List)
          .map((e) => RangeBookmark.fromJson(e))
          .toList();
    }

    final notesJson = prefs.getString('notes');
    if (notesJson != null) {
      _notes = (json.decode(notesJson) as List)
          .map((e) => RangeNote.fromJson(e))
          .toList();
    }

    final highlightsJson = prefs.getString('highlights');
    if (highlightsJson != null) {
      _highlights = (json.decode(highlightsJson) as List)
          .map((e) => RangeHighlight.fromJson(e))
          .toList();
    }

    notifyListeners();
  }

  Map<String, dynamic> _dailyVerse = {};
  Map<String, dynamic> get dailyVerse => _dailyVerse;

  Future<void> _loadBibleData() async {
    try {
      // Assuming bible-zh.json is available in assets
      final String data = await rootBundle.loadString('assets/bible-zh.json');
      final List<dynamic> jsonResult = json.decode(data);
      _bibleData = jsonResult.map((e) => BibleBook.fromJson(e)).toList();

      if (_bibleData.isNotEmpty) {
        _pickDailyVerse();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading bible data: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  void _pickDailyVerse() {
    // Simple random picker
    // In real app, might want to be deterministic per day
    final book = _bibleData[DateTime.now().millisecond % _bibleData.length];
    final chapterIdx = DateTime.now().minute % book.chapters.length;
    final chapter = book.chapters[chapterIdx];
    final verseIdx = DateTime.now().second % chapter.length;
    final text = chapter[verseIdx];

    _dailyVerse = {
      'text': text,
      'book': book.name,
      'chapter': chapterIdx + 1,
      'verse': verseIdx + 1,
    };
  }

  void setThemeMode(AppThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) {
      prefs.setInt('themeMode', mode.index);
    });
  }

  void setFontSize(double size) {
    _fontSize = size;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) {
      prefs.setDouble('fontSize', size);
    });
  }

  void navigateTo(int bookIndex, int chapterIndex) {
    if (bookIndex < 0 || bookIndex >= _bibleData.length) return;
    if (chapterIndex < 0 ||
        chapterIndex >= _bibleData[bookIndex].chapters.length)
      return;

    _currentBookIndex = bookIndex;
    _currentChapterIndex = chapterIndex;
    notifyListeners();

    SharedPreferences.getInstance().then((prefs) {
      prefs.setInt('bookIndex', bookIndex);
      prefs.setInt('chapterIndex', chapterIndex);
    });
  }

  void nextChapter() {
    if (_currentChapterIndex < currentBook.chapters.length - 1) {
      navigateTo(_currentBookIndex, _currentChapterIndex + 1);
    } else if (_currentBookIndex < _bibleData.length - 1) {
      navigateTo(_currentBookIndex + 1, 0);
    }
  }

  void prevChapter() {
    if (_currentChapterIndex > 0) {
      navigateTo(_currentBookIndex, _currentChapterIndex - 1);
    } else if (_currentBookIndex > 0) {
      final prevBook = _bibleData[_currentBookIndex - 1];
      navigateTo(_currentBookIndex - 1, prevBook.chapters.length - 1);
    }
  }

  // --- CRUD Operations ---

  void toggleBookmark(RangeBookmark bookmark) {
    if (_isBookmarked(bookmark.id)) {
      _bookmarks.removeWhere((b) => b.id == bookmark.id);
    } else {
      _bookmarks.add(bookmark);
    }
    notifyListeners();
    _saveUserData();
  }

  bool _isBookmarked(String id) {
    return _bookmarks.any((b) => b.id == id);
  }

  bool isVerseBookmarked(String bookId, int chapter, int verse) {
    final id =
        "$bookId $chapter:$verse"; // simplified ID check for single verse bookmarks
    return _isBookmarked(id) ||
        _bookmarks.any(
          (b) =>
              b.bookId == bookId &&
              b.chapter == chapter &&
              verse >= b.startVerse &&
              verse <= b.endVerse,
        );
  }

  void saveNote(RangeNote note) {
    // If text is empty, delete note
    if (note.text.isEmpty) {
      _notes.removeWhere((n) => n.id == note.id);
    } else {
      final idx = _notes.indexWhere((n) => n.id == note.id);
      if (idx >= 0) {
        _notes[idx] = note;
      } else {
        _notes.add(note);
      }
    }
    notifyListeners();
    _saveUserData();
  }

  RangeNote? getNote(String bookId, int chapter, int verse) {
    // Logic to find if a verse has a note (range overlap)
    try {
      return _notes.firstWhere(
        (n) =>
            n.bookId == bookId &&
            n.chapter == chapter &&
            verse >= n.startVerse &&
            verse <= n.endVerse,
      );
    } catch (e) {
      return null;
    }
  }

  void _saveUserData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
      'bookmarks',
      json.encode(_bookmarks.map((e) => e.toJson()).toList()),
    );
    prefs.setString(
      'notes',
      json.encode(_notes.map((e) => e.toJson()).toList()),
    );
    prefs.setString(
      'highlights',
      json.encode(_highlights.map((e) => e.toJson()).toList()),
    );
  }
}
