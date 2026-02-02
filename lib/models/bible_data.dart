class BibleBook {
  final String id;
  final String name;
  final List<List<String>> chapters;

  BibleBook({required this.id, required this.name, required this.chapters});

  factory BibleBook.fromJson(Map<String, dynamic> json) {
    return BibleBook(
      id: json['id'] as String,
      name: json['name'] as String? ?? json['id'] as String,
      chapters: (json['chapters'] as List).map((chapter) {
        return (chapter as List).map((verse) => verse.toString()).toList();
      }).toList(),
    );
  }
}
