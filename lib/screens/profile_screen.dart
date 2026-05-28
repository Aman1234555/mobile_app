import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nameController = TextEditingController(text: "Student User");
  final ageController = TextEditingController(text: "22");
  final conditionController = TextEditingController(text: "No major condition");
  final emergencyController = TextEditingController(text: "+61 567 890 1234");

  bool notificationsEnabled = true;
  bool darkMode = false;

  void showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Edit Profile"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Full Name"),
                ),
                TextField(
                  controller: ageController,
                  decoration: const InputDecoration(labelText: "Age"),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: conditionController,
                  decoration: const InputDecoration(
                    labelText: "Medical Condition",
                  ),
                ),
                TextField(
                  controller: emergencyController,
                  decoration: const InputDecoration(
                    labelText: "Emergency Contact",
                  ),
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {});
                Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Widget profileInfoCard() {
    final user = FirebaseAuth.instance.currentUser;

    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 45,
              backgroundColor: Colors.teal,
              child: Icon(Icons.person, size: 55, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              nameController.text,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              user?.email ?? "No email found",
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 15),
            ElevatedButton.icon(
              onPressed: showEditProfileDialog,
              icon: const Icon(Icons.edit),
              label: const Text("Edit Profile"),
            ),
          ],
        ),
      ),
    );
  }

  Widget healthInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const ListTile(
              leading: Icon(Icons.health_and_safety, color: Colors.teal),
              title: Text(
                "Health Information",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.cake, color: Colors.orange),
              title: const Text("Age"),
              subtitle: Text(ageController.text),
            ),
            ListTile(
              leading: const Icon(Icons.medical_information, color: Colors.red),
              title: const Text("Medical Condition"),
              subtitle: Text(conditionController.text),
            ),
            ListTile(
              leading: const Icon(Icons.phone, color: Colors.green),
              title: const Text("Emergency Contact"),
              subtitle: Text(emergencyController.text),
            ),
          ],
        ),
      ),
    );
  }

  Widget settingsCard(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          const ListTile(
            leading: Icon(Icons.settings, color: Colors.teal),
            title: Text(
              "Settings",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications, color: Colors.orange),
            title: const Text("Medicine Notifications"),
            subtitle: const Text("Enable reminder alerts"),
            value: notificationsEnabled,
            onChanged: (value) {
              setState(() {
                notificationsEnabled = value;
              });
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode, color: Colors.blueGrey),
            title: const Text("Dark Mode"),
            subtitle: const Text("UI preference demo"),
            value: darkMode,
            onChanged: (value) {
              setState(() {
                darkMode = value;
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip, color: Colors.purple),
            title: const Text("Privacy & Data"),
            subtitle: const Text(
              "Your medicine data is stored user-wise in Firebase",
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Firebase security rules protect user-specific data",
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget logoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.all(14),
        ),
        onPressed: () async {
          await AuthService().logout();

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        },
        icon: const Icon(Icons.logout),
        label: const Text("Logout"),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    conditionController.dispose();
    emergencyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkMode ? Colors.grey.shade900 : Colors.teal.shade50,
      appBar: AppBar(
        title: const Text("Profile & Settings"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            profileInfoCard(),
            const SizedBox(height: 14),
            healthInfoCard(),
            const SizedBox(height: 14),
            settingsCard(context),
            const SizedBox(height: 20),
            logoutButton(context),
          ],
        ),
      ),
    );
  }
}
