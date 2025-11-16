import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/launch_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Allow screenshots and normal system UI
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const WomensComplaintApp());
}

class WomensComplaintApp extends StatelessWidget {
  const WomensComplaintApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Women\'s Complaint Registration',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.pink,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
        cardTheme: const CardTheme(
          elevation: 2,
          margin: EdgeInsets.symmetric(vertical: 8),
        ),
        dividerTheme: const DividerThemeData(
          space: 32,
          thickness: 1,
        ),
      ),
      builder: (context, child) {
        return child!;
      },
      initialRoute: '/',
      routes: {
        '/': (context) => const LaunchScreen(),
      },
    );
  }
}
