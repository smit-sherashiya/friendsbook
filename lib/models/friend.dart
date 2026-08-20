class Friend {
  int? id;
  int userId;

  String fullName;
  String gender;
  int age;
  String city;
  String maritalStatus;
  String mobile;
  String email;

  bool CloseFriend;

  // Social media
  String? instagram;
  String? facebook;
  String? linkedin;
  String? twitter;

  Friend({
    this.id,
    required this.userId,
    required this.fullName,
    required this.gender,
    required this.age,
    required this.city,
    required this.maritalStatus,
    required this.mobile,
    required this.email,
    this.CloseFriend = false,
    this.instagram,
    this.facebook,
    this.linkedin,
    this.twitter,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'full_name': fullName,
      'gender': gender,
      'age': age,
      'city': city,
      'marital_status': maritalStatus,
      'mobile': mobile,
      'email': email,

      // Social media
      'instagram': instagram,
      'facebook': facebook,
      'linkedin': linkedin,
      'twitter': twitter,
    };
  }

  factory Friend.fromMap(Map<String, dynamic> map) {
    return Friend(
      id: map['id'],
      userId: map['user_id'],
      fullName: map['full_name'],
      gender: map['gender'],
      age: map['age'],
      city: map['city'],
      maritalStatus: map['marital_status'],
      mobile: map['mobile'],
      email: map['email'],

      CloseFriend: map['is_close_friend'] == 1,

      // Social media
      instagram: map['instagram'],
      facebook: map['facebook'],
      linkedin: map['linkedin'],
      twitter: map['twitter'],
    );
  }
}