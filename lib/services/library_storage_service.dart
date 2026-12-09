import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';
import '../models/reading_note.dart';

class LibraryStorageService {
  static const String _booksKey = 'personal_library_books_v1';

  Future<List<Book>> getBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_booksKey);
    if (rawJson == null || rawJson.trim().isEmpty) {
      return [];
    }

    final decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      throw const FormatException('Formato inválido para a lista de livros.');
    }

    return decoded
        .whereType<Map<String, dynamic>>().
        map(Book.fromMap)
        .toList();
  }

  Future<void> _saveBooks(List<Book> books) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(books.map((b) => b.toMap()).toList());
    final saved = await prefs.setString(_booksKey, encoded);
    if (!saved) {
      throw StateError('Não foi possível salvar os dados localmente.');
    }
  }

  Future<void> addBook(Book book) async {
    final books = await getBooks();
    books.add(book);
    await _saveBooks(books);
  }

  Future<void> updateBook(Book updatedBook) async {
    final books = await getBooks();
    final index = books.indexWhere((b) => b.id == updatedBook.id);
    if (index == -1) {
      throw StateError('Livro não encontrado para atualização.');
    }
    books[index] = updatedBook;
    await _saveBooks(books);
  }

  Future<void> deleteBook(String bookId) async {
    final books = await getBooks();
    final initialLength = books.length;
    books.removeWhere((b) => b.id == bookId);
    if (books.length == initialLength) {
      throw StateError('Livro não encontrado para exclusão.');
    }
    await _saveBooks(books);
  }

  Future<Book> addNoteToBook(String bookId, ReadingNote note) async {
    final books = await getBooks();
    final index = books.indexWhere((b) => b.id == bookId);
    if (index == -1) {
      throw StateError('Livro não encontrado para adicionar nota.');
    }
    final current = books[index];
    final updated = current.copyWith(notes: [...current.notes, note]);
    books[index] = updated;
    await _saveBooks(books);
    return updated;
  }
}