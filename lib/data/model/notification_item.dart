enum NotificationType { promotion, order }

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime time;
  final NotificationType type;
  final String? imageUrl;
  bool isRead;
  bool isPinned;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    this.imageUrl,
    this.isRead = false,
    this.isPinned = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'message': message,
    'time': time.toIso8601String(),
    'type': type.name,
    'imageUrl': imageUrl,
    'isRead': isRead,
    'isPinned': isPinned,
  };

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'],
      title: json['title'],
      message: json['message'],
      time: DateTime.parse(json['time']),
      type: NotificationType.values.firstWhere((e) => e.name == json['type']),
      imageUrl: json['imageUrl'],
      isRead: json['isRead'] ?? false,
      isPinned: json['isPinned'] ?? false,
    );
  }
}
