import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/di.dart';
import '../features/studio/presentation/studio_cubit.dart';
import '../features/library/presentation/library_cubit.dart';

class QubrixApp extends StatelessWidget {
  const QubrixApp({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: getIt<StudioCubit>()),
      BlocProvider.value(value: getIt<LibraryCubit>()),
    ],
    child: MaterialApp.router(
      title: 'Qubrix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: getIt<GoRouter>(),
    ),
  );
}
