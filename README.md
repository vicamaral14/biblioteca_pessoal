# Biblioteca Pessoal (Flutter)

Aplicativo mobile multiplataforma (Android e Flutter Web) desenvolvido em Flutter e Dart para gerenciamento de acervo pessoal de leitura, controle de progresso por páginas, avaliações, anotações e backup em JSON.

## Objetivo

Permitir que o usuário organize seus livros pessoais de forma prática, acompanhando o status de leitura (*Quero ler*, *Lendo*, *Concluído*), registrando trechos ou anotações vinculadas a páginas específicas e mantendo todos os dados persistidos localmente no dispositivo.

## Arquitetura do Projeto

```text
lib/
├── main.dart                         # Ponto de entrada, tema Material 3 e container responsivo mobile
├── models/
│   ├── book.dart                     # Modelo Book com null safety e serialização toMap/fromMap
│   └── reading_note.dart             # Modelo ReadingNote para anotações por página
├── services/
│   └── library_storage_service.dart  # Persistência local via shared_preferences (CRUD + JSON)
├── screens/
│   ├── library_home_screen.dart      # Listagem, busca, filtros por status/favoritos e ordenação
│   ├── book_form_screen.dart         # Cadastro e edição de livros com validação de formulário
│   ├── book_detail_screen.dart       # Detalhes, atualização de progresso, notas e exclusão
│   └── library_stats_screen.dart     # Recurso adicional: estatísticas e exportação/importação JSON
└── widgets/
    ├── book_card_widget.dart         # Card reutilizável com barra de progresso e favorito
    └── rating_stars_widget.dart      # Componente interativo e de exibição de avaliação (0 a 5)
