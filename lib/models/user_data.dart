import 'package:flutter/material.dart';

class RangeBookmark {
  final String id;
  final String bookId;
  final int chapter;
  final int startVerse;
  final int endVerse;

  RangeBookmark({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.startVerse,
    required this.endVerse,
  });

  factory RangeBookmark.fromJson(Map<String, dynamic> json) {
    return RangeBookmark(
      id: json['id'],
      bookId: json['bookId'],
      chapter: json['chapter'],
      startVerse: json['startVerse'],
      endVerse: json['endVerse'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'chapter': chapter,
      'startVerse': startVerse,
      'endVerse': endVerse,
    };
  }
}

class RangeNote {
  final String id;
  final String bookId;
  final int chapter;
  final int startVerse;
  final int endVerse;
  final String text;

  RangeNote({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.startVerse,
    required this.endVerse,
    required this.text,
  });

  factory RangeNote.fromJson(Map<String, dynamic> json) {
    return RangeNote(
      id: json['id'],
      bookId: json['bookId'],
      chapter: json['chapter'],
      startVerse: json['startVerse'],
      endVerse: json['endVerse'],
      text: json['text'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'chapter': chapter,
      'startVerse': startVerse,
      'endVerse': endVerse,
      'text': text,
    };
  }
}

class RangeHighlight {
  final String id;
  final String bookId;
  final int chapter;
  final int startVerse;
  final int endVerse;
  final String color;

  RangeHighlight({
    required this.id,
    required this.bookId,
    required this.chapter,
    required this.startVerse,
    required this.endVerse,
    required this.color,
  });

  factory RangeHighlight.fromJson(Map<String, dynamic> json) {
    return RangeHighlight(
      id: json['id'],
      bookId: json['bookId'],
      chapter: json['chapter'],
      startVerse: json['startVerse'],
      endVerse: json['endVerse'],
      color: json['color'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'chapter': chapter,
      'startVerse': startVerse,
      'endVerse': endVerse,
      'color': color,
    };
  }
}
