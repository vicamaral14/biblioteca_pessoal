import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/library_storage_service.dart';
import '../widgets/book_card_widget.dart';
import 'book_detail_screen.dart';
import 'book_form_screen.dart';
import 'library_stats_screen.dart';

enum BookSortOption {
  titleAsc('Título (A-Z)'),
  ratingDesc('Maior avaliação'),
  progressDesc('Maior progresso');

  final String label;
  const BookSortOption(this.label);
}

class LibraryHomeScreen extends StatefulWidget {
  final LibraryStorageService storageService;

  const LibraryHomeScreen({
    super.key,
    required this.storageService,
  });

  @override
  State<LibraryHomeScreen> createState() => _LibraryHomeScreenState();
}

class _LibraryHomeScreenState extends State<LibraryHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Book> _books = [];
  bool _isLoading = true;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedStatus = 'Todos';
  BookSortOption _sortOption = BookSortOption.titleAsc;

  static const List<String> _statusFilters = [
    'Todos',
    'Lendo',
    'Quero ler',
    'Concluído',
    'Favoritos',
  ];

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBooks() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final loaded = await widget.storageService.getBooks();
      if (!mounted) return;
      setState(() {
        _books = loaded;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Não foi possível carregar os livros: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite(Book book) async {
    final updated = book.copyWith(favorite: !book.favorite);
    try {
      await widget.storageService.updateBook(updated);
      await _loadBooks();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao atualizar favorito: $e')),
      );
    }
  }

  Future<void> _openCreateForm() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BookFormScreen(storageService: widget.storageService),
      ),
    );
    if (created != true || !mounted) return;
    await _loadBooks();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Livro cadastrado com sucesso.')),
    );
  }

  Future<void> _openDetails(Book book) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailScreen(
          bookId: book.id,
          storageService: widget.storageService,
        ),
      ),
    );
    if (changed == true && mounted) {
      await _loadBooks();
    }
  }

  Future<void> _openStats() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => LibraryStatsScreen(
          storageService: widget.storageService,
          books: _books,
        ),
      ),
    );
    if (changed == true && mounted) {
      await _loadBooks();
    }
  }

  List<Book> _filteredAndSortedBooks() {
    final query = _searchQuery.trim().toLowerCase();

    final filtered = _books.where((book) {
      final matchesQuery = query.isEmpty ||
          book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.category.toLowerCase().contains(query);

      final matchesStatus = switch (_selectedStatus) {
        'Todos' => true,
        'Favoritos' => book.favorite,
        _ => book.status == _selectedStatus,
      };

      return matchesQuery && matchesStatus;
    }).toList();

    filtered.sort((a, b) {
      switch (_sortOption) {
        case BookSortOption.ratingDesc:
          return b.rating.compareTo(a.rating);
        case BookSortOption.progressDesc:
          return b.progress.compareTo(a.progress);
        case BookSortOption.titleAsc:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
    });

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final visibleBooks = _filteredAndSortedBooks();
    final totalPagesRead = _books.fold<int>(
      0,
      (sum, book) => sum + book.currentPage,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Biblioteca Pessoal'),
        actions: [
          IconButton(
            tooltip: 'Estatísticas e backup JSON',
            onPressed: _openStats,
            icon: const Icon(Icons.bar_chart_rounded),
          ),
          PopupMenuButton<BookSortOption>(
            tooltip: 'Ordenar livros',
            initialValue: _sortOption,
            onSelected: (option) {
              setState(() => _sortOption = option);
            },
            itemBuilder: (context) => BookSortOption.values
                .map(
                  (option) => PopupMenuItem<BookSortOption>(
                    value: option,
                    child: Text(option.label),
                  ),
                )
                .toList(),
            icon: const Icon(Icons.sort_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Novo livro'),
      ),
      body: _buildBody(visibleBooks, totalPagesRead),
    );
  }

  Widget _buildBody(List<Book> visibleBooks, int totalPagesRead) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Carregando acervo...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 44),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadBooks,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBooks,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          Text(
            '${_books.length} livro(s) no acervo • $totalPagesRead pág. lidas',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Buscar por título, autor ou categoria...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar busca',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      icon: const Icon(Icons.clear_rounded),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _statusFilters.map((status) {
                final selected = _selectedStatus == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(status),
                    selected: selected,
                    onSelected: (_) {
                      setState(() => _selectedStatus = status);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          if (visibleBooks.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.surfaceContainerLow,
              ),
              child: Column(
                children: [
                  const Icon(Icons.menu_book_outlined, size: 42),
                  const SizedBox(height: 10),
                  Text(
                    _books.isEmpty
                        ? 'Nenhum livro cadastrado ainda.'
                        : 'Nenhum livro corresponde ao filtro ou busca.',
                    textAlign: TextAlign.center,
                  ),
                  if (_books.isEmpty) ...[
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _openCreateForm,
                      child: const Text('Cadastrar primeiro livro'),
                    ),
                  ],
                ],
              ),
            )
          else
            ...visibleBooks.map(
              (book) => BookCardWidget(
                book: book,
                onTap: () => _openDetails(book),
                onToggleFavorite: () => _toggleFavorite(book),
              ),
            ),
        ],
      ),
    );
  }
}