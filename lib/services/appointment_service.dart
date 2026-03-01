import 'package:uuid/uuid.dart';
import '../models/appointment.dart';

class AppointmentService {
  final List<Appointment> _appointments = [];

  List<Appointment> getAppointments() {
    return _appointments;
  }

  bool isSlotBooked(DateTime date, String time) {
    return _appointments.any((appointment) =>
        appointment.date.year == date.year &&
        appointment.date.month == date.month &&
        appointment.date.day == date.day &&
        appointment.time == time);
  }

  bool bookAppointment(
      String name,
      DateTime date,
      String time,
      bool isEmergency) {

    // Prevent duplicate booking unless emergency
    if (!isEmergency && isSlotBooked(date, time)) {
      return false;
    }

    final newAppointment = Appointment(
      id: const Uuid().v4(),
      name: name,
      date: date,
      time: time,
      isEmergency: isEmergency,
      status: isEmergency ? "Emergency" : "Pending",
    );

    // Emergency gets priority
    if (isEmergency) {
      _appointments.insert(0, newAppointment);
    } else {
      _appointments.add(newAppointment);
    }

    return true;
  }
}