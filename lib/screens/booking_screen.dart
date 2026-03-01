import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../services/app_state.dart';
import 'realtime_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final TextEditingController nameController = TextEditingController();
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  bool isEmergency = false;

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> pickTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  void bookAppointment() async {
    if (nameController.text.isEmpty ||
        selectedDate == null ||
        selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    String selectedTimeString = selectedTime!.format(context);

    // 🔥 DOUBLE BOOKING PREVENTION
    bool slotAlreadyBooked = AppState.appointments.any((appointment) =>
        appointment.date.year == selectedDate!.year &&
        appointment.date.month == selectedDate!.month &&
        appointment.date.day == selectedDate!.day &&
        appointment.time == selectedTimeString &&
        appointment.status != "Completed");

    if (slotAlreadyBooked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("This time slot is already booked!")),
      );
      return;
    }

    final appointment = Appointment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: nameController.text,
      date: selectedDate!,
      time: selectedTimeString,
      isEmergency: isEmergency,
    );

    // Add appointment
    AppState.appointments.add(appointment);

    // Update real-time queue
    AppState.scheduler.addAppointment(isEmergency: isEmergency);

    // Save to local storage
    await AppState.saveAppointments();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Appointment Booked Successfully")),
    );

    setState(() {
      nameController.clear();
      selectedDate = null;
      selectedTime = null;
      isEmergency = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Appointment Management"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Patient Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: pickDate,
              child: Text(selectedDate == null
                  ? "Select Date"
                  : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: pickTime,
              child: Text(selectedTime == null
                  ? "Select Time"
                  : selectedTime!.format(context)),
            ),

            const SizedBox(height: 10),

            SwitchListTile(
              title: const Text("Emergency Case"),
              value: isEmergency,
              onChanged: (value) {
                setState(() {
                  isEmergency = value;
                });
              },
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: bookAppointment,
              child: const Text("Book Appointment"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RealTimeScreen(),
                  ),
                );
              },
              child: const Text("View Real-Time Queue"),
            ),

            const SizedBox(height: 20),

            const Text(
              "Booked Appointments",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: AppState.appointments.isEmpty
                  ? const Center(child: Text("No Appointments Yet"))
                  : ListView.builder(
                      itemCount: AppState.appointments.length,
                      itemBuilder: (context, index) {
                        final appointment =
                            AppState.appointments[index];

                        return Card(
                          child: ListTile(
                            title: Text(appointment.name),
                            subtitle: Text(
                              "${appointment.date.day}/${appointment.date.month}/${appointment.date.year} - ${appointment.time}\nStatus: ${appointment.status}",
                            ),
                            trailing: appointment.isEmergency
                                ? const Icon(Icons.warning,
                                    color: Colors.red)
                                : const Icon(Icons.check_circle,
                                    color: Colors.green),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}