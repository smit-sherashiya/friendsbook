import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/friend.dart';
import '../utils/session_manager.dart';

class AddFriendScreen extends StatefulWidget {
  const AddFriendScreen({super.key});

  @override
  State<AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends State<AddFriendScreen> {
  final _formKey = GlobalKey<FormState>();

  final fullNameController = TextEditingController();
  final ageController = TextEditingController();
  final cityController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();

  final instagramController = TextEditingController();
  final facebookController = TextEditingController();
  final linkedinController = TextEditingController();
  final twitterController = TextEditingController();

  String gender = "Male";
  String maritalStatus = "Single";

  @override
  void dispose() {
    fullNameController.dispose();
    ageController.dispose();
    cityController.dispose();
    mobileController.dispose();
    emailController.dispose();

    instagramController.dispose();
    facebookController.dispose();
    linkedinController.dispose();
    twitterController.dispose();

    super.dispose();
  }

  Future<void> saveFriend() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final int? userId = await SessionManager.getUserId();

    if (userId == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("User is not logged in"),
        ),
      );

      return;
    }

    try {
      final friend = Friend(
        userId: userId,
        fullName: fullNameController.text.trim(),
        gender: gender,
        age: int.parse(ageController.text.trim()),
        city: cityController.text.trim(),
        maritalStatus: maritalStatus,
        mobile: mobileController.text.trim(),
        email: emailController.text.trim(),
        instagram: instagramController.text.trim(),
        facebook: facebookController.text.trim(),
        linkedin: linkedinController.text.trim(),
        twitter: twitterController.text.trim(),
      );

      await DatabaseHelper.instance.insertFriend(friend);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Friend Added Successfully"),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
        ),
      );
    }
  }

  Widget socialField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Friend"),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              16,
              16,
              16,
              120,
            ),
            children: [
              // FULL NAME
              TextFormField(
                controller: fullNameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: "Full Name",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter Full Name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              // GENDER
              const Text(
                "Gender",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              RadioListTile<String>(
                title: const Text("Male"),
                value: "Male",
                groupValue: gender,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    gender = value;
                  });
                },
              ),

              RadioListTile<String>(
                title: const Text("Female"),
                value: "Female",
                groupValue: gender,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    gender = value;
                  });
                },
              ),

              RadioListTile<String>(
                title: const Text("Other"),
                value: "Other",
                groupValue: gender,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    gender = value;
                  });
                },
              ),

              const SizedBox(height: 10),

              // AGE
              TextFormField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Age",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.cake),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter Age";
                  }

                  final age = int.tryParse(value.trim());

                  if (age == null) {
                    return "Enter valid age";
                  }

                  if (age < 1 || age > 120) {
                    return "Enter age between 1 and 120";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),

              // CITY
              TextFormField(
                controller: cityController,
                decoration: const InputDecoration(
                  labelText: "City",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_city),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter City";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),

              // MARITAL STATUS
              DropdownButtonFormField<String>(
                initialValue: maritalStatus,
                decoration: const InputDecoration(
                  labelText: "Marital Status",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: "Single",
                    child: Text("Single"),
                  ),
                  DropdownMenuItem(
                    value: "Married",
                    child: Text("Married"),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    maritalStatus = value;
                  });
                },
              ),

              const SizedBox(height: 15),

              // MOBILE
              TextFormField(
                controller: mobileController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: "Mobile",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                  counterText: "",
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter Mobile Number";
                  }

                  final mobile = value.trim();

                  if (mobile.length != 10) {
                    return "Mobile Number must be 10 digits";
                  }

                  if (!RegExp(r'^[0-9]+$').hasMatch(mobile)) {
                    return "Enter valid Mobile Number";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),

              // EMAIL
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter Email";
                  }

                  if (!RegExp(
                    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                  ).hasMatch(value.trim())) {
                    return "Enter valid email";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 25),

              const Text(
                "Social Media",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              socialField(
                controller: instagramController,
                label: "Instagram",
                hint: "Instagram profile link",
                icon: Icons.camera_alt,
              ),

              const SizedBox(height: 15),

              socialField(
                controller: facebookController,
                label: "Facebook",
                hint: "Facebook profile link",
                icon: Icons.facebook,
              ),

              const SizedBox(height: 15),

              socialField(
                controller: linkedinController,
                label: "LinkedIn",
                hint: "LinkedIn profile link",
                icon: Icons.work,
              ),

              const SizedBox(height: 15),

              socialField(
                controller: twitterController,
                label: "X / Twitter",
                hint: "X profile link",
                icon: Icons.alternate_email,
              ),
            ],
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: saveFriend,
        icon: const Icon(Icons.save),
        label: const Text("SAVE FRIEND"),
      ),

      floatingActionButtonLocation:
      FloatingActionButtonLocation.centerFloat,
    );
  }
}