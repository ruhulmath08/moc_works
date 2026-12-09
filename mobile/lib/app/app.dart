import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moc_mobile/core/di/injection.dart';
import 'package:moc_mobile/core/theme/app_theme.dart';
import 'package:moc_mobile/domain/entities/auth_session_entity.dart';
import 'package:moc_mobile/domain/use_cases/session/get_session_use_case.dart';
import 'package:moc_mobile/presentation/auth/bloc/sign_in_bloc.dart';
import 'package:moc_mobile/presentation/auth/pages/login_page.dart';
import 'package:moc_mobile/presentation/home/bloc/home_bloc.dart';
import 'package:moc_mobile/presentation/home/home_page.dart';

class MocMobileApp extends StatelessWidget {
  const MocMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Moc Works',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _SessionGate(),
    );
  }
}

class _SessionGate extends StatefulWidget {
  const _SessionGate();

  @override
  State<_SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<_SessionGate> {
  late final Future<AuthSessionEntity?> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _sessionFuture = sl<GetSessionUseCase>()();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthSessionEntity?>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final session = snapshot.data;
        if (session != null) {
          return BlocProvider(
            create: (_) => sl<HomeBloc>(),
            child: HomePage(session: session),
          );
        }

        return BlocProvider(
          create: (_) => sl<SignInBloc>(),
          child: const LoginPage(),
        );
      },
    );
  }
}
