class ReadingNote {
  final String id;
  final String bookId;
  final int pageNumber;
  final String comment;
  final DateTime createdAt;

  ReadingNote({
    required this.id,
    required this.bookId,
    required this.pageNumber,
    required this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookId': bookId,
      'pageNumber': pageNumber,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReadingNote.fromMap(Map<String, dynamic> map) {
    return ReadingNote(
      id: map['id'] as String,
      bookId: map['bookId'] as String,
      pageNumber: (map['pageNumber'] as num?)?.toInt() ?? 0,
      comment: map['comment'] as String? ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}