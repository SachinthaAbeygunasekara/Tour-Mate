class Weather {
  final String location;
  final double tempC;
  final String condition;
  final String iconUrl;
  final bool isDay;
  final DateTime lastUpdated;

  Weather({
    required this.location,
    required this.tempC,
    required this.condition,
    required this.iconUrl,
    required this.isDay,
    required this.lastUpdated,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final location = (json['location']?['name'] ?? '') as String;
    final current = json['current'] ?? {};
    final tempC = (current['temp_c'] is num) ? (current['temp_c'] as num).toDouble() : 0.0;
    final condition = (current['condition']?['text'] ?? '') as String;
    var icon = (current['condition']?['icon'] ?? '') as String;
    if (icon.startsWith('//')) {
      icon = 'https:$icon';
    } else if (icon.startsWith('/')) {
      icon = 'https:$icon';
    }
    final isDay = (current['is_day'] is int) ? (current['is_day'] as int) == 1 : true;
    DateTime lastUpdated;
    try {
      lastUpdated = DateTime.parse((current['last_updated'] ?? DateTime.now().toIso8601String()) as String);
    } catch (_) {
      lastUpdated = DateTime.now();
    }

    return Weather(
      location: location,
      tempC: tempC,
      condition: condition,
      iconUrl: icon,
      isDay: isDay,
      lastUpdated: lastUpdated,
    );
  }
}
