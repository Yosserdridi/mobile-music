// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart' show Firebase;
import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile2025/Services/database_helper.dart';
import 'package:mobile2025/Services/theme_service.dart';
import 'package:mobile2025/bloc/authentication/authentication_bloc.dart';
import 'package:mobile2025/bloc/register/register_bloc.dart';
import 'package:mobile2025/screens/welcome/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
	await Firebase.initializeApp();
	await DatabaseHelper().database; // Initialise la base
	await initializeDateFormatting('fr_FR', null); // Pour "06 nov."
	runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RegisterBloc()),
        BlocProvider(create: (_) => AuthenticationBloc()),
      ],
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: ThemeService.I.mode,
        builder: (_, mode, __) {
          return MaterialApp(
            title: 'Mobile2025',
            debugShowCheckedModeBanner: false,
            themeMode: mode,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.deepPurple,
                brightness: Brightness.light,
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.deepPurple,
                brightness: Brightness.dark,
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF4A148C),
                foregroundColor: Colors.white,
              ),
            ),
            home: const WelcomeScreen(),
          );
        },
      ),
    );
  }
}
