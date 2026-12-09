import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/logic/auth/auth_cubit.dart';
import 'package:mobile_labs/logic/auth/auth_state.dart';
import 'package:mobile_labs/widgets/app_text_field.dart';
import 'package:mobile_labs/widgets/auth_layout.dart';
import 'package:mobile_labs/widgets/primary_button.dart';

/// StatefulWidget тут лише для TextEditingController (дозволений виняток).
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthCubit>().register(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      confirm: _confirmController.text,
    );
  }

  void _onStateChanged(BuildContext context, AuthState state) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (state.status == AuthStatus.registered) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Акаунт створено. Увійдіть у застосунок.'),
        ),
      );
      Navigator.of(context).pop();
    } else if (state.status == AuthStatus.failure) {
      messenger.showSnackBar(SnackBar(content: Text(state.message ?? '')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: _onStateChanged,
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (BuildContext context, AuthState state) {
          final AuthFieldErrors errors = state.fieldErrors;
          return AuthLayout(
            title: 'Реєстрація',
            children: <Widget>[
              AppTextField(
                label: "Ім'я",
                icon: Icons.person_outline,
                controller: _nameController,
                errorText: errors.name,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Email',
                hint: 'name@example.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                controller: _emailController,
                errorText: errors.email,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Пароль',
                icon: Icons.lock_outline,
                obscureText: true,
                controller: _passwordController,
                errorText: errors.password,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Підтвердіть пароль',
                icon: Icons.lock_outline,
                obscureText: true,
                controller: _confirmController,
                errorText: errors.confirmPassword,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Створити акаунт',
                icon: Icons.person_add,
                isLoading: state.isLoading,
                onPressed: _submit,
              ),
              TextButton(
                onPressed: state.isLoading
                    ? null
                    : () => Navigator.of(context).pop(),
                child: const Text('Вже є акаунт? Увійти'),
              ),
            ],
          );
        },
      ),
    );
  }
}
