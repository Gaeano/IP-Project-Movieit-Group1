import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:movieit/models/scheduled_event.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/planner_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_styles.dart';
import 'surface_card.dart';

class CalendarCard extends StatefulWidget {
  const CalendarCard({super.key});

  @override
  State<CalendarCard> createState() => _CalendarCardState();
}

class _CalendarCardState extends State<CalendarCard> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  DateTime _norm(DateTime d) => DateTime(d.year, d.month, d.day);

  Widget _dateCell(DateTime date, {bool selected = false, bool outside = false}) {
    final events = context.read<PlannerProvider>().events.where(
      (event) => isSameDay(event.scheduledDate, date),
    );
    final watched = events.any((event) => event.isWatched);
    final planned = events.any((event) => !event.isWatched);
    final today = isSameDay(date, DateTime.now());
    final fill = today
        ? AppColors.accentDim
        : watched
            ? AppColors.successGreenDim
            : Colors.transparent;
    final textColor = today
        ? AppColors.softPeriwinkle
        : watched
            ? AppColors.successGreen
            : outside
                ? const Color(0xFF3A3A5A)
                : AppColors.white;

    return Container(
      margin: const EdgeInsets.all(5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(8),
        border: (selected || (!today && planned))
            ? Border.all(
                color: AppColors.softPeriwinkle,
                width: selected ? 1.5 : 1,
              )
            : null,
      ),
      child: Text(
        '${date.day}',
        style: TextStyle(
          color: textColor,
          fontWeight: today || watched || selected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
      ),
    );
  }

  Future<void> _connect(BuildContext context, PlannerProvider planner) async {
    try {
      await planner.connectGoogleCalendar();
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  Future<void> _disconnect(BuildContext context, PlannerProvider planner) async {
    try {
      await planner.disconnectGoogleCalendar();
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlannerProvider>(
      builder: (context, planner, _) {
        final eventMap = <DateTime, List<ScheduledEvent>>{};
        for (final event in planner.events) {
          eventMap.putIfAbsent(_norm(event.scheduledDate), () => []).add(event);
        }

        final visibleEvents = _selectedDay == null
            ? planner.events
                .where((event) => !event.isWatched &&
                    !_norm(event.scheduledDate).isBefore(_norm(DateTime.now())))
                .toList()
            : eventMap[_norm(_selectedDay!)] ?? <ScheduledEvent>[];
        visibleEvents.sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));

        return SurfaceCard(
          headerLeft: Expanded(
            child: Row(
              children: [
                _CircleNavBtn(
                  icon: Icons.chevron_left,
                  onTap: () => setState(() => _focusedDay =
                      DateTime(_focusedDay.year, _focusedDay.month - 1)),
                ),
                Expanded(
                  child: Text(
                    DateFormat('MMMM yyyy').format(_focusedDay),
                    style: AppStyles.heading(size: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
                _CircleNavBtn(
                  icon: Icons.chevron_right,
                  onTap: () => setState(() => _focusedDay =
                      DateTime(_focusedDay.year, _focusedDay.month + 1)),
                ),
              ],
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TableCalendar<ScheduledEvent>(
                firstDay: DateTime.utc(2020),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                headerVisible: false,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                eventLoader: (day) => eventMap[_norm(day)] ?? const [],
                startingDayOfWeek: StartingDayOfWeek.sunday,
                onDaySelected: (day, focusedDay) => setState(() {
                  _selectedDay = isSameDay(_selectedDay, day) ? null : day;
                  _focusedDay = focusedDay;
                }),
                onPageChanged: (focusedDay) => setState(() => _focusedDay = focusedDay),
                daysOfWeekStyle: DaysOfWeekStyle(
                  dowTextFormatter: (date, locale) => DateFormat.E(locale).format(date)[0],
                  weekdayStyle: AppStyles.body(size: 11, color: AppColors.textMuted),
                  weekendStyle: AppStyles.body(size: 11, color: AppColors.textMuted),
                ),
                calendarStyle: const CalendarStyle(
                  defaultTextStyle: TextStyle(color: Colors.white, fontSize: 12),
                  weekendTextStyle: TextStyle(color: Colors.white, fontSize: 12),
                  outsideTextStyle: TextStyle(color: Color(0xFF3A3A5A), fontSize: 12),
                  todayDecoration: BoxDecoration(color: Color(0xFF2A1A4A), shape: BoxShape.circle),
                  todayTextStyle: TextStyle(color: AppColors.softPeriwinkle, fontWeight: FontWeight.bold, fontSize: 12),
                  markersMaxCount: 0,
                ),
                calendarBuilders: CalendarBuilders(
                  selectedBuilder: (ctx, date, _) => _dateCell(date, selected: true),
                  todayBuilder: (ctx, date, _) => _dateCell(date),
                  defaultBuilder: (ctx, date, _) => _dateCell(date),
                  outsideBuilder: (ctx, date, _) => _dateCell(date, outside: true),
                ),
              ),
              const SizedBox(height: 16),
              const Divider(color: AppColors.dividerSubtle, height: 1),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedDay == null
                          ? 'UPCOMING'
                          : DateFormat('E, MMM d').format(_selectedDay!).toUpperCase(),
                      style: AppStyles.label(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_selectedDay != null)
                    TextButton(
                      onPressed: () => setState(() => _selectedDay = null),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.softPeriwinkle,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('All Upcoming'),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (visibleEvents.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: AppColors.plannerSurface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(children: [
                    const Icon(Icons.event_busy_rounded, color: AppColors.textMuted, size: 28),
                    const SizedBox(height: 8),
                    Text(
                      _selectedDay == null ? 'No upcoming movies.' : 'No movies on this day.',
                      style: AppStyles.body(size: 12),
                    ),
                  ]),
                )
              else
                ...visibleEvents.map((event) => _EventRow(
                      event: event,
                      selectedDay: _selectedDay,
                    )),
              const SizedBox(height: 6),
              _CalendarFooter(
                planner: planner,
                onConnect: () => _connect(context, planner),
                onDisconnect: () => _disconnect(context, planner),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EventRow extends StatelessWidget {
  final ScheduledEvent event;
  final DateTime? selectedDay;
  const _EventRow({required this.event, required this.selectedDay});

  @override
  Widget build(BuildContext context) {
    final synced = event.googleEventId != null && event.googleEventId!.isNotEmpty;
    final date = selectedDay ?? event.scheduledDate;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.plannerSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${DateFormat('E MMM d').format(date)} — ${event.movieTitle}',
                  style: AppStyles.heading(size: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text('${DateFormat('h:mm a').format(event.scheduledDate)} · ${event.platform}',
                  style: AppStyles.body(size: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        if (synced) ...[
          const SizedBox(width: 8),
          const Tooltip(
            message: 'Synced to Google Calendar',
            child: Icon(Icons.event_available_rounded, color: AppColors.successGreen, size: 16),
          ),
        ],
        const SizedBox(width: 10),
        const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.textMuted, size: 13),
      ]),
    );
  }
}

class _CalendarFooter extends StatelessWidget {
  final PlannerProvider planner;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;
  const _CalendarFooter({required this.planner, required this.onConnect, required this.onDisconnect});

  @override
  Widget build(BuildContext context) {
    Widget statusDot(Color color) => Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        );

    final warning = planner.calendarReauthRequired;
    final connected = planner.isCalendarConnected;
    final color = warning
        ? const Color(0xFFFFC857)
        : connected
            ? AppColors.successGreen
            : AppColors.softPeriwinkle;
    final label = warning
        ? 'Reconnect Google Calendar'
        : connected
            ? 'Google Calendar Synced'
            : 'Sync with Google Calendar';

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.only(top: 10),
      decoration: const BoxDecoration(
        color: AppColors.plannerSurface,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Row(children: [
        Expanded(
          child: InkWell(
            onTap: planner.calendarBusy || connected ? null : onConnect,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                if (planner.calendarBusy) ...[
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppColors.softPeriwinkle),
                    ),
                  ),
                  const SizedBox(width: 9),
                ] else if (connected || warning) ...[
                  statusDot(color),
                  const SizedBox(width: 9),
                ] else ...[
                  const Icon(Icons.calendar_month_outlined,
                      color: AppColors.softPeriwinkle, size: 16),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    planner.calendarBusy ? 'Connecting to Google Calendar…' : label,
                    style: AppStyles.body(size: 11, color: color),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ]),
            ),
          ),
        ),
        if (connected && !planner.calendarBusy)
          PopupMenuButton<String>(
            tooltip: 'Google Calendar options',
            color: AppColors.plannerCard,
            icon: const Icon(Icons.more_horiz_rounded, color: AppColors.textMuted, size: 20),
            onSelected: (action) async {
              if (action == 'open') {
                try {
                  final launched = await launchUrl(
                    Uri.parse('https://calendar.google.com'),
                    mode: LaunchMode.externalApplication,
                  );
                  if (!launched && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Could not open Google Calendar.')),
                    );
                  }
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error.toString())),
                  );
                }
              } else if (action == 'disconnect') {
                onDisconnect();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'open', child: Text('Open Google Calendar')),
              PopupMenuItem(value: 'disconnect', child: Text('Disconnect')),
            ],
          ),
      ]),
    );
  }
}

class _CircleNavBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleNavBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            width: 26,
            height: 26,
            decoration: const BoxDecoration(color: AppColors.dividerSubtle, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.white, size: 15),
          ),
        ),
      );
}
