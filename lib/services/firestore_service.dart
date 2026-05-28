import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/medicine_model.dart';

class FirestoreService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  // ADD MEDICINE
  Future<void> addMedicine(Medicine medicine) async {
    await _db
        .child('users')
        .child(uid)
        .child('medicines')
        .push()
        .set(medicine.toMap());
  }

  // GET ALL MEDICINES
  Stream<List<Medicine>> getMedicines() {
    return _db.child('users').child(uid).child('medicines').onValue.map((
      event,
    ) {
      final data = event.snapshot.value;

      if (data == null) return [];

      final map = Map<String, dynamic>.from(data as Map);

      return map.entries.map((entry) {
        return Medicine.fromMap(
          entry.key,
          Map<String, dynamic>.from(entry.value),
        );
      }).toList();
    });
  }

  // DELETE MEDICINE
  Future<void> deleteMedicine(String id) async {
    await _db.child('users').child(uid).child('medicines').child(id).remove();
  }

  // UPDATE MEDICINE STATUS
  Future<void> updateMedicineStatus(String id, String status) async {
    await _db.child('users').child(uid).child('medicines').child(id).update({
      'status': status,
    });
  }
}
