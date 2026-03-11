import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'router.dart';
import '../shared/theme/app_theme.dart';
import 'service_locator.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/accounts/presentation/cubit/dashboard_cubit.dart';

class AppWidget extends StatelessWidget {
  const AppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: sl<AuthCubit>()),
        BlocProvider<DashboardCubit>(create: (_) => sl<DashboardCubit>()..load()),
      ],
      child: MaterialApp.router(
        title: 'Banking App',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: createRouter(),
      ),
    );
  }
}
