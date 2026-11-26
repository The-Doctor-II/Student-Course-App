import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_header.dart';
import '../widgets/stylish_scaffold.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> logout(BuildContext context) async {
    await AuthService().logout();

    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  Future<void> showEditNameDialog(BuildContext context, String currentName) async {
    final profileService = ProfileService();
    final nameController = TextEditingController(text: currentName);

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_rounded),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();

                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Name cannot be empty')),
                  );
                  return;
                }

                await profileService.updateProfile(name: name);

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileService = ProfileService();

    return StylishScaffold(
      title: 'Profile',
      body: StreamBuilder(
        stream: profileService.profileStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Could not load profile',
              subtitle: 'Something went wrong while loading your profile.',
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final profile = snapshot.data;

          if (profile == null) {
            return const EmptyState(
              icon: Icons.person_off_rounded,
              title: 'Profile not found',
              subtitle: 'Your profile information could not be found.',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GradientHeader(
                title: profile.name,
                subtitle: profile.email,
                icon: Icons.person_rounded,
                trailing: IconButton(
                  onPressed: () {
                    showEditNameDialog(context, profile.name);
                  },
                  icon: const Icon(
                    Icons.edit_rounded,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 22),

              GlassCard(
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        height: 46,
                        width: 46,
                        decoration: BoxDecoration(
                          color: AppColors.softPurple,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.badge_rounded,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                      title: const Text(
                        'Account Type',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.deepPurple,
                        ),
                      ),
                      subtitle: const Text('Student'),
                    ),

                    const Divider(),

                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        height: 46,
                        width: 46,
                        decoration: BoxDecoration(
                          color: AppColors.softPurple,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.email_rounded,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                      title: const Text(
                        'Email',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.deepPurple,
                        ),
                      ),
                      subtitle: Text(profile.email),
                    ),

                    const Divider(),

                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        height: 46,
                        width: 46,
                        decoration: BoxDecoration(
                          color: AppColors.softPurple,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.school_rounded,
                          color: AppColors.primaryPurple,
                        ),
                      ),
                      title: const Text(
                        'App',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.deepPurple,
                        ),
                      ),
                      subtitle: const Text('StudyFlow Course Manager'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Logout'),
                  onPressed: () => logout(context),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}