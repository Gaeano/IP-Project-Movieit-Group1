import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; //from the signup button feat
import 'package:google_fonts/google_fonts.dart';
import 'package:movieit/providers/auth_provider.dart';
import 'package:movieit/widgets/hover_action_icon.dart';
import 'package:movieit/widgets/notification_widget.dart';
import 'package:movieit/widgets/settings_widget.dart';
import 'package:provider/provider.dart';

class CustomNavBar extends StatelessWidget implements PreferredSizeWidget {
  final String activeCategory;
  final Function(String) onTap;

  

  const CustomNavBar({
    super.key,
    required this.activeCategory,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();  
    final isLoggedIn = auth.isAuthenticated;
    
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/icons/popcorn_icon.png',
                    color: Colors.white,
                    width: 30,
                    height: 30,
                  ),
                  const SizedBox(width: 10,),
              
                  Text(
                    "MovieIT", 
                    style: GoogleFonts.bagelFatOne(color: Colors.white, fontSize: 20)
                  ),
                ],
              ),
            ),

            _buildGlassNavPill(),

            Align(
              alignment: Alignment.centerRight,
              child: isLoggedIn
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HoverActionIcon(
                          icon: Icons.notifications_none_rounded,
                          onTap: () {
                            showGeneralDialog(
                              context: context,
                              barrierColor: Colors.transparent,
                              barrierDismissible: true,
                              barrierLabel: "Dismiss Notifications",
                              transitionDuration:
                                  const Duration(milliseconds: 200),
                              pageBuilder:
                                  (context, animation, secondaryAnimation) {
                                return const Align(
                                  alignment: Alignment.topRight,
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 70, right: 24),
                                    child: NotificationWidget(),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(width: 10),
                        _UserAvatarButton(
                          avatarUrl: auth.avatarUrl,
                          initials: auth.initials,
                          onTap: () {
                            showGeneralDialog(
                              context: context,
                              barrierColor: Colors.transparent,
                              barrierDismissible: true,
                              barrierLabel: "Dismiss Profile Menu",
                              transitionDuration:
                                  const Duration(milliseconds: 200),
                              pageBuilder:
                                  (context, animation, secondaryAnimation) {
                                return const Align(
                                  alignment: Alignment.topRight,
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 70, right: 24),
                                    child: SettingsWidget(),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    )
                  : InkWell(
                      onTap: () => context.go('/auth'),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFAC66FF).withOpacity(0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: const Text(
                          'Sign in',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassNavPill() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(50),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A).withOpacity(0.65),
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min, 
            children: [
              _GlassNavItem(
                icon: Icons.home_rounded, 
                isActive: activeCategory == 'Home',
                onTap: () => onTap('Home'),
              ),
              const SizedBox(width: 20,),

              _GlassNavItem(
                icon: Icons.search_rounded, 
                isActive: activeCategory == 'Search',
                onTap: () => onTap('Search'),
              ),
              const SizedBox(width: 20,),
              
              _GlassNavItem(
                icon: Icons.space_dashboard_rounded, 
                isActive: activeCategory == 'Planner',
                onTap: () => onTap('Planner'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(90);
}

class _GlassNavItem extends StatefulWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _GlassNavItem({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_GlassNavItem> createState() => _GlassNavItemState();
}

class _GlassNavItemState extends State<_GlassNavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          decoration: BoxDecoration(
            color: widget.isActive 
                ? const Color(0xFFAC66FF).withOpacity(0.2) 
                : (_isHovered ? const Color(0xFFAC66FF).withOpacity(0.2) : Colors.transparent),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(
              color: widget.isActive ? Colors.white.withOpacity(0.2) : Colors.transparent,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                color: widget.isActive || _isHovered ? const Color(0xFFAC66FF) : Colors.white.withOpacity(0.7),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserAvatarButton extends StatefulWidget {
  final String? avatarUrl;
  final String initials;
  final VoidCallback onTap;

  const _UserAvatarButton({
    required this.avatarUrl,
    required this.initials,
    required this.onTap,
  });

  @override
  State<_UserAvatarButton> createState() => _UserAvatarButtonState();
}

class _UserAvatarButtonState extends State<_UserAvatarButton> {
  bool _isHovered = false;

  Widget _buildInitials() {
    return Container(
      color: const Color(0xFFAC66FF).withValues(alpha: 0.28),
      alignment: Alignment.center,
      child: Text(
        widget.initials,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 38,
          height: 38,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFFAC66FF)
                  : Colors.white.withValues(alpha: 0.25),
              width: 1.5,
            ),
          ),
          child: ClipOval(
            child: widget.avatarUrl != null
                ? Image.network(
                    widget.avatarUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildInitials(),
                  )
                : _buildInitials(),
          ),
        ),
      ),
    );
  }
}
