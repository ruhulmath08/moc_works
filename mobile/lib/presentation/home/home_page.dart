import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moc_mobile/core/di/injection.dart';
import 'package:moc_mobile/domain/entities/auth_session_entity.dart';
import 'package:moc_mobile/domain/use_cases/clear_app_data_use_case.dart';
import 'package:moc_mobile/presentation/auth/bloc/sign_in_bloc.dart';
import 'package:moc_mobile/presentation/auth/pages/login_page.dart';
import 'package:moc_mobile/presentation/home/bloc/home_bloc.dart';
import 'package:moc_mobile/presentation/moc_video/bloc/moc_video_bloc.dart';
import 'package:moc_mobile/presentation/moc_video/page/moc_video_page.dart';
import 'package:moc_mobile/presentation/widgets/app_button.dart';
import 'package:moc_mobile/presentation/widgets/app_confirm_dialog.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.session});

  final AuthSessionEntity? session;

  Future<void> _onLogoutPressed(BuildContext context) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Log out',
      message: 'Are you sure you want to log out? This will clear all app data from this device.',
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
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.0),
        child: Center(
          child: BlocListener<HomeBloc, HomeState>(
            listenWhen: (state, previous) =>
                state.signInState != previous.signInState,
            listener: (context, state) {
              if (state.signInState == HomeStateEnum.success) {
                final handoff = state.handoffEntity;
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BlocProvider(
                      create: (_) {
                        final bloc = sl<MocVideoBloc>();
                        if (handoff != null) {
                          bloc.add(MocVideoOpened(handoff));
                        }
                        return bloc;
                      },
                      child: const MocVideoPage(),
                    ),
                  ),
                );
              }
            },
            child: AppButton(
              label: "Go to MocVideo",
              onPressed: () {
                context.read<HomeBloc>().add(GoToMocVideoEvent());
              },
            ),
          ),
        ),
      ),
    );
  }
}
