import '../core/services/address_service.dart';
import '../models/address.dart';

class AddressRepository {
  final AddressService _service = AddressService();

  Future<List<Address>> getAddresses() async {
    final data = await _service.getAddresses();

    return data.map((e) => Address.fromJson(e)).toList();
  }
}
