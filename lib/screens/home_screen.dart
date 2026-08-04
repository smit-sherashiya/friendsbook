import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/friend.dart';
import 'add_friend_screen.dart';
import 'edit_friend_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  List<Friend> friendList = [];

  @override
  void initState() {
    super.initState();
    loadFriends();
  }

  Future<void> loadFriends() async {

    friendList = await DatabaseHelper.instance.getAllFriends();

    setState(() {});
  }

  Future<void> deleteFriend(int id) async {

    await DatabaseHelper.instance.deleteFriend(id);

    loadFriends();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Friends Book"),
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {

          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddFriendScreen(),
            ),
          );

          loadFriends();
        },
      ),

      body: friendList.isEmpty
          ? const Center(
        child: Text(
          "No Friends Found",
          style: TextStyle(fontSize: 20),
        ),
      )
          : ListView.builder(

        itemCount: friendList.length,

        itemBuilder: (context, index) {

          Friend friend = friendList[index];

          return Card(

            margin: const EdgeInsets.all(10),

            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    friend.fullName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text("City : ${friend.city}"),
                  Text("Mobile : ${friend.mobile}"),
                  Text("Email : ${friend.email}"),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [

                      ElevatedButton.icon(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditFriendScreen(friend: friend),
                            ),
                          );

                          loadFriends();
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text("Edit"),
                      ),

                      const SizedBox(width: 10),

                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        onPressed: () {
                          deleteFriend(friend.id!);
                        },
                        icon: const Icon(Icons.delete),
                        label: const Text("Delete"),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          );

        },
      ),
    );
  }
}