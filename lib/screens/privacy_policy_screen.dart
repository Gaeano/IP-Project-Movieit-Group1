import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movieit/theme/app_styles.dart';
import 'package:movieit/theme/movieit_theme.dart';
import 'package:movieit/widgets/layout/custom_footer.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.movieItTheme;
    final isMobile = MediaQuery.sizeOf(context).width < 640;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(gradient: theme.heroGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          _Header(isMobile: isMobile),
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              isMobile ? 20 : 40,
                              12,
                              isMobile ? 20 : 40,
                              60,
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 820),
                                child: Container(
                                  padding: EdgeInsets.all(isMobile ? 22 : 36),
                                  decoration: BoxDecoration(
                                    color: theme.cardSurface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: theme.cardBorder),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Privacy Policy',
                                        style: AppStyles.heading(
                                          size: isMobile ? 26 : 34,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Last updated: November 2026  •  movieit.dcism.org',
                                        style: AppStyles.body(
                                          size: 13,
                                          color: theme.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 28),
                                      const _PolicySection(
                                        title: '1. Overview',
                                        body:
                                            'MovieIT ("we", "our", or "us") is a movie discovery and watch-night planning web application available at https://movieit.dcism.org. This Privacy Policy explains what information we collect, how we use it, and how you control your data.',
                                      ),
                                      const _PolicySection(
                                        title: '2. Information We Collect',
                                        body:
                                            '• Account Information: When you create an account or sign in with Google, we store your email address, display name, and user identifier via Supabase Authentication.\n'
                                            '• Planner & Watchlist Data: Movies you save to your watchlist, scheduled watch nights, watch logs, ratings, reviews, and notification preferences.\n'
                                            '• Google Calendar Authorization Tokens: If you connect Google Calendar, we store encrypted/restricted OAuth access and refresh tokens solely to sync your scheduled movie nights.',
                                      ),
                                      const _PolicySection(
                                        title: '3. Google Calendar API Usage',
                                        body:
                                            'MovieIT requests the https://www.googleapis.com/auth/calendar.events scope only when you explicitly click "Sync with Google Calendar". We use this permission strictly to create, update, and delete calendar events for movie nights you schedule inside MovieIT. We do not read, modify, or share your other calendar events, nor do we sell or transfer Google user data to third parties.',
                                      ),
                                      const _PolicySection(
                                        title: '4. Third-Party Services',
                                        body:
                                            'MovieIT relies on trusted infrastructure and metadata providers to operate:\n'
                                            '• Supabase (authentication and database hosting)\n'
                                            '• Google OAuth & Google Calendar API (optional sign-in and calendar sync)\n'
                                            '• TMDB & Watchmode APIs (movie metadata, posters, and streaming availability)',
                                      ),
                                      const _PolicySection(
                                        title: '5. Data Retention & Your Controls',
                                        body:
                                            'You can disconnect Google Calendar at any time from the Planner page, which immediately revokes and deletes your stored Calendar OAuth tokens from our database. You may also revoke MovieIT\'s access from your Google Account security settings. To request deletion of your account and planner data, contact us at francesannagaeamutia@gmail.com.',
                                      ),
                                      const _PolicySection(
                                        title: '6. Contact',
                                        body:
                                            'For questions regarding this Privacy Policy or your data, reach out to the MovieIT team at francesannagaeamutia@gmail.com.',
                                        isLast: true,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const CustomFooter(),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool isMobile;
  const _Header({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final theme = context.movieItTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 20 : 40,
        28,
        isMobile ? 20 : 40,
        16,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => context.go('/'),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/icons/popcorn_icon.png',
                    color: Colors.white,
                    width: 28,
                    height: 28,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'MovieIT',
                    style: GoogleFonts.bagelFatOne(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () => context.go('/'),
            icon: Icon(
              Icons.arrow_back_rounded,
              size: 16,
              color: theme.textSecondary,
            ),
            label: Text(
              'Back to Home',
              style: AppStyles.body(size: 13, color: theme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;
  final bool isLast;

  const _PolicySection({
    required this.title,
    required this.body,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.movieItTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppStyles.heading(size: 17, color: theme.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: AppStyles.body(
              size: 14,
              color: theme.textSecondary,
            ).copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}