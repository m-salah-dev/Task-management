class UserItem {
  final int id;
  final String name;
  final String email;
  final String city;
  final String phone;
  final String website;
  final bool isLocal;

  UserItem({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
    required this.phone,
    required this.website,
    this.isLocal = false,
  });

  factory UserItem.fromJson(Map<String, dynamic> json) {
    return UserItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      email: json['email'] ?? 'No Email',
      city: json['address']?['city'] ?? 'No City',
      phone: json['phone'] ?? 'No Phone',
      website: json['website'] ?? 'No Website',
      isLocal: json['isLocal'] ?? false,
    );
  }
}

class TaskItem {
  final String title;
  bool done;
  final int userId;
  final String userName;

  TaskItem({
    required this.title,
    this.done = false,
    required this.userId,
    required this.userName,
  });
}
