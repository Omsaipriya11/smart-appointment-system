import 'package:shared_preferences/shared_preferences.dart';
import '../models/appointment.dart';
import 'realtime_scheduler.dart';

class AppState {
  static final RealTimeScheduler scheduler = RealTimeScheduler();
  static List<Appointment> appointments = [];

  static Future<void> loadAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? storedList = prefs.getStringList('appointments');

    if (storedList != null) {
      appointments =
          storedList.map((item) => Appointment.fromJson(item)).toList();

      scheduler.normalQueue = 0;
      scheduler.emergencyQueue = 0;

      for (var appointment in appointments) {
        if (appointment.status != "Completed") {
          scheduler.addAppointment(
              isEmergency: appointment.isEmergency);
        }
      }
    }
  }

  static Future<void> saveAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> jsonList =
        appointments.map((a) => a.toJson()).toList();

    await prefs.setStringList('appointments', jsonList);
  }
}