# Biblioteca Pessoal

## 1. Nome do projeto
**Biblioteca Pessoal** — Aplicativo mobile/web em Flutter e Dart para gerenciar um acervo pessoal de leitura, acompanhar o progresso por páginas, registrar anotações, visualizar estatísticas com gráfico interativo e exportar/importar dados em JSON.

## 2. Problema, público-alvo e objetivo
* **Problema:** Leitores costumam perder o controle de quais livros estão lendo, em qual página pararam, quais anotações fizeram durante a leitura ou quais títulos pretendem ler em seguida quando as informações ficam espalhadas ou difíceis de consultar.
* **Público-alvo:** Estudantes, leitores frequentes e pessoas que desejam organizar seu catálogo pessoal de leitura de forma simples, rápida e offline.
* **Objetivo:** Disponibilizar uma aplicação multiplataforma desenvolvida em Flutter com CRUD completo de livros, anotações vinculadas a páginas, busca, filtros e ordenação, estatísticas com gráfico interativo e persistência local confiável.

## 3. Nomes dos integrantes
* Victória Battu do Amaral *(adicione o nome do segundo integrante caso o trabalho seja em dupla, ou deixe apenas este nome se for individual)*

## 4. Funcionalidades implementadas
* **Cadastro, edição e exclusão de livros (CRUD):** Formulário com validação de campos obrigatórios e numéricos, edição de livros existentes e exclusão com caixa de diálogo de confirmação.
* **Listagem, busca, filtros e ordenação:** Busca por título, autor ou categoria; filtros por status (*Todos*, *Lendo*, *Quero ler*, *Concluído*) ou *Favoritos*; ordenação por título (A-Z), maior avaliação ou maior progresso.
* **Progresso de leitura e anotações:** Atualização da página atual (com ajuste automático de status quando aplicável) e adição de anotações associadas ao número da página e à data.
* **Estatísticas e backup JSON:** Resumo de quantidade de livros, distribuição por status, páginas lidas, anotações e média de avaliação, além de copiar (exportar) e importar/restaurar o acervo em formato JSON.
* **Recurso adicional:** Gráfico de pizza interativo (`PieChart`) na tela de estatísticas com destaque ao tocar ou passar o cursor sobre as fatias para exibir a quantidade de livros por status.
* **Feedback visual:** Indicadores de carregamento, prevenção de envios duplicados em operações assíncronas, mensagens de sucesso/erro via `SnackBar` e tratamento de estados vazios.

## 5. Tecnologias e pacotes utilizados
* **Framework e linguagem:** Flutter e Dart (com null safety).
* **Persistência local:** `shared_preferences` com serialização e desserialização JSON (`toMap` / `fromMap`).
* **Recurso adicional:** `fl_chart` para gráfico interativo de distribuição por status.
* **Ferramentas de apoio e testes:** `flutter_test`, `flutter analyze` e Git/GitHub.

## 6. Estrutura do projeto

