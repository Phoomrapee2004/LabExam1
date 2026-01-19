// Model: Routine
class Routine {
  final String id;
  String title;
  String description;
  int durationMinutes;
  String priority; 
  DateTime time; 

  Routine({
    required this.id,
    required this.title,
    required this.description,
    required this.durationMinutes,
    required this.priority,
    required this.time,
  });

  Routine copyWith({ // AI-ASSISTED : เรื่องการออกแบบโค้ด
    String? id,
    String? title,
    String? description,
    int? durationMinutes,
    String? priority,
    DateTime? time,
  }) {
    return Routine(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      priority: priority ?? this.priority,
      time: time ?? this.time,
    );
  }
}