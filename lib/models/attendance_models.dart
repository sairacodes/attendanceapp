class AttendanceRecord {
  final String id;
  final String studentName;
  final String className;
  final String date;
  final String status;
  final String teacherId;
  final int timestamp;
  final String? notes;

  AttendanceRecord({
    required this.id,
    required this.studentName,
    required this.className,
    required this.date,
    required this.status,
    required this.teacherId,
    required this.timestamp,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'studentName': studentName,
      'className': className,
      'date': date,
      'status': status,
      'teacherId': teacherId,
      'timestamp': timestamp,
      'notes': notes,
    };
  }

  factory AttendanceRecord.fromJson(String id, Map<dynamic, dynamic> json) {
    return AttendanceRecord(
      id: id,
      studentName: json['studentName'] ?? '',
      className: json['className'] ?? '',
      date: json['date'] ?? '',
      status: json['status'] ?? 'absent',
      teacherId: json['teacherId'] ?? '',
      timestamp: json['timestamp'] ?? 0,
      notes: json['notes'],
    );
  }

  AttendanceRecord copyWith({
    String? id,
    String? studentName,
    String? className,
    String? date,
    String? status,
    String? teacherId,
    int? timestamp,
    String? notes,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      studentName: studentName ?? this.studentName,
      className: className ?? this.className,
      date: date ?? this.date,
      status: status ?? this.status,
      teacherId: teacherId ?? this.teacherId,
      timestamp: timestamp ?? this.timestamp,
      notes: notes ?? this.notes,
    );
  }
}
