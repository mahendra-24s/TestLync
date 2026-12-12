import '../core/services/medical_test_service.dart';
import '../models/medical_test.dart';

class MedicalTestRepository {
  final MedicalTestService _service = MedicalTestService();

  Future<List<MedicalTest>> getTests() async {
    final data = await _service.getTests();

    return data.map((json) => MedicalTest.fromJson(json)).toList();
  }

  Future<List<MedicalTest>> getTestsByCenter(String centerId) async {
    final data = await _service.getTestsByCenter(centerId);

    return data.map((json) => MedicalTest.fromJson(json)).toList();
  }
}
