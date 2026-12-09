class Book {
  final int id;
  final String title;
  final String author;
  final bool isRead;
  final double latitude;
  final double longitude;
  final int userId;

  Book({
    required this.id,
    required this.title,
    required this.author,
    this.isRead = false,
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.userId = 345,
  });

  String get titleDisplay {
    if (title.isEmpty) return 'Judul Buku';
    return title.split(' ').map((word) {
      if (word.isEmpty) return '';
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    int parsedId = 0;
    if (json['id'] is int) {
      parsedId = json['id'];
    } else if (json['id'] != null) {
      parsedId = int.tryParse(json['id'].toString()) ?? 0;
    }

    int parsedUserId = 345;
    if (json['userId'] is int) {
      parsedUserId = json['userId'];
    } else if (json['userId'] != null) {
      parsedUserId = int.tryParse(json['userId'].toString()) ?? 345;
    }

    String defaultAuthor = 'Penulis Demo $parsedUserId';
    String parsedAuthor = json['author']?.toString() ?? defaultAuthor;
    if (parsedAuthor.trim().isEmpty) {
      parsedAuthor = defaultAuthor;
    }

    bool parsedIsRead = false;
    if (json['isRead'] is bool) {
      parsedIsRead = json['isRead'];
    } else if (json['isRead'] != null) {
      parsedIsRead = json['isRead'].toString().toLowerCase() == 'true';
    }

    double parsedLat = 0.0;
    if (json['latitude'] is num) {
      parsedLat = (json['latitude'] as num).toDouble();
    } else if (json['latitude'] != null) {
      parsedLat = double.tryParse(json['latitude'].toString()) ?? 0.0;
    }

    double parsedLong = 0.0;
    if (json['longitude'] is num) {
      parsedLong = (json['longitude'] as num).toDouble();
    } else if (json['longitude'] != null) {
      parsedLong = double.tryParse(json['longitude'].toString()) ?? 0.0;
    }

    return Book(
      id: parsedId,
      title: json['title']?.toString() ?? '',
      author: parsedAuthor,
      isRead: parsedIsRead,
      latitude: parsedLat,
      longitude: parsedLong,
      userId: parsedUserId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isRead': isRead,
      'latitude': latitude,
      'longitude': longitude,
      'userId': userId,
    };
  }

  Book copyWith({
    int? id,
    String? title,
    String? author,
    bool? isRead,
    double? latitude,
    double? longitude,
    int? userId,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      isRead: isRead ?? this.isRead,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      userId: userId ?? this.userId,
    );
  }
}
