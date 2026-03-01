import 'dart:convert';

class Appointment {
  final String id;
  final String name;
  final DateTime date;
  final String time;
  final bool isEmergency;
  String status;

  Appointment({
    required this.id,
    required this.name,
    required this.date,
    required this.time,
    required this.isEmergency,
    this.status = "Pending",
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'date': date.toIso8601String(),
      'time': time,
      'isEmergency': isEmergency,
      'status': status,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'],
      name: map['name'],
      date: DateTime.parse(map['date']),
      time: map['time'],
      isEmergency: map['isEmergency'],
      status: map['status'],
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Appointment.fromJson(String source) =>
      Appointment.fromMap(jsonDecode(source));
}