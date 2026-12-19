import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:antsf_flutter_corekit/antsf_flutter_corekit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Enable logging in debug mode
  if (kDebugMode) {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      debugPrint(details.toString());
    };
  }

  // Initialize theme and core services
  // await ThemeProvider.instance.loadThemeMode();
  await FlutterCorekit.initialize(
    baseUrl: 'https://jsonplaceholder.typicode.com',
    connectTimeout: 30000,
    receiveTimeout: 30000,
    enableLogging: true,
  );

  // Initialize the SecureStorage service before use
  final secureStorage = SecureStorage();
  await secureStorage.init();

  // Example of providing a custom dark theme
  final customDarkTheme = AppTheme.defaultDarkTheme.copyWith(
    colorScheme: ColorSchemes.greenScheme,
  );

  ThemeProvider.configure(
    lightTheme: null, // Use default light theme
    darkTheme: customDarkTheme, // Use custom dark theme
  );

  await ThemeProvider.instance.loadThemeMode();

  runApp(const ScreenUtilWrapper(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // FlutterCorekit.initializeUI();

    return ListenableBuilder(
      listenable: ThemeProvider.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'Flutter Core Demo',
          theme: ThemeProvider.instance.currentTheme,
          home: const HomePage(),
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String response = '';
  bool isLoading = false;

  final secureStorage = SecureStorage();

  Future<void> loadData() async {
    setState(() => isLoading = true);
    try {
      final result = await FlutterCorekit.dioClient.get('/posts/1');
      setState(() {
        response = result.data.toString();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        response = 'Error: $e';
        isLoading = false;
      });
    }
  }

  void localStorageVoid() async {
    await secureStorage.set<String>('prefs', 'token', 'abc123');
    final token = await secureStorage.get<String>('prefs', 'token');
    if (token.isNotNullOrEmpty) {
      await secureStorage.set('prefs', 'token', token!);
    }
    await secureStorage.delete('prefs', 'token');
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = ThemeProvider.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flexible Theme Demo'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'Current Theme:',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(
              themeProvider.isDarkMode ? 'Dark' : 'Light',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                themeProvider.toggleTheme();
              },
              child: Text(
                'Toggle Theme',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
