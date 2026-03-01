import 'package:flutter/material.dart';
import '../services/app_state.dart';

class RealTimeScreen extends StatefulWidget {
  const RealTimeScreen({super.key});

  @override
  State<RealTimeScreen> createState() => _RealTimeScreenState();
}

class _RealTimeScreenState extends State<RealTimeScreen> {

  Color getLoadColor(int queue) {
    if (queue <= 2) return Colors.green;
    if (queue <= 5) return Colors.orange;
    return Colors.red;
  }

  void completeAppointment() async {
  if (AppState.appointments.isNotEmpty) {
    setState(() {
      final appointment = AppState.appointments.first;

      appointment.status = "Completed";

      AppState.scheduler.completeAppointment(
        isEmergency: appointment.isEmergency,
      );
    });

    // Save updated data to browser storage
    await AppState.saveAppointments();
  }
}
  @override
  Widget build(BuildContext context) {
    final scheduler = AppState.scheduler;

    return Scaffold(
      appBar: AppBar(title: const Text("Real-Time Scheduling")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Emergency Patients: ${scheduler.emergencyQueue}",
                style: const TextStyle(fontSize: 20)),
            Text("Normal Patients: ${scheduler.normalQueue}",
                style: const TextStyle(fontSize: 20)),

            const SizedBox(height: 10),

            Text(
              "Total Queue: ${scheduler.totalQueue}",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: getLoadColor(scheduler.totalQueue),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Estimated Waiting Time: ${scheduler.waitingTime} mins",
              style: const TextStyle(fontSize: 22),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: completeAppointment,
              child: const Text("Mark Appointment Completed"),
            ),
          ],
        ),
      ),
    );
  }
}