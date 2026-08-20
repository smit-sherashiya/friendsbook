import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../database/database_helper.dart';
import '../models/friend.dart';
import '../utils/session_manager.dart';
import 'add_friend_screen.dart';
import 'edit_friend_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController =
  TextEditingController();

  List<Friend> friendList = [];
  List<Friend> filteredFriendList = [];

  bool isLoading = true;

  bool showCloseFriendsOnly = false;

  @override
  void initState() {
    super.initState();

    searchController.addListener(searchFriends);

    loadFriends();
  }

  @override
  void dispose() {
    searchController.removeListener(searchFriends);
    searchController.dispose();

    super.dispose();
  }

  // ============================================================
  // LOAD FRIENDS
  // ============================================================

  Future<void> loadFriends() async {
    try {
      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }

      final int? userId =
      await SessionManager.getUserId();

      if (userId == null) {
        if (!mounted) return;

        setState(() {
          friendList = [];
          filteredFriendList = [];
          isLoading = false;
        });

        return;
      }

      final friends =
      await DatabaseHelper.instance.getAllFriends(userId);

      if (!mounted) return;

      setState(() {
        friendList = friends;
        filteredFriendList = friends;
        isLoading = false;
      });

      searchFriends();
    } catch (e) {
      debugPrint("ERROR LOADING FRIENDS: $e");

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error loading friends: $e"),
        ),
      );
    }
  }

  // ============================================================
  // SEARCH
  // ============================================================

  void searchFriends() {
    final query = searchController.text.trim().toLowerCase();

    if (!mounted) return;

    setState(() {
      filteredFriendList = friendList.where((friend) {
        // Close friend filter
        if (showCloseFriendsOnly && !friend.CloseFriend) {
          return false;
        }

        // If search is empty, keep the friend
        if (query.isEmpty) {
          return true;
        }

        // Search filter
        return friend.fullName.toLowerCase().contains(query) ||
            friend.city.toLowerCase().contains(query) ||
            friend.mobile.toLowerCase().contains(query) ||
            friend.email.toLowerCase().contains(query);
      }).toList();
    });
  }

  Future<void> toggleCloseFriend(Friend friend) async {
    try {
      friend.CloseFriend = !friend.CloseFriend;

      await DatabaseHelper.instance.updateFriend(friend);

      searchFriends();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            friend.CloseFriend
                ? "${friend.fullName} added to close friends"
                : "${friend.fullName} removed from close friends",
          ),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      debugPrint("ERROR UPDATING CLOSE FRIEND: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Could not update close friend"),
        ),
      );
    }
  }

  // ============================================================
  // ADD FRIEND
  // ============================================================

  Future<void> openAddFriend() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddFriendScreen(),
      ),
    );

    if (result == true) {
      await loadFriends();
    }
  }

  // ============================================================
  // EDIT FRIEND
  // ============================================================

  Future<void> openEditFriend(Friend friend) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditFriendScreen(
          friend: friend,
        ),
      ),
    );

    if (result == true) {
      await loadFriends();
    }
  }

  // ============================================================
  // DELETE FRIEND
  // ============================================================

  Future<void> deleteFriend(int id) async {
    final shouldDelete =
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Friend"),
          content: const Text(
            "Are you sure you want to delete this friend?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    try {
      await DatabaseHelper.instance.deleteFriend(id);

      await loadFriends();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Friend deleted successfully"),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error deleting friend: $e"),
        ),
      );
    }
  }

  // ============================================================
  // OPEN SOCIAL LINK
  // ============================================================

  Future<void> openSocialLink(String url) async {
    String link = url.trim();

    if (link.isEmpty) {
      return;
    }

    if (!link.startsWith("http://") &&
        !link.startsWith("https://")) {
      link = "https://$link";
    }

    final uri = Uri.tryParse(link);

    if (uri == null) {
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Could not open this link"),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Could not open this link"),
        ),
      );
    }
  }

  // ============================================================
  // SOCIAL BUTTON
  // ============================================================

  Widget socialButton({
    required String? url,
    required IconData icon,
    required String tooltip,
  }) {
    if (url == null || url.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return IconButton(
      tooltip: tooltip,
      onPressed: () {
        openSocialLink(url);
      },
      icon: Icon(icon),
    );
  }

  // ============================================================
  // FRIEND CARD
  // ============================================================

  Widget buildFriendCard(Friend friend) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ======================================================
            // HEADER
            // ======================================================

            Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  child: Text(
                    friend.fullName.isNotEmpty
                        ? friend.fullName[0].toUpperCase()
                        : "?",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    friend.fullName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                IconButton(
                  tooltip: friend.CloseFriend
                      ? "Remove from close friends"
                      : "Add to close friends",
                  onPressed: () {
                    toggleCloseFriend(friend);
                  },
                  icon: Icon(
                    friend.CloseFriend
                        ? Icons.star
                        : Icons.star_border,
                    size: 30,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            const Divider(),

            const SizedBox(height: 8),

            // ======================================================
            // INFORMATION
            // ======================================================

            _infoRow(
              Icons.person_outline,
              friend.gender,
            ),

            _infoRow(
              Icons.cake_outlined,
              "${friend.age} years",
            ),

            _infoRow(
              Icons.location_on_outlined,
              friend.city,
            ),

            _infoRow(
              Icons.favorite_border,
              friend.maritalStatus,
            ),

            _infoRow(
              Icons.phone_outlined,
              friend.mobile,
            ),

            _infoRow(
              Icons.email_outlined,
              friend.email,
            ),

            const SizedBox(height: 12),

            const Divider(),

            // ======================================================
            // SOCIAL MEDIA
            // ======================================================

            if ((friend.instagram ?? '').trim().isNotEmpty ||
                (friend.facebook ?? '').trim().isNotEmpty ||
                (friend.linkedin ?? '').trim().isNotEmpty ||
                (friend.twitter ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 5),

              const Text(
                "Social Media",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              Row(
                children: [
                  socialButton(
                    url: friend.instagram,
                    icon: Icons.camera_alt,
                    tooltip: "Instagram",
                  ),

                  socialButton(
                    url: friend.facebook,
                    icon: Icons.facebook,
                    tooltip: "Facebook",
                  ),

                  socialButton(
                    url: friend.linkedin,
                    icon: Icons.work,
                    tooltip: "LinkedIn",
                  ),

                  socialButton(
                    url: friend.twitter,
                    icon: Icons.alternate_email,
                    tooltip: "X / Twitter",
                  ),
                ],
              ),
            ],

            const SizedBox(height: 8),

            // ======================================================
            // ACTION BUTTONS
            // ======================================================

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    openEditFriend(friend);
                  },
                  icon: const Icon(
                    Icons.edit_outlined,
                  ),
                  label: const Text("Edit"),
                ),

                const SizedBox(width: 8),

                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (friend.id != null) {
                      deleteFriend(friend.id!);
                    }
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                  ),
                  label: const Text("Delete"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
      IconData icon,
      String text,
      ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 8,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Friendbook"),
        centerTitle: true,
      ),

      body: Column(
        children: [
          // ======================================================
          // SEARCH
          // ======================================================

          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: "Search Friend",
                hintText: "Name, city, mobile or email",
                prefixIcon: const Icon(Icons.search),
                suffixIcon:
                searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                  },
                )
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  showCloseFriendsOnly = !showCloseFriendsOnly;
                });

                searchFriends();
              },
              icon: Icon(
                showCloseFriendsOnly
                    ? Icons.star
                    : Icons.star_border,
              ),
              label: Text(
                showCloseFriendsOnly
                    ? "Showing Close Friends"
                    : "Show Close Friends",
              ),
            ),
          ),

          // ======================================================
          // FRIEND LIST
          // ======================================================

          Expanded(
            child: isLoading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : filteredFriendList.isEmpty
                ? RefreshIndicator(
              onRefresh: loadFriends,
              child: ListView(
                physics:
                const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 180),
                  Center(
                    child: Text(
                      "No friends found",
                      style: TextStyle(
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            )
                : RefreshIndicator(
              onRefresh: loadFriends,
              child: ListView.builder(
                physics:
                const AlwaysScrollableScrollPhysics(),
                padding:
                const EdgeInsets.only(
                  top: 4,
                  bottom: 110,
                ),
                itemCount:
                filteredFriendList.length,
                itemBuilder:
                    (context, index) {
                  return buildFriendCard(
                    filteredFriendList[index],
                  );
                },
              ),
            ),
          ),
        ],
      ),

      // ==========================================================
      // ADD FRIEND
      // ==========================================================

      floatingActionButton:
      FloatingActionButton.extended(
        onPressed: openAddFriend,
        icon: const Icon(Icons.person_add),
        label: const Text("Add Friend"),
      ),
    );
  }
}