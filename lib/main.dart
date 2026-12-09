import 'package:flutter/material.dart';
import 'screens/library_home_screen.dart';
import 'services/library_storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PersonalLibraryApp());
}

class PersonalLibraryApp extends StatelessWidget {
  const PersonalLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storageService = LibraryStorageService();

    return MaterialApp(
      title: 'Biblioteca Pessoal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth <= 500) {
              return content;
            }
            return ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Material(
                    elevation: 6,
                    clipBehavior: Clip.antiAlias,
                    child: content,
                  ),
                ),
              ),
            );
          },
        );
      },
      home: LibraryHomeScreen(storageService: storageService),
    );
  }
}