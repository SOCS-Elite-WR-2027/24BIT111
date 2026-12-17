import 'package:flutter/material.dart';
import 'screens/home_shell.dart';
import 'state/workiva_store.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final store = WorkivaStore();
  store.init();
  runApp(WorkivaApp(store: store));
}

class WorkivaApp extends StatelessWidget {
  const WorkivaApp({super.key, this.store});

  final WorkivaStore? store;

  @override
  Widget build(BuildContext context) {
    final activeStore = store ?? WorkivaStore();

    return ListenableBuilder(
      listenable: activeStore,
      builder: (context, _) {
        return MaterialApp(
          title: 'Workiva',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: activeStore.themeMode,
          home: HomeShell(store: activeStore),
        );
      },
    );
  }
}
