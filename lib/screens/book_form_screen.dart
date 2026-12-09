import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/library_storage_service.dart';
import '../widgets/rating_stars_widget.dart';

class BookFormScreen extends StatefulWidget {
  final LibraryStorageService storageService;
  final Book? initialBook; // Se não for nulo, entra em modo de edição

  const BookFormScreen({
    super.key,
    required this.storageService,
    this.initialBook,
  });

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _categoryController;
  late final TextEditingController _totalPagesController;
  late final TextEditingController _currentPageController;

  late String _status;
  late double _rating;
  late bool _favorite;
  bool _isSaving = false;

  static const List<String> _statuses = [
    'Quero ler',
    'Lendo',
    'Concluído',
  ];

  bool get _isEditing => widget.initialBook != null;

  @override
  void initState() {
    super.initState();
    final book = widget.initialBook;
    _titleController = TextEditingController(text: book?.title ?? '');
    _authorController = TextEditingController(text: book?.author ?? '');
    _categoryController = TextEditingController(text: book?.category ?? 'Geral');
    _totalPagesController = TextEditingController(
      text: book != null ? book.totalPages.toString() : '',
    );
    _currentPageController = TextEditingController(
      text: book != null ? book.currentPage.toString() : '0',
    );

    _status = book?.status ?? 'Quero ler';
    _rating = book?.rating ?? 0.0;
    _favorite = book?.favorite ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _categoryController.dispose();
    _totalPagesController.dispose();
    _currentPageController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_isSaving) return;
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    setState(() => _isSaving = true);

    final title = _titleController.text.trim();
    final author = _authorController.text.trim();
    final category = _categoryController.text.trim().isEmpty
        ? 'Geral'
        : _categoryController.text.trim();
    final totalPages = int.parse(_totalPagesController.text.trim());
    final currentPage = int.parse(_currentPageController.text.trim());

    // Mantém coerência entre status "Concluído" e páginas lidas
    final normalizedCurrentPage =
        _status == 'Concluído' ? totalPages : currentPage;

    final bookData = Book(
      id: widget.initialBook?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      author: author,
      category: category,
      status: _status,
      totalPages: totalPages,
      currentPage: normalizedCurrentPage,
      rating: _rating,
      favorite: _favorite,
      notes: widget.initialBook?.notes ?? const [],
    );

    try {
      if (_isEditing) {
        await widget.storageService.updateBook(bookData);
      } else {
        await widget.storageService.addBook(bookData);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar livro: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar livro' : 'Novo livro'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              enabled: !_isSaving,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Título *',
                hintText: 'Ex.: Clean Code',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Informe o título do livro.';
                }
                if (value.trim().length < 2) {
                  return 'O título deve ter pelo menos 2 caracteres.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _authorController,
              enabled: !_isSaving,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Autor(a) *',
                hintText: 'Ex.: Robert C. Martin',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Informe o nome do autor ou da autora.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _categoryController,
              enabled: !_isSaving,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Categoria / Gênero',
                hintText: 'Ex.: Computação, Ficção, Fantasia',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Status de leitura',
                border: OutlineInputBorder(),
              ),
              items: _statuses
                  .map(
                    (status) => DropdownMenuItem<String>(
                      value: status,
                      child: Text(status),
                    ),
                  )
                  .toList(),
              onChanged: _isSaving
                  ? null
                  : (value) {
                      if (value == null) return;
                      setState(() {
                        _status = value;
                        if (_status == 'Concluído' &&
                            int.tryParse(_totalPagesController.text.trim()) !=
                                null) {
                          _currentPageController.text =
                              _totalPagesController.text.trim();
                        }
                      });
                    },
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _totalPagesController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Total de páginas *',
                      hintText: 'Ex.: 320',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final total = int.tryParse((value ?? '').trim());
                      if (total == null || total <= 0) {
                        return 'Digite um número maior que 0.';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _currentPageController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Página atual *',
                      hintText: 'Ex.: 45',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final current = int.tryParse((value ?? '').trim());
                      if (current == null || current < 0) {
                        return 'Digite 0 ou mais.';
                      }
                      final total = int.tryParse(_totalPagesController.text.trim());
                      if (total != null && total > 0 && current > total) {
                        return 'Não pode passar de $total.';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Avaliação',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            RatingStarsWidget(
              rating: _rating,
              size: 28,
              onRatingChanged: _isSaving
                  ? null
                  : (newRating) => setState(() => _rating = newRating),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Marcar como favorito'),
              value: _favorite,
              onChanged: _isSaving
                  ? null
                  : (value) => setState(() => _favorite = value),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isSaving ? null : _submitForm,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(
                _isSaving
                    ? 'Salvando...'
                    : (_isEditing ? 'Salvar alterações' : 'Cadastrar livro'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}