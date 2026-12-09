import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_routes.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/logic/auth/auth_cubit.dart';
import 'package:mobile_labs/logic/auth/auth_state.dart';
import 'package:mobile_labs/widgets/app_text_field.dart';
import 'package:mobile_labs/widgets/auth_layout.dart';
import 'package:mobile_labs/widgets/primary_button.dart';

/// StatefulWidget тут лише для TextEditingController (дозволений виняток).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthCubit>().signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  void _onStateChanged(BuildContext context, AuthState state) {
    // Реагуємо лише на видимий екран: інакше помилка реєстрації
    // показалася б і під нею.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (state.status == AuthStatus.authenticated) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
    } else if (state.status == AuthStatus.failure) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.message ?? '')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: _onStateChanged,
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (BuildContext context, AuthState state) {
          return AuthLayout(
            title: 'Вхід',
            children: <Widget>[
              AppTextField(
                label: 'Email',
                hint: 'name@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                controller: _emailController,
                errorText: state.fieldErrors.email,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Пароль',
                icon: Icons.lock_outline,
                obscureText: true,
                controller: _passwordController,
                errorText: state.fieldErrors.password,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Увійти',
                icon: Icons.login,
                isLoading: state.isLoading,
                onPressed: _submit,
              ),
              TextButton(
                onPressed: state.isLoading
                    ? null
                    : () =>
                          Navigator.of(context)
                              .pushNamed(AppRoutes.registration),
                child: const Text('Немає акаунта? Зареєструватися'),
              ),
            ],
          );
        },
      ),
    );
  }
}
