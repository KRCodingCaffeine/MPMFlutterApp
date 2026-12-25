class NotificationDataModel {
  final int? id;
  final String title;
  final String body;
  final String image;
  final String timestamp;
  bool isRead;
  final String? type;
  final String? actionUrl;
  final String? serverId; // To track server notification ID
  final String? eventOfferId; // To link notifications to events/offers
  final String? relatedEndDate; // Event/trip last date used to drop past unread
  final String? memberId; // Owner of this local notification row

  NotificationDataModel({
    this.id,
    required this.title,
    required this.body,
    required this.image,
    required this.timestamp,
    this.isRead = false,
    this.type,
    this.actionUrl,
    this.serverId,
    this.eventOfferId,
    this.relatedEndDate,
    this.memberId,
  });

  NotificationDataModel copyWith({
    int? id,
    String? title,
    String? body,
    String? image,
    String? timestamp,
    bool? isRead,
    String? type,
    String? actionUrl,
    String? serverId,
    String? eventOfferId,
    String? relatedEndDate,
    String? memberId,
  }) {
    return NotificationDataModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      image: image ?? this.image,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      actionUrl: actionUrl ?? this.actionUrl,
      serverId: serverId ?? this.serverId,
      eventOfferId: eventOfferId ?? this.eventOfferId,
      relatedEndDate: relatedEndDate ?? this.relatedEndDate,
      memberId: memberId ?? this.memberId,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'body': body,
      'image': image,
      'timestamp': timestamp,
      'isRead': isRead ? 1 : 0,
      'type': type,
      'actionUrl': actionUrl,
      'serverId': serverId,
      'eventOfferId': eventOfferId,
      'relatedEndDate': relatedEndDate,
      'memberId': memberId,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  factory NotificationDataModel.fromMap(Map<String, dynamic> map) {
    return NotificationDataModel(
      id: map['id'],
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      image: map['image'] ?? '',
      timestamp: map['timestamp'] ?? '',
      isRead: map['isRead'] == 1,
      type: map['type'],
      actionUrl: map['actionUrl'],
      serverId: map['serverId'],
      eventOfferId: map['eventOfferId'],
      relatedEndDate: map['relatedEndDate'],
      memberId: map['memberId']?.toString(),
    );
  }
}
