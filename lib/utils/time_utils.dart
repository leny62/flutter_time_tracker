String minutesToHhMm(int minutes) {
  final int hours = minutes ~/ 60;
  final int mins = minutes % 60;
  return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
}

String minutesRangeLabel(int start, int end) {
  return '${minutesToHhMm(start)} - ${minutesToHhMm(end)}';
}

String formatMinutes(int minutes) {
  final int hours = minutes ~/ 60;
  final int mins = minutes % 60;
  
  if (hours > 0 && mins > 0) {
    return '${hours}h ${mins}m';
  } else if (hours > 0) {
    return '${hours}h';
  } else {
    return '${mins}m';
  }
}
