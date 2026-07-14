class AppSettings {
  String theme; // 'dark' | 'light'
  double rate; // rupees per unit(kWh)
  double capacity; // battery capacity in kWh, 0 = disabled
  String lang; // 'en' | 'te' | 'hi'

  AppSettings({
    this.theme = 'dark',
    this.rate = 8.75,
    this.capacity = 0,
    this.lang = 'en',
  });

  Map<String, dynamic> toJson() => {
        'theme': theme,
        'rate': rate,
        'capacity': capacity,
        'lang': lang,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      theme: json['theme'] as String? ?? 'dark',
      rate: (json['rate'] as num?)?.toDouble() ?? 8.75,
      capacity: (json['capacity'] as num?)?.toDouble() ?? 0,
      lang: json['lang'] as String? ?? 'en',
    );
  }
}
