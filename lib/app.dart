import 'package:flutter/material.dart';
import 'package:walleto/ui/screens/splash_screen.dart';
import 'package:walleto/theme/app_theme.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:walleto/providers/auth_bloc.dart';
// import 'package:walleto/providers/expense_provider.dart';
// import 'package:walleto/ui/screens/add_expense_screen.dart';
// import 'package:walleto/ui/screens/home_screen.dart';
// import 'package:walleto/ui/screens/login_screen.dart';

class WalletoApp extends StatelessWidget {
  const WalletoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
    // return MultiBlocProvider(
    //   providers: [
    //     // Observe Firebase auth changes immediately when the app boots.
    //     BlocProvider<AuthBloc>(
    //       create: (_) => AuthBloc()..add(const AuthObserveRequested()),
    //     ),
    //     // ExpenseBloc is shared across all screens so CRUD + filters stay in sync.
    //     BlocProvider<ExpenseBloc>(create: (_) => ExpenseBloc()),
    //   ],
    //   child: MaterialApp(
    //     debugShowCheckedModeBanner: false,
    //     title: 'Walleto Expense Tracker',
    //     theme: AppTheme.light,
    //     routes: {
    //       HomeScreen.routeName: (_) => const HomeScreen(),
    //       LoginScreen.routeName: (_) => const LoginScreen(),
    //       AddExpenseScreen.routeName: (_) => const AddExpenseScreen(),
    //     },
    //     // Decide which screen to show based on the current auth state.
    //     home: BlocBuilder<AuthBloc, AuthState>(
    //       builder: (context, state) {
    //         if (state is Authenticated) {
    //           return const HomeScreen();
    //         }
    //         if (state is AuthLoading) {
    //           return const Scaffold(
    //             body: Center(child: CircularProgressIndicator()),
    //           );
    //         }
    //         return const LoginScreen();
    //       },
    //     ),
    //   ),
    // );
  }
}
