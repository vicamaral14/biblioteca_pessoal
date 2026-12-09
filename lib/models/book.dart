import 'reading_note.dart';

class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final String status; // 'Quero ler', 'Lendo', 'Concluído'
  final int totalPages;
  final int currentPage;
  final double rating; // 0.0 a 5.0
  final bool favorite;
  final List<ReadingNote> notes;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.status,
    required this.totalPages,
    required this.currentPage,
    required this.rating,
    this.favorite = false,
    this.notes = const [],
  });

  double get progress {
    if (totalPages <= 0) return 0.0;
    final value = currentPage / totalPages;
    if (value < 0) return 0.0;
    if (value > 1) return 1.0;
    return value;
  }

  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? category,
    String? status,
    int? totalPages,
    int? currentPage,
    double? rating,
    bool? favorite,
    List<ReadingNote>? notes,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      category: category ?? this.category,
      status: status ?? this.status,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      rating: rating ?? this.rating,
      favorite: favorite ?? this.favorite,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category': category,
      'status': status,
      'totalPages': totalPages,
      'currentPage': currentPage,
      'rating': rating,
      'favorite': favorite,
      'notes': notes.map((n) => n.toMap()).toList(),
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    final rawNotes = map['notes'] as List<dynamic>? ?? const [];
    return Book(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      author: map['author'] as String? ?? '',
      category: map['category'] as String? ?? 'Geral',
      status: map['status'] as String? ?? 'Quero ler',
      totalPages: (map['totalPages'] as num?)?.toInt() ?? 1,
      currentPage: (map['currentPage'] as num?)?.toInt() ?? 0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      favorite: map['favorite'] as bool? ?? false,
      notes: rawNotes
          .whereType<Map<String, dynamic>>().
          map(ReadingNote.fromMap)
          .toList(),
    );
  }
}