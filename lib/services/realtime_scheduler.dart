class RealTimeScheduler {
  int normalQueue = 0;
  int emergencyQueue = 0;
  int avgConsultationTime = 15;

  int get totalQueue => normalQueue + emergencyQueue;

  int get waitingTime => totalQueue * avgConsultationTime;

  void addAppointment({bool isEmergency = false}) {
    if (isEmergency) {
      emergencyQueue++;
    } else {
      normalQueue++;
    }
  }

  void completeAppointment({bool isEmergency = false}) {
    if (emergencyQueue > 0) {
      emergencyQueue--;
    } else if (normalQueue > 0) {
      normalQueue--;
    }
  }
}