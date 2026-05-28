import 'package:flutter/material.dart';
import '../models/medicine_model.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final nameController = TextEditingController();
  final dosageController = TextEditingController();
  final notesController = TextEditingController();

  TimeOfDay? selectedTime;
  String selectedCategory = "Tablet";

  void pickTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  Future<void> saveMedicine() async {
    if (nameController.text.trim().isEmpty ||
        dosageController.text.trim().isEmpty ||
        selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill medicine name, dosage and time"),
        ),
      );
      return;
    }

    final medicine = Medicine(
      id: '',
      name: nameController.text.trim(),
      dosage: dosageController.text.trim(),
      time: selectedTime!.format(context),
      notes: notesController.text.trim(),
      category: selectedCategory,
      status: 'Upcoming',
    );

    await FirestoreService().addMedicine(medicine);

    await NotificationService.showNotification(
      title: "Medicine Reminder",
      body: "Time to take ${medicine.name} - ${medicine.dosage}",
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Medicine reminder added successfully")),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: const Text("Add Medicine"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 5,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const Icon(
                  Icons.medication_liquid,
                  size: 70,
                  color: Colors.teal,
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: "Medicine Name",
                    prefixIcon: Icon(Icons.medication),
                  ),
                ),

                TextField(
                  controller: dosageController,
                  decoration: const InputDecoration(
                    labelText: "Dosage",
                    prefixIcon: Icon(Icons.science),
                  ),
                ),

                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: "Medicine Category",
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: const [
                    DropdownMenuItem(value: "Tablet", child: Text("Tablet")),
                    DropdownMenuItem(value: "Capsule", child: Text("Capsule")),
                    DropdownMenuItem(value: "Syrup", child: Text("Syrup")),
                    DropdownMenuItem(
                      value: "Injection",
                      child: Text("Injection"),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
                    });
                  },
                ),

                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: "Notes",
                    prefixIcon: Icon(Icons.note),
                  ),
                ),

                const SizedBox(height: 20),

                ElevatedButton.icon(
                  onPressed: pickTime,
                  icon: const Icon(Icons.access_time),
                  label: Text(
                    selectedTime == null
                        ? "Select Reminder Time"
                        : "Selected Time: ${selectedTime!.format(context)}",
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: saveMedicine,
                    icon: const Icon(Icons.save),
                    label: const Text("Save Reminder"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
