import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:material_ui/material_ui.dart';

import 'services/api_user_repository.dart';
import 'services/user_repository.dart';
import 'views/search_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final clientId = dotenv.maybeGet('FT_CLIENT_ID') ?? '';
  final clientSecret = dotenv.maybeGet('FT_CLIENT_SECRET') ?? '';
  if (clientId.isEmpty || clientSecret.isEmpty) {
    throw StateError('FT_CLIENT_ID / FT_CLIENT_SECRET missing from .env');
  }

  runApp(
    MainApp(
      repository: ApiUserRepository(
        clientId: clientId,
        clientSecret: clientSecret,
      ),
    ),
  );
}

class MainApp extends StatelessWidget {
  final UserRepository repository;

  const MainApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF00BABC);

    return MaterialApp(
      title: 'Swifty Companion',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: seed)),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      home: SearchView(repository: repository),
    );
  }
}
