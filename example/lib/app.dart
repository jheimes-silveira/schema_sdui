import 'package:flutter/material.dart' as fm show Theme;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trama_ui/trama_ui.dart';

import 'shell/showcase_shell.dart';
import 'state/locale_controller.dart';
import 'state/theme_controller.dart';
import 'theme/app_tokens.dart';
import 'theme/editorial_papel_theme.dart';

/// Widget raiz do aplicativo da vitrine SDUI.
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeControllerProvider);

    return MaterialApp(
      title: 'Schema SDUI Vitrine',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('pt', 'BR')],
      localizationsDelegates: [
        TrLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: EditorialPapelTheme.tinta,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: EditorialPapelTheme.tinta,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: themeMode,
      themeAnimationDuration: AppMotion.base,
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final trTheme = isDark
            ? EditorialPapelTheme.dark
            : EditorialPapelTheme.light;
        return fm.Theme(
          data: trTheme,
          child: MaterialUiCompatibilityBridge(child: child!),
        );
      },
      home: const ShowcaseShell(),
    );
  }
}
