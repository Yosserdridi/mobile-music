// lib/Services/theme_service.dart
import 'package:flutter/material.dart';

class ThemeService {
  ThemeService._();
  static final ThemeService I = ThemeService._();

  final ValueNotifier<ThemeMode> mode = ValueNotifier<ThemeMode>(ThemeMode.system);

  void set(ThemeMode m) => mode.value = m;

  void toggle() {
    final m = mode.value;
    mode.value = (m == ThemeMode.dark) ? ThemeMode.light : ThemeMode.dark;
  }
}

class ThemeToggleAction extends StatelessWidget {
  const ThemeToggleAction({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService.I.mode,
      builder: (_, mode, __) {
        final isDark = mode == ThemeMode.dark ||
            (mode == ThemeMode.system && MediaQuery.of(context).platformBrightness == Brightness.dark);
        return IconButton(
          tooltip: isDark ? 'Mode clair' : 'Mode sombre',
          icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          onPressed: ThemeService.I.toggle,
        );
      },
    );
  }
}

