import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moc_mobile/core/di/injection.dart';
import 'package:moc_mobile/presentation/auth/bloc/sign_in_bloc.dart';
import 'package:moc_mobile/presentation/home/bloc/home_bloc.dart';
import 'package:moc_mobile/presentation/home/home_page.dart';
import 'package:moc_mobile/presentation/widgets/app_button.dart';
import 'package:moc_mobile/presentation/widgets/app_snack_bar.dart';
import 'package:moc_mobile/presentation/widgets/app_text_field.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: BlocConsumer<SignInBloc, SignInState>(
                listenWhen: (previous, current) =>
                    previous.signInStateEnum != current.signInStateEnum,
                listener: (context, state) {
                  switch (state.signInStateEnum) {
                    case SignInStateEnum.fail:
                      AppSnackBar.error(context, state.message);
                    case SignInStateEnum.success:
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute<void>(
                          builder: (_) => BlocProvider(
                            create: (_) => sl<HomeBloc>(),
                            child: HomePage(session: state.session),
                          ),
                        ),
                        (_) => false,
                      );
                    case SignInStateEnum.initial:
                    case SignInStateEnum.loading:
                      break;
                  }
                },
                builder: (context, state) {
                  final isLoading =
                      state.signInStateEnum == SignInStateEnum.loading;

                  return _LoginForm(isLoading: isLoading);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({required this.isLoading});

  final bool isLoading;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  var _autoValidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    final savedEmail = context.read<SignInBloc>().state.email;
    if (savedEmail.isNotEmpty) {
      _emailController.text = savedEmail;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    setState(() => _autoValidateMode = AutovalidateMode.onUserInteraction);

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    context.read<SignInBloc>().add(const SignInSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Form(
      key: _formKey,
      autovalidateMode: _autoValidateMode,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Moc Works',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in to continue',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 40),
          AppTextField(
            label: 'Email',
            controller: _emailController,
            enabled: !widget.isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email is required';
              }
              return null;
            },
            onChanged: (value) {
              context.read<SignInBloc>().add(
                SignInUsernameChange(email: value.trim()),
              );
            },
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Password',
            controller: _passwordController,
            enabled: !widget.isLoading,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _onSubmit(),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Password is required';
              }
              return null;
            },
            onChanged: (value) {
              context.read<SignInBloc>().add(
                SignInPasswordChange(password: value),
              );
            },
          ),
          const SizedBox(height: 28),
          AppButton(
            label: 'Log in',
            isLoading: widget.isLoading,
            onPressed: _onSubmit,
          ),
        ],
      ),
    );
  }
}
