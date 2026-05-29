import 'package:flutter/material.dart';
import 'package:kusuri/repositories/medicine_repository.dart';

import '../models/medicine.dart';

class MedicineViewModel extends ChangeNotifier {
  final MedicineRepository repository;

  List<Medicine> _medicines = [];
  List<Medicine> get medicines => _medicines;

  MedicineViewModel({required this.repository});

  Future<void> loadMedicines() async {
    final all = await repository.getMedicines();
    final active = all.where((m) => !m.isExpired).toList();

    if (active.length != all.length) {
      await repository.saveMedicines(active);
    }

    _medicines = active;
    notifyListeners();
  }

  Future<void> addMedicine(Medicine medicine) async {
    _medicines.add(medicine);
    await repository.saveMedicines(_medicines);
    notifyListeners();
  }
}