import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/app_provider.dart';
import '../models/user_data.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _searchTerm = '';
  bool _isEditMode = false;
  Set<String> _selectedIds = {};
  String? _editingId;
  String _tempText = '';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final notes = provider.notes;

    // Filter logic
    final filteredNotes = notes.where((n) {
      if (_searchTerm.isEmpty) return true;
      return n.text.toLowerCase().contains(_searchTerm.toLowerCase()) ||
          n.bookId.toLowerCase().contains(_searchTerm.toLowerCase());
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
                          gradient: const LinearGradient(
                            colors: [Color(0xFF10B981), Color(0xFF34D399)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF10B981).withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          LucideIcons.penTool,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notes',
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
                                : '${filteredNotes.length} notes',
                            style: TextStyle(
                              color: Theme.of(context).disabledColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (notes.isNotEmpty)
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _isEditMode = !_isEditMode;
                          _editingId =
                              null; // Exit edit mode if toggling list edit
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
                            : const Color(0xFF10B981),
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
                    hintText: 'Search notes...',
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
              child: filteredNotes.isEmpty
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
                            'No notes found',
                            style: TextStyle(
                              color: Theme.of(context).disabledColor,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: filteredNotes.length,
                      itemBuilder: (context, index) {
                        final note = filteredNotes[index];
                        final isSelected = _selectedIds.contains(note.id);
                        final isEditing = _editingId == note.id;

                        return GestureDetector(
                          onTap: () {
                            if (_isEditMode) {
                              setState(() {
                                if (isSelected)
                                  _selectedIds.remove(note.id);
                                else
                                  _selectedIds.add(note.id);
                              });
                            } else {
                              // Jump to location logic typically
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 24),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF10B981).withOpacity(0.05)
                                  : Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(32),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF10B981)
                                    : Theme.of(context).dividerColor,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_isEditMode)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      right: 16,
                                      top: 4,
                                    ),
                                    child: Icon(
                                      isSelected
                                          ? LucideIcons.checkSquare
                                          : LucideIcons.square,
                                      color: isSelected
                                          ? const Color(0xFF10B981)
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
                                              color: const Color(
                                                0xFF10B981,
                                              ).withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              '${note.bookId} ${note.chapter}:${note.startVerse}${note.endVerse > note.startVerse ? '-${note.endVerse}' : ''}',
                                              style: const TextStyle(
                                                color: Color(0xFF059669),
                                                fontWeight: FontWeight.w800,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                          if (!_isEditMode)
                                            Row(
                                              children: [
                                                GestureDetector(
                                                  onTap: () {
                                                    if (isEditing) {
                                                      // Save
                                                      provider.saveNote(
                                                        RangeNote(
                                                          id: note.id,
                                                          bookId: note.bookId,
                                                          chapter: note.chapter,
                                                          startVerse:
                                                              note.startVerse,
                                                          endVerse:
                                                              note.endVerse,
                                                          text: _tempText,
                                                        ),
                                                      );
                                                      setState(
                                                        () => _editingId = null,
                                                      );
                                                    } else {
                                                      // Edit
                                                      setState(() {
                                                        _editingId = note.id;
                                                        _tempText = note.text;
                                                      });
                                                    }
                                                  },
                                                  child: Container(
                                                    width: 36,
                                                    height: 36,
                                                    decoration: BoxDecoration(
                                                      color: isEditing
                                                          ? const Color(
                                                              0xFF10B981,
                                                            ).withOpacity(0.1)
                                                          : Theme.of(
                                                              context,
                                                            ).scaffoldBackgroundColor,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                      border: Border.all(
                                                        color: Theme.of(
                                                          context,
                                                        ).dividerColor,
                                                      ),
                                                    ),
                                                    child: Icon(
                                                      LucideIcons.edit2,
                                                      size: 18,
                                                      color: isEditing
                                                          ? const Color(
                                                              0xFF10B981,
                                                            )
                                                          : Theme.of(
                                                              context,
                                                            ).disabledColor,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                GestureDetector(
                                                  onTap: () {
                                                    // Pass empty text to delete
                                                    // provider.saveNote(note.copyWith(text: ''));
                                                    // Or better, explicit delete. saveNote with empty text does deletion per logic
                                                    provider.saveNote(
                                                      RangeNote(
                                                        id: note.id,
                                                        bookId: note.bookId,
                                                        chapter: note.chapter,
                                                        startVerse:
                                                            note.startVerse,
                                                        endVerse: note.endVerse,
                                                        text: "",
                                                      ),
                                                    );
                                                  },
                                                  child: Container(
                                                    width: 36,
                                                    height: 36,
                                                    decoration: BoxDecoration(
                                                      color: Colors.red
                                                          .withOpacity(0.1),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    child: const Icon(
                                                      LucideIcons.trash2,
                                                      size: 18,
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                      // Verse quote
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          border: const Border(
                                            left: BorderSide(
                                              color: Color(0xFF10B981),
                                              width: 4,
                                            ),
                                          ),
                                          color: Theme.of(
                                            context,
                                          ).scaffoldBackgroundColor,
                                          borderRadius: const BorderRadius.only(
                                            topRight: Radius.circular(16),
                                            bottomRight: Radius.circular(16),
                                          ),
                                        ),
                                        child: Text(
                                          "Verse content placeholder...",
                                          style: TextStyle(
                                            fontStyle: FontStyle.italic,
                                            color: Theme.of(
                                              context,
                                            ).disabledColor,
                                            fontFamily: 'Noto Serif SC',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 20),

                                      // Content
                                      if (isEditing)
                                        TextField(
                                          controller:
                                              TextEditingController(
                                                  text: _tempText,
                                                )
                                                ..selection =
                                                    TextSelection.fromPosition(
                                                      TextPosition(
                                                        offset:
                                                            _tempText.length,
                                                      ),
                                                    ),
                                          onChanged: (val) => _tempText = val,
                                          autofocus: true,
                                          maxLines: null,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium?.color,
                                          ),
                                          decoration: InputDecoration(
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              borderSide: const BorderSide(
                                                color: Color(0xFF10B981),
                                                width: 2,
                                              ),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              borderSide: const BorderSide(
                                                color: Color(0xFF10B981),
                                                width: 2,
                                              ),
                                            ),
                                            filled: true,
                                            fillColor: Theme.of(
                                              context,
                                            ).scaffoldBackgroundColor,
                                          ),
                                        )
                                      else
                                        Text(
                                          note.text,
                                          style: TextStyle(
                                            fontSize: 18,
                                            height: 1.7,
                                            fontWeight: FontWeight.w500,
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
                      final n = notes.firstWhere((x) => x.id == id);
                      // Delete
                      provider.saveNote(
                        RangeNote(
                          id: n.id,
                          bookId: n.bookId,
                          chapter: n.chapter,
                          startVerse: n.startVerse,
                          endVerse: n.endVerse,
                          text: "",
                        ),
                      );
                    }
                    setState(() {
                      _selectedIds.clear();
                      _isEditMode = false;
                    });
                  },
                  icon: const Icon(LucideIcons.trash2),
                  label: Text('Delete ${_selectedIds.length} notes'),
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
