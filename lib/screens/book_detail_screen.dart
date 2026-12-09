import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/reading_note.dart';
import '../services/library_storage_service.dart';
import '../widgets/rating_stars_widget.dart';
import 'book_form_screen.dart';

class BookDetailScreen extends StatefulWidget {
  final String bookId;
  final LibraryStorageService storageService;

  const BookDetailScreen({
    super.key,
    required this.bookId,
    required this.storageService,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final TextEditingController _pageController = TextEditingController();
  final TextEditingController _notePageController = TextEditingController();
  final TextEditingController _noteCommentController = TextEditingController();

  Book? _book;
  bool _isLoading = true;
  bool _hasChanges = false;
  bool _isUpdatingPage = false;
  bool _isAddingNote = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBook();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _notePageController.dispose();
    _noteCommentController.dispose();
    super.dispose();
  }

  Future<void> _loadBook() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final books = await widget.storageService.getBooks();
      Book? found;
      for (final item in books) {
        if (item.id == widget.bookId) {
          found = item;
          break;
        }
      }

      if (!mounted) return;
      if (found == null) {
        setState(() {
          _errorMessage = 'Livro não encontrado.';
          _isLoading = false;
        });
        return;
      }

      _pageController.text = found.currentPage.toString();
      _notePageController.text = found.currentPage.toString();

      setState(() {
        _book = found;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Erro ao carregar detalhes: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateProgress() async {
    final currentBook = _book;
    if (currentBook == null || _isUpdatingPage) return;

    final newPage = int.tryParse(_pageController.text.trim());
    if (newPage == null || newPage < 0 || newPage > currentBook.totalPages) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Informe uma página entre 0 e ${currentBook.totalPages}.',
          ),
        ),
      );
      return;
    }

    setState(() => _isUpdatingPage = true);

    String nextStatus = currentBook.status;
    if (newPage == currentBook.totalPages && currentBook.totalPages > 0) {
      nextStatus = 'Concluído';
    } else if (newPage > 0 && currentBook.status == 'Quero ler') {
      nextStatus = 'Lendo';
    }

    final updated = currentBook.copyWith(
      currentPage: newPage,
      status: nextStatus,
    );

    try {
      await widget.storageService.updateBook(updated);
      if (!mounted) return;
      _hasChanges = true;
      _notePageController.text = newPage.toString();
      setState(() {
        _book = updated;
        _isUpdatingPage = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progresso atualizado.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUpdatingPage = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao atualizar progresso: $e')),
      );
    }
  }

  Future<void> _addNote() async {
    final currentBook = _book;
    if (currentBook == null || _isAddingNote) return;

    final comment = _noteCommentController.text.trim();
    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escreva uma anotação antes de salvar.')),
      );
      return;
    }

    final parsedPage =
        int.tryParse(_notePageController.text.trim()) ?? currentBook.currentPage;
    final clampedPage = parsedPage.clamp(0, currentBook.totalPages);

    setState(() => _isAddingNote = true);

    final note = ReadingNote(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      bookId: currentBook.id,
      pageNumber: clampedPage,
      comment: comment,
      createdAt: DateTime.now(),
    );

    try {
      final updatedBook =
          await widget.storageService.addNoteToBook(currentBook.id, note);
      if (!mounted) return;
      _hasChanges = true;
      _noteCommentController.clear();
      setState(() {
        _book = updatedBook;
        _isAddingNote = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anotação salva.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isAddingNote = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar anotação: $e')),
      );
    }
  }

  Future<void> _editBook() async {
    final currentBook = _book;
    if (currentBook == null) return;

    final edited = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BookFormScreen(
          storageService: widget.storageService,
          initialBook: currentBook,
        ),
      ),
    );

    if (edited != true || !mounted) return;
    _hasChanges = true;
    await _loadBook();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Livro atualizado.')),
    );
  }

  Future<void> _confirmAndDelete() async {
    final currentBook = _book;
    if (currentBook == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir livro'),
        content: Text(
          'Deseja realmente remover "${currentBook.title}" do acervo?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await widget.storageService.deleteBook(currentBook.id);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao excluir livro: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = _book;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pop(context, _hasChanges);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detalhes do livro'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context, _hasChanges),
          ),
          actions: [
            if (book != null) ...[
              IconButton(
                tooltip: 'Editar livro',
                onPressed: _editBook,
                icon: const Icon(Icons.edit_rounded),
              ),
              IconButton(
                tooltip: 'Excluir livro',
                onPressed: _confirmAndDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ],
        ),
        body: _buildBody(book),
      ),
    );
  }

  Widget _buildBody(Book? book) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null || book == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_errorMessage ?? 'Livro indisponível.'),
        ),
      );
    }

    final percent = (book.progress * 100).round();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${book.author} • ${book.category}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(label: Text(book.status)),
                    RatingStarsWidget(rating: book.rating, size: 20),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Progresso: ${book.currentPage} de ${book.totalPages} páginas ($percent%)',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: book.progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Atualizar página atual',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _pageController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Página (0 a ${book.totalPages})',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _isUpdatingPage ? null : _updateProgress,
                      child: Text(_isUpdatingPage ? 'Salvando...' : 'Atualizar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Anotações de leitura (${book.notes.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 96,
                      child: TextField(
                        controller: _notePageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Pág.',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _noteCommentController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Nova nota ou trecho',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _isAddingNote ? null : _addNote,
                    icon: const Icon(Icons.note_add_rounded),
                    label: Text(_isAddingNote ? 'Salvando...' : 'Adicionar nota'),
                  ),
                ),
                const SizedBox(height: 12),
                if (book.notes.isEmpty)
                  const Text('Nenhuma anotação registrada neste livro.')
                else
                  ...book.notes.reversed.map(
                    (note) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        child: Text('p.${note.pageNumber}'),
                      ),
                      title: Text(note.comment),
                      subtitle: Text(
                        '${note.createdAt.day.toString().padLeft(2, '0')}/${note.createdAt.month.toString().padLeft(2, '0')}/${note.createdAt.year}',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}