import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moc_mobile/core/di/injection.dart';
import 'package:moc_mobile/domain/entities/auth_session_entity.dart';
import 'package:moc_mobile/domain/use_cases/clear_app_data_use_case.dart';
import 'package:moc_mobile/presentation/auth/bloc/sign_in_bloc.dart';
import 'package:moc_mobile/presentation/auth/pages/login_page.dart';
import 'package:moc_mobile/presentation/widgets/app_confirm_dialog.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.session});

  final AuthSessionEntity? session;

  Future<void> _onLogoutPressed(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Log out',
      message:
          'Are you sure you want to log out? This will clear all app data from this device.',
      cancelLabel: 'Cancel',
      confirmLabel: 'Confirm',
    );

    if (!confirmed || !context.mounted) return;

    await sl<ClearAppDataUseCase>()();
    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => sl<SignInBloc>(),
          child: const LoginPage(),
        ),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = session?.user;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            onPressed: () => _onLogoutPressed(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Welcome${user == null ? '' : ', ${user.fullName}'}',
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              if (user != null) ...[
                const SizedBox(height: 8),
                Text(user.email, style: theme.textTheme.bodyLarge),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