```text
biblioteca_pessoal/
├── docs/
│   ├── fluxo-telas.png
│   └── imagens/
│       ├── tela-inicial.png
│       ├── formulario.png
│       ├── detalhes.png
│       └── estatisticas-grafico.png
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── book.dart
│   │   └── reading_note.dart
│   ├── services/
│   │   └── library_storage_service.dart
│   ├── screens/
│   │   ├── library_home_screen.dart
│   │   ├── book_form_screen.dart
│   │   ├── book_detail_screen.dart
│   │   └── library_stats_screen.dart
│   └── widgets/
│       ├── book_card_widget.dart
│       └── rating_stars_widget.dart
├── test/
│   └── widget_test.dart
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## 7. Versão do Flutter, plataforma e instruções de execução
* **Versão do Flutter:** Flutter `3.50.1` (Dart com null safety).
* **Plataformas:** **Flutter Web (Google Chrome)** — incluindo largura responsiva semelhante à de um celular — e **Android**.

### Como obter, instalar dependências e executar

```bash
git clone [https://github.com/vicamaral14/biblioteca_pessoal.git](https://github.com/vicamaral14/biblioteca_pessoal.git)
cd biblioteca_pessoal
flutter pub get
flutter analyze
flutter run -d chrome
```

Para executar em um dispositivo Android conectado via USB com a **Depuração USB** ativada:

```bash
flutter devices
flutter run
```

## 8. Alternativa de acesso a dados escolhida
* **Alternativa A — Persistência local**, com CRUD completo de livros e registro de anotações salvos localmente e recuperados após recarregar a página ou reiniciar o aplicativo.

## 9. Informações sobre a persistência ou API utilizada
* A aplicação não utiliza API REST externa; todo o armazenamento ocorre localmente no dispositivo ou navegador.
* A classe `LibraryStorageService` (`lib/services/library_storage_service.dart`) lê e grava os livros serializados em JSON por meio do pacote `shared_preferences` (chave `personal_library_books_v1`).
* Os modelos `Book` (`lib/models/book.dart`) e `ReadingNote` (`lib/models/reading_note.dart`) convertem os dados com `toMap()` e `fromMap()` mantendo null safety e filtragem segura de elementos.

## 10. Credenciais de demonstração
Não se aplica. O aplicativo não exige login, conta ou credenciais externas.

## 11. Prints das principais telas

* **Tela inicial (listagem, busca e filtros):**

  [<img width="615" height="927" alt="tela inicial" src="https://github.com/user-attachments/assets/83845240-5be7-4229-9a69-db5f9e25e1d5" />](https://drive.google.com/file/d/1FBsjyMpYb2EdGuXpA-VGfqklPugGohi7/view?usp=sharing))

* **Formulário de cadastro/edição:**

([<img width="587" height="792" alt="cadastrar novo livro" src="https://github.com/user-attachments/assets/4e44a290-8c15-408f-b1b2-25e172bbdac4" />)](https://drive.google.com/file/d/1-qQq4FSpny53MWhVgSUa3qxWKpZrmgDF/view?usp=sharing)

* **Detalhes do livro, progresso e anotações:**

([<img width="662" height="831" alt="editar livro" src="https://github.com/user-attachments/assets/8df97cbe-7754-400f-9e10-1e3526900748" />](https://drive.google.com/file/d/1p06NycTYy1LqFKl75LSrzj_djO-4tLtw/view?usp=sharing)
)

* **Estatísticas, gráfico interativo e backup JSON:**

([<img width="681" height="887" alt="grafico dos livros" src="https://github.com/user-attachments/assets/da39d4b5-c931-4f68-93af-a82e55e0eb12" />](https://drive.google.com/file/d/1BjWIvs3FZXbGsvM8fI16tvbP9IEodUeJ/view?usp=sharing))

## 12. Diagrama de fluxo de telas

## Diagrama do sistema

[Visualizar diagrama da Biblioteca Pessoal](https://drive.google.com/file/d/1KQmfVWA2f_TaddtH9UcjfBmgidECKh0E/view?usp=sharing)

Caminhos de navegação principais:
* `LibraryHomeScreen` -> `BookFormScreen` (cadastro de novo livro).
* `LibraryHomeScreen` -> `BookDetailScreen` (detalhes, atualização de página, anotações, edição via `BookFormScreen` e exclusão).
* `LibraryHomeScreen` -> `LibraryStatsScreen` (resumo, gráfico interativo `PieChart` e exportar/importar JSON).

## 13. Recurso adicional: finalidade, funcionamento e referências utilizadas
* **Finalidade:** Permitir visualizar de forma rápida e interativa a proporção de livros nos status *Lendo*, *Concluído* e *Quero ler* na tela de estatísticas.
* **Funcionamento:** Na tela `LibraryStatsScreen`, o widget `PieChart` do pacote `fl_chart` monta as fatias com base na quantidade de livros de cada status. A configuração `PieTouchData` detecta toque ou passagem do mouse sobre as fatias, atualiza `_touchedIndex`, destaca a fatia ativa aumentando seu raio e exibe o resumo correspondente.
* **Referências utilizadas:**
  * Pacote `fl_chart` no pub.dev: https://pub.dev/packages/fl_chart
  * Documentação oficial do Flutter: https://docs.flutter.dev/

## 14. Limitações conhecidas
* Os dados ficam salvos localmente no navegador ou dispositivo; limpar os dados do navegador/app ou mudar de aparelho exige usar a exportação e importação em JSON para transferir o acervo.
* A importação de JSON na tela de estatísticas substitui a lista atual pelos livros válidos contidos no JSON importado.
* Não há sincronização automática em nuvem nem suporte multiusuário.

## 15. Link do vídeo
* **Vídeo de demonstração (YouTube — Não listado, até 5 minutos):** `[COLOQUE_AQUI_O_LINK_DO_YOUTUBE_NAO_LISTADO]`
