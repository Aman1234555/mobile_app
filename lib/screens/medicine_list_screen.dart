import 'package:flutter/material.dart';
import '../models/medicine_model.dart';
import '../services/firestore_service.dart';
import 'add_medicine_screen.dart';

class MedicineListScreen extends StatefulWidget {
  const MedicineListScreen({super.key});

  @override
  State<MedicineListScreen> createState() => _MedicineListScreenState();
}

class _MedicineListScreenState extends State<MedicineListScreen> {
  String searchText = "";

  // Gives colour according to medicine status
  Color getStatusColor(String status) {
    if (status == "Taken") return Colors.green;
    if (status == "Missed") return Colors.red;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    final service = FirestoreService();

    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: const Text("Medicine List"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMedicineScreen()),
          );
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search medicine...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Medicine>>(
              stream: service.getMedicines(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final medicines = snapshot.data!
                    .where((med) => med.name.toLowerCase().contains(searchText))
                    .toList();

                if (medicines.isEmpty) {
                  return const Center(child: Text("No medicine found"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: medicines.length,
                  itemBuilder: (context, index) {
                    final med = medicines[index];

                    return Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: getStatusColor(med.status),
                          child: const Icon(
                            Icons.medication,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          med.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            "Dosage: ${med.dosage}\n"
                            "Time: ${med.time}\n"
                            "Category: ${med.category}\n"
                            "Notes: ${med.notes}\n"
                            "Status: ${med.status}",
                          ),
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == "delete") {
                              service.deleteMedicine(med.id);
                            } else {
                              service.updateMedicineStatus(med.id, value);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: "Taken",
                              child: Text("Mark as Taken"),
                            ),
                            PopupMenuItem(
                              value: "Missed",
                              child: Text("Mark as Missed"),
                            ),
                            PopupMenuItem(
                              value: "Upcoming",
                              child: Text("Mark as Upcoming"),
                            ),
                            PopupMenuItem(
                              value: "delete",
                              child: Text("Delete"),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
