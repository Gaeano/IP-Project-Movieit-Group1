import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:movieit/providers/planner_provider.dart';
import 'package:movieit/widgets/import_export_modal.dart';
import 'package:movieit/widgets/schedule_movie_modal.dart';
import 'package:movieit/widgets/universal_banner.dart';
import '../theme/app_styles.dart';
import '../theme/app_colors.dart';

import '../widgets/calendar_card.dart';
import '../widgets/layout/custom_footer.dart';
import '../widgets/monthly_goal_card.dart';
import '../widgets/pending_review_card.dart';
import '../widgets/platforms_card.dart';
import '../widgets/recent_activity_card.dart';
import '../widgets/roulette_card.dart';
import '../widgets/stats_card.dart';
import '../widgets/streak_card.dart';
import '../widgets/watchlist_section.dart';


class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.plannerBg,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              const _TopBar(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 900) {
                      return const _DesktopLayout();
                    }
                    return const _MobileLayout();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 560;
    return Padding(
      padding: EdgeInsets.fromLTRB(compact ? 16 : 40, 20, compact ? 16 : 40, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'My Planner',
              style: AppStyles.value(size: compact ? 22 : 26),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ScheduleMovieNightButton(compact: compact),
              SizedBox(width: compact ? 8 : 12),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      barrierColor: Colors.black.withValues(alpha: 0.7),
                      builder: (context) => const ImportExportModal(),
                    );
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.plannerSurface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: const Icon(
                      Icons.import_export_rounded,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScheduleMovieNightButton extends StatelessWidget {
  final bool compact;
  const _ScheduleMovieNightButton({required this.compact});

  void _schedule(BuildContext context) {
    final planner = context.read<PlannerProvider>();
    final movies = planner.watchlist;
    if (movies.isEmpty) {
      if (planner.preferences.notificationsEnabled) {
        UniversalBanner.show(
          context: context,
          title: 'Watchlist is Empty',
          subTitle: 'Add movies to your watchlist before scheduling a movie night.',
          fallbackIcon: Icons.movie_creation_outlined,
        );
      }
      return;
    }
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (_) => ScheduleFromWatchlistModal(movies: movies),
    );
  }

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Schedule a movie night',
    child: InkWell(
      onTap: () => _schedule(context),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 36,
        padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12),
        constraints: BoxConstraints(minWidth: compact ? 36 : 0),
        decoration: BoxDecoration(
          color: AppColors.plannerCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.softPeriwinkle.withOpacity(0.5)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.calendar_month_outlined, color: AppColors.softPeriwinkle, size: 17),
          if (!compact) ...[
            const SizedBox(width: 7),
            Text('Schedule a movie night', style: AppStyles.body(size: 12, color: AppColors.softPeriwinkle)),
          ],
        ]),
      ),
    ),
  );
}

class _DesktopLayout extends StatelessWidget {
  const _DesktopLayout();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 0, 40, 60),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      StreakCard(),
                      SizedBox(height: 12),
                      MonthlyGoalCard(),
                      SizedBox(height: 12),
                      CalendarCard(),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      StatsCard(),
                      SizedBox(height: 16),
                      PendingReviewCard(),
                      SizedBox(height: 16),
                      WatchlistSection(),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      RouletteCard(),
                      SizedBox(height: 12),
                      PlatformsCard(),
                      SizedBox(height: 12),
                      RecentActivityCard(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const CustomFooter(),
        ],
      ),
    );
  }
}

class _MobileLayout extends StatelessWidget {
  const _MobileLayout();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              MediaQuery.sizeOf(context).width < 560 ? 16 : 40,
              0,
              MediaQuery.sizeOf(context).width < 560 ? 16 : 40,
              60,
            ),
            child: Column(
              children: const [
                Row(children: [
                  Expanded(child: StreakCard()),
                  SizedBox(width: 12),
                  Expanded(child: MonthlyGoalCard()),
                ]),
                SizedBox(height: 12),
                StatsCard(),
                SizedBox(height: 12),
                CalendarCard(),
                SizedBox(height: 12),
                PendingReviewCard(),
                SizedBox(height: 12),
                RouletteCard(),
                SizedBox(height: 12),
                WatchlistSection(),
                SizedBox(height: 12),
                PlatformsCard(),
                SizedBox(height: 12),
                RecentActivityCard(),
              ],
            ),
          ),
          const CustomFooter(),
        ],
      ),
    );
  }
}
