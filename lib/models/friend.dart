class Friend {
  int? id;
  String fullName;
  String gender;
  int age;
  String city;
  String maritalStatus;
  String mobile;
  String email;

  Friend({
    this.id,
    required this.fullName,
    required this.gender,
    required this.age,
    required this.city,
    required this.maritalStatus,
    required this.mobile,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'gender': gender,
      'age': age,
      'city': city,
      'marital_status': maritalStatus,
      'mobile': mobile,
      'email': email,
    };
  }

  factory Friend.fromMap(Map<String, dynamic> map) {
    return Friend(
      id: map['id'],
      fullName: map['full_name'],
      gender: map['gender'],
      age: map['age'],
      city: map['city'],
      maritalStatus: map['marital_status'],
      mobile: map['mobile'],
      email: map['email'],
    );
  }
}