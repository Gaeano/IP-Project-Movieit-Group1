import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:logger/logger.dart';
import 'package:movieit/widgets/universal_banner.dart';
import 'package:movieit/providers/planner_provider.dart';
import 'package:provider/provider.dart';
import 'dart:collection';

class NotificationEngine {
  static Timer? _timer;
  
  static Logger log = Logger();
  static final Set<String> _notifiedEvents = HashSet<String>();
  static void start(BuildContext context){
    if (_timer != null && _timer!.isActive)return;

    _timer = Timer.periodic(const Duration(seconds: 15), (timer){
     _checkForUpcomingMovies(context);
    });
  }

  static void stop(){
    _timer?.cancel();
    _timer = null;
  }

  static void _checkForUpcomingMovies(BuildContext context){
    final planner = context.read<PlannerProvider>();
    final prefs = planner.preferences;

    if (!prefs.notificationsEnabled) return;

    final now = DateTime.now();

    for(var event in planner.events){

      if (event.isWatched) continue;
      if (_notifiedEvents.contains(event.id)) continue;

      final reminderTime = event.scheduledDate.subtract(
        Duration(minutes: event.reminderOffsetMinutes),
      );

      String convertedTime = _formatReminderTime(event.reminderOffsetMinutes);  
      

      if (now.isAfter(reminderTime) && now.isBefore(event.scheduledDate)){
        UniversalBanner.show(
          context: context, 
          title: "Movie scheduled in $convertedTime",
          subTitle: "Get ready to watch ${event.movieTitle} on ${event.platform}.",
          imageUrl: event.posterUrl,
        );
        _notifiedEvents.add(event.id);

      }
    }
  }

  static String _formatReminderTime(int reminderTime){
    int convertedTime;
    String placeholder;
    if (reminderTime % 1440 == 0){
      convertedTime = reminderTime ~/ 1440;
      if (convertedTime == 1) {
        placeholder = "Day";
      } else {
        placeholder = "Days";
      }
      return "$convertedTime $placeholder!";
    } else if (reminderTime % 60 == 0){
      convertedTime = reminderTime ~/ 60;
      if (convertedTime == 1) {
        placeholder = "Hour";
      } else {
        placeholder = "Hours";
      }
      return "$convertedTime $placeholder!";
    } 
    if (reminderTime == 1){
      placeholder = "Minute";
    } else {
      placeholder = "Minutes";
    }
    return "$reminderTime $placeholder!";
  }

}


