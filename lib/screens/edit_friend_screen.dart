import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/friend.dart';

class EditFriendScreen extends StatefulWidget {
  final Friend friend;

  const EditFriendScreen({
    super.key,
    required this.friend,
  });

  @override
  State<EditFriendScreen> createState() => _EditFriendScreenState();
}

class _EditFriendScreenState extends State<EditFriendScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController fullNameController;
  late TextEditingController ageController;
  late TextEditingController cityController;
  late TextEditingController mobileController;
  late TextEditingController emailController;

  late String gender;
  late String maritalStatus;

  @override
  void initState() {
    super.initState();

    fullNameController =
        TextEditingController(text: widget.friend.fullName);

    ageController =
        TextEditingController(text: widget.friend.age.toString());

    cityController =
        TextEditingController(text: widget.friend.city);

    mobileController =
        TextEditingController(text: widget.friend.mobile);

    emailController =
        TextEditingController(text: widget.friend.email);

    gender = widget.friend.gender;
    maritalStatus = widget.friend.maritalStatus;
  }

  @override
  void dispose() {
    fullNameController.dispose();
    ageController.dispose();
    cityController.dispose();
    mobileController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> updateFriend() async {
    if (_formKey.currentState!.validate()) {
      Friend updatedFriend = Friend(
        id: widget.friend.id,
        fullName: fullNameController.text.trim(),
        gender: gender,
        age: int.parse(ageController.text),
        city: cityController.text.trim(),
        maritalStatus: maritalStatus,
        mobile: mobileController.text.trim(),
        email: emailController.text.trim(),
      );

      await DatabaseHelper.instance.updateFriend(updatedFriend);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Friend Updated Successfully"),
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Friend"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              TextFormField(
                controller: fullNameController,
                decoration: const InputDecoration(
                  labelText: "Full Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter Full Name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              RadioListTile(
                title: const Text("Male"),
                value: "Male",
                groupValue: gender,
                onChanged: (value) {
                  setState(() {
                    gender = value!;
                  });
                },
              ),

              RadioListTile(
                title: const Text("Female"),
                value: "Female",
                groupValue: gender,
                onChanged: (value) {
                  setState(() {
                    gender = value!;
                  });
                },
              ),

              RadioListTile(
                title: const Text("Other"),
                value: "Other",
                groupValue: gender,
                onChanged: (value) {
                  setState(() {
                    gender = value!;
                  });
                },
              ),

              TextFormField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Age",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: cityController,
                decoration: const InputDecoration(
                  labelText: "City",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: maritalStatus,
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
                  setState(() {
                    maritalStatus = value!;
                  });
                },
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: mobileController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Mobile",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: updateFriend,
                  child: const Text(
                    "UPDATE FRIEND",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}