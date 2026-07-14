import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'services/storage_service.dart';
import 'screens/main_shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  runApp(ChargeKavachApp(storage: storage));
}

class ChargeKavachApp extends StatelessWidget {
  final StorageService storage;
  const ChargeKavachApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(storage),
      child: Consumer<AppState>(
        builder: (context, app, _) {
          final colors = AppColors.of(app.settings.theme);
          return MaterialApp(
            title: 'Charge Kavach',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(colors),
            home: const MainShell(),
          );
        },
      ),
    );
  }
}
