class WheelOption {
  final String id;
  String name;

  WheelOption({required this.id, required this.name});

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory WheelOption.fromJson(Map<String, dynamic> json) =>
      WheelOption(id: json['id'] as String, name: json['name'] as String);

  static List<WheelOption> defaultOptions() {
    return [
      WheelOption(id: '1', name: 'مطعم'),
      WheelOption(id: '2', name: 'بيتزا'),
      WheelOption(id: '3', name: 'برجر'),
      WheelOption(id: '4', name: 'شاورما'),
      WheelOption(id: '5', name: 'سوشي'),
      WheelOption(id: '6', name: 'فلافل'),
    ];
  }

  static List<WheelOption> friendsPreset() {
    return [
      WheelOption(id: 'f1', name: 'أحمد'),
      WheelOption(id: 'f2', name: 'محمد'),
      WheelOption(id: 'f3', name: 'علي'),
      WheelOption(id: 'f4', name: 'حسن'),
      WheelOption(id: 'f5', name: 'سارة'),
      WheelOption(id: 'f6', name: 'نور'),
    ];
  }

  static List<WheelOption> gamesPreset() {
    return [
      WheelOption(id: 'g1', name: 'ببجي'),
      WheelOption(id: 'g2', name: 'فيفا'),
      WheelOption(id: 'g3', name: 'كول أوف ديوتي'),
      WheelOption(id: 'g4', name: 'فورتنايت'),
      WheelOption(id: 'g5', name: 'ماينكرافت'),
      WheelOption(id: 'g6', name: 'ليق اوف ليجندز'),
    ];
  }

  static List<WheelOption> activitiesPreset() {
    return [
      WheelOption(id: 'a1', name: 'قراءة'),
      WheelOption(id: 'a2', name: 'رياضة'),
      WheelOption(id: 'a3', name: 'مشاهدة فيلم'),
      WheelOption(id: 'a4', name: 'طبخ'),
      WheelOption(id: 'a5', name: 'نوم'),
      WheelOption(id: 'a6', name: 'خروج'),
    ];
  }
}