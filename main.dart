
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qr_sorter/pages/home_page.dart';
import 'package:qr_sorter/services/db_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final db = DBService();
  await db.init();

  debugPrint('Items box length (after init): ${db.count()}');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.grey,
      brightness: Brightness.light,
      primary: Colors.grey.shade800,
    );

    final Color buttonColor = Colors.grey.shade800;
    const Color onButtonColor = Colors.white;

    return MaterialApp(
      title: 'QR Inventár',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        primarySwatch: Colors.grey,
        scaffoldBackgroundColor: const Color(0xFFFBF6F9),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0.5,
          centerTitle: false,
        ),

        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: buttonColor,
          foregroundColor: onButtonColor,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: onButtonColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: buttonColor,
            side: BorderSide(color: Colors.grey.shade700),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: buttonColor,
          ),
        ),

        iconTheme: const IconThemeData(color: onButtonColor),
      ),
      home: const HomePage(),
    );
  }
}