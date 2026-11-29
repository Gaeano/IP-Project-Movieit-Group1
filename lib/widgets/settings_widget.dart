import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:movieit/providers/auth_provider.dart';
import 'package:movieit/theme/app_colors.dart';
import 'package:movieit/widgets/settings_list.dart'; // adjust path if needed

class SettingsWidget extends StatelessWidget {
  const SettingsWidget({super.key});

  Future<void> _handleSignOut(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    await auth.signOut();
    router.go('/');
  }

  Widget _buildAvatar(AuthProvider auth) {
    Widget fallback() => Container(
          color: AppColors.softPeriwinkle.withOpacity(0.25),
          alignment: Alignment.center,
          child: Text(
            auth.initials,
            style: const TextStyle(
              color: AppColors.softPeriwinkle,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        );

    return ClipOval(
      child: SizedBox(
        width: 40,
        height: 40,
        child: auth.avatarUrl != null
            ? Image.network(
                auth.avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => fallback(),
              )
            : fallback(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Material(
      color: Colors.transparent,
      child: Container(
        width: 300,
        decoration: BoxDecoration(
          color: const Color(0xFF191724),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.45),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // User profile header (displays Google photo/name if signed in with Google)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Row(
                children: [
                  _buildAvatar(auth),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          auth.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (auth.userEmail.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            auth.userEmail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.55),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Divider(height: 1, color: Colors.white.withOpacity(0.08)),

            // Existing SettingsList: "Show in-app banners" + "Report a Bug"
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: SettingsList(),
            ),

            Divider(height: 1, color: Colors.white.withOpacity(0.08)),

            // Sign out button (styled to line up with Report a Bug)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
              child: TextButton.icon(
                onPressed: auth.isLoading ? null : () => _handleSignOut(context),
                icon: const Icon(
                  Icons.logout_rounded,
                  color: Colors.redAccent,
                  size: 20,
                ),
                label: const Text(
                  'Sign out',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: TextButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}