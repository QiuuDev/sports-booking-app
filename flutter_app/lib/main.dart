import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/services/api_service.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/home/presentation/bloc/fields_bloc.dart';
import 'features/home/data/repositories/fields_repository.dart';
import 'features/booking/presentation/bloc/booking_bloc.dart';
import 'features/booking/data/repositories/booking_repository.dart';
import 'features/splash/presentation/pages/splash_screen.dart';
import 'features/auth/presentation/pages/login_screen.dart';
import 'features/auth/presentation/pages/register_screen.dart';
import 'features/home/presentation/pages/home_screen.dart';
import 'features/home/presentation/pages/field_detail_screen.dart';
import 'features/booking/presentation/pages/booking_summary_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final sharedPreferences = await SharedPreferences.getInstance();
  final apiService = ApiService();
  
  runApp(MyApp(
    sharedPreferences: sharedPreferences,
    apiService: apiService,
  ));
}

class MyApp extends StatelessWidget {
  final SharedPreferences sharedPreferences;
  final ApiService apiService;

  const MyApp({
    Key? key,
    required this.sharedPreferences,
    required this.apiService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepository(apiService, sharedPreferences),
        ),
        RepositoryProvider<FieldsRepository>(
          create: (context) => FieldsRepository(apiService),
        ),
        RepositoryProvider<BookingRepository>(
          create: (context) => BookingRepository(apiService),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              authRepository: context.read<AuthRepository>(),
            )..add(AuthCheckRequested()),
          ),
          BlocProvider<FieldsBloc>(
            create: (context) => FieldsBloc(
              fieldsRepository: context.read<FieldsRepository>(),
            ),
          ),
          BlocProvider<BookingBloc>(
            create: (context) => BookingBloc(
              bookingRepository: context.read<BookingRepository>(),
            ),
          ),
        ],
        child: MaterialApp.router(
          title: 'Sports Booking',
          theme: AppTheme.lightTheme,
          routerConfig: _router,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }

  late final GoRouter _router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/field/:id',
        builder: (context, state) {
          final fieldId = int.parse(state.pathParameters['id']!);
          return FieldDetailScreen(fieldId: fieldId);
        },
      ),
      GoRoute(
        path: '/booking-summary',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return BookingSummaryScreen(
            field: extra['field'],
            startTime: extra['startTime'],
            endTime: extra['endTime'],
            bookingDate: extra['bookingDate'],
          );
        },
      ),
    ],
  );
}
