import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/error_state.dart';
import '../profile/edit_profile_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileViewModel = ref.watch(profileViewModelProvider);
    final authViewModel = ref.watch(authViewModelProvider);
    final authState = ref.watch(authStateProvider);
    final email =
        profileViewModel.user?.email ?? authState.value?.email ?? 'No email';

    if (profileViewModel.isLoading && profileViewModel.user == null) {
      return const AppLoader(label: 'Loading profile...');
    }

    if (profileViewModel.errorMessage != null && profileViewModel.user == null) {
      return ErrorState(
        title: 'Unable to load profile',
        message: profileViewModel.errorMessage!,
        onRetry: profileViewModel.loadProfile,
      );
    }

    final user = profileViewModel.user;
    final initial = (user?.name.isNotEmpty ?? false)
        ? user!.name.trim().substring(0, 1).toUpperCase()
        : 'L';

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.horizontalPadding,
        18,
        AppConstants.horizontalPadding,
        110,
      ),
      children: [
        Text(
          'Profile',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.accentSoft,
                  child: Text(
                    initial,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user?.name.isNotEmpty == true ? user!.name : 'Luxe Customer',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  email,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EditProfileScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit profile'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Account details',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                _ProfileTile(
                  label: 'Phone',
                  value: user?.phone.isNotEmpty == true
                      ? user!.phone
                      : 'Add your phone number',
                  icon: Icons.call_outlined,
                ),
                const SizedBox(height: 12),
                _ProfileTile(
                  label: 'Address',
                  value: user?.address.isNotEmpty == true
                      ? user!.address
                      : 'Add your delivery address',
                  icon: Icons.location_on_outlined,
                ),
              ],
            ),
          ),
        ),
        if (authViewModel.errorMessage != null) ...[
          const SizedBox(height: 16),
          Text(
            authViewModel.errorMessage!,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.error),
          ),
        ],
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: authViewModel.isLoading
              ? null
              : () => ref.read(authViewModelProvider).logout(),
          icon: authViewModel.isLoading
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
              : const Icon(Icons.logout_rounded),
          label: const Text('Logout'),
        ),
      ],
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
