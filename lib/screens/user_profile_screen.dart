import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_colors.dart';
import 'package:mobile_labs/core/app_routes.dart';
import 'package:mobile_labs/core/app_spacing.dart';
import 'package:mobile_labs/logic/auth/auth_cubit.dart';
import 'package:mobile_labs/logic/auth/auth_state.dart';
import 'package:mobile_labs/logic/station/station_cubit.dart';
import 'package:mobile_labs/logic/station/station_state.dart';
import 'package:mobile_labs/widgets/primary_button.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Вийти з акаунта?'),
        content: const Text('Потрібно буде знову ввійти в застосунок.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Скасувати'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Вийти'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<AuthCubit>().signOut();
  }

  /// Секретний тригер: вмикає ліхтарик через плагін.
  /// На платформах без підтримки показує попередження, а не падає.
  Future<void> _triggerFlashlight(BuildContext context) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      final bool isOn = await MyFlashlightPlugin.toggle();
      messenger.showSnackBar(
        SnackBar(
          content: Text(isOn ? 'Ліхтарик увімкнено' : 'Ліхтарик вимкнено'),
        ),
      );
    } on FlashlightException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  void _onStateChanged(BuildContext context, AuthState state) {
    if (state.status != AuthStatus.unauthenticated) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.login, (Route<dynamic> route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: _onStateChanged,
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (BuildContext context, AuthState authState) {
          final user = authState.user;
          return Scaffold(
            appBar: AppBar(title: const Text('Профіль')),
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: <Widget>[
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primary,
                        child: Icon(
                          Icons.person,
                          size: 40,
                          color: AppColors.surface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        user?.name ?? 'Гість',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _ProfileTile(
                        icon: Icons.mail_outline,
                        label: 'Email',
                        value: user?.email ?? '—',
                      ),
                      BlocBuilder<StationCubit, StationState>(
                        builder: (BuildContext context, StationState state) {
                          return GestureDetector(
                            onLongPress: () => _triggerFlashlight(context),
                            child: _ProfileTile(
                              icon: Icons.bolt,
                              label: 'Станція',
                              value: state.station.name,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      PrimaryButton(
                        label: 'Вийти',
                        icon: Icons.logout,
                        onPressed: () => _confirmLogout(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}
