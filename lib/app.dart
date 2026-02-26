import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'presentation/blocs/quiz/quiz_bloc.dart';
import 'presentation/blocs/user/user_bloc.dart';
import 'presentation/blocs/user/user_event.dart';

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<UserBloc>(
          create: (_) => getIt<UserBloc>()..add(LoadUser()),
        ),
        BlocProvider<QuizBloc>(create: (_) => getIt<QuizBloc>()),
      ],
      child: MaterialApp.router(
        title: 'Quiz Learning App',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
