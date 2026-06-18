import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/football/presentation/blocs/favorites/favorites_bloc.dart';
import 'features/football/presentation/blocs/favorites/favorites_event.dart';

import 'core/theme/app_theme.dart';
import 'features/football/presentation/pages/main_scaffold.dart';
import 'injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
  
  // Optionally initialize notifications here
  // await di.sl<NotificationService>().init();

  runApp(const PitchSenseApp());
}

class PitchSenseApp extends StatelessWidget {
  const PitchSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di.sl<FavoritesBloc>()..add(LoadFavorites()),
      child: MaterialApp(
        title: 'Pitch Sense',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark, // Enforcing dark mode based on design
        darkTheme: AppTheme.darkTheme,
        home: const MainScaffold(),
      ),
    );
  }
}
