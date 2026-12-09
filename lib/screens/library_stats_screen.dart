import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/book.dart';
import '../services/library_storage_service.dart';

class LibraryStatsScreen extends StatefulWidget {
  final LibraryStorageService storageService;
  final List<Book> books;

  const LibraryStatsScreen({
    super.key,
    required this.storageService,
    required this.books,
  });

  @override
  State<LibraryStatsScreen> createState() => _LibraryStatsScreenState();
}

class _LibraryStatsScreenState extends State<LibraryStatsScreen> {
  final TextEditingController _jsonController = TextEditingController();
  late List<Book> _currentBooks;
  bool _isImporting = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _currentBooks = List<Book>.from(widget.books);
    _refreshJsonPreview();
  }

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  void _refreshJsonPreview() {
    final encoded = const JsonEncoder.withIndent('  ').convert(
      _currentBooks.map((b) => b.toMap()).toList(),
    );
    _jsonController.text = encoded;
  }

  Future<void> _copyJsonToClipboard() async {
    await Clipboard.setData(ClipboardData(text: _jsonController.text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('JSON do acervo copiado para a área de transferência.')),
    );
  }

  Future<void> _importJsonFromField() async {
    if (_isImporting) return;
    setState(() => _isImporting = true);

    try {
      final decoded = jsonDecode(_jsonController.text.trim());
      if (decoded is! List) {
        throw const FormatException('O JSON deve conter uma lista ([]) de livros.');
      }

      final importedBooks = decoded
          .whereType<Map<String, dynamic>>().
          map(Book.fromMap)
          .toList();

      if (importedBooks.isEmpty && decoded.isNotEmpty) {
        throw const FormatException('Nenhum livro válido encontrado no JSON.');
      }

      for (final existing in List<Book>.from(_currentBooks)) {
        await widget.storageService.deleteBook(existing.id);
      }
      for (final book in importedBooks) {
        await widget.storageService.addBook(book);
      }

      if (!mounted) return;
      setState(() {
        _currentBooks = importedBooks;
        _isImporting = false;
        _hasChanges = true;
      });
      _refreshJsonPreview();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${importedBooks.length} livro(s) importado(s) com sucesso.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isImporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Falha ao importar JSON: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalBooks = _currentBooks.length;
    final readingCount =
        _currentBooks.where((b) => b.status == 'Lendo').length;
    final finishedCount =
        _currentBooks.where((b) => b.status == 'Concluído').length;
    final toReadCount =
        _currentBooks.where((b) => b.status == 'Quero ler').length;
    final totalPagesRead =
        _currentBooks.fold<int>(0, (sum, b) => sum + b.currentPage);
    final totalNotes =
        _currentBooks.fold<int>(0, (sum, b) => sum + b.notes.length);

    final ratedBooks = _currentBooks.where((b) => b.rating > 0).toList();
    final averageRating = ratedBooks.isEmpty
        ? 0.0
        : ratedBooks.fold<double>(0.0, (sum, b) => sum + b.rating) /
            ratedBooks.length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pop(context, _hasChanges);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Estatísticas e Backup JSON'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.pop(context, _hasChanges),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Resumo da leitura',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text('Total de livros: $totalBooks'),
                    Text(
                      'Status: $readingCount lendo • $finishedCount concluídos • $toReadCount na fila',
                    ),
                    Text('Páginas lidas no total: $totalPagesRead'),
                    Text('Anotações registradas: $totalNotes'),
                    Text(
                      'Média de avaliação (avaliados): ${averageRating.toStringAsFixed(1)} / 5.0',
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
                      'Exportar / Importar acervo (JSON)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Copie o JSON para fazer backup ou cole um JSON válido para restaurar.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _jsonController,
                      maxLines: 8,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Conteúdo JSON',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _copyJsonToClipboard,
                          icon: const Icon(Icons.copy_rounded),
                          label: const Text('Copiar JSON'),
                        ),
                        FilledButton.icon(
                          onPressed: _isImporting ? null : _importJsonFromField,
                          icon: const Icon(Icons.upload_rounded),
                          label: Text(
                            _isImporting ? 'Importando...' : 'Importar JSON',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}