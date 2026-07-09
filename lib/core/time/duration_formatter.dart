String formatDuration(Duration duration, {bool showSeconds = false}) {
  final totalMinutes = duration.inMinutes;
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60);

  if (showSeconds) {
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
  if (hours == 0) return '$minutes dk';
  if (minutes == 0) return '$hours sa';
  return '$hours sa $minutes dk';
}

String formatClock(DateTime value) {
  return '${value.hour.toString().padLeft(2, '0')}:'
      '${value.minute.toString().padLeft(2, '0')}';
}
