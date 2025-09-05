import '../models/address_model.dart';
import '../../core/network/api_client.dart';

class AddressService {
  final ApiClient _apiClient;

  AddressService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<Address>> fetchUserAddresses(String userId) async {
    try {
      final response = await _apiClient.get('/address/user/$userId');
      final List<dynamic> data = response.data;
      return data.map((json) => Address.fromJson(json)).toList();
    } catch (e) {
      throw Exception('주소 목록을 불러오는데 실패했습니다: $e');
    }
  }

  Future<Address> getAddressById(String addressId) async {
    try {
      final response = await _apiClient.get('/address/$addressId');
      return Address.fromJson(response.data);
    } catch (e) {
      throw Exception('주소 정보를 불러오는데 실패했습니다: $e');
    }
  }

  Future<Address> createAddress(Address address) async {
    try {
      final response = await _apiClient.post('/address', data: address.toJson());
      return Address.fromJson(response.data);
    } catch (e) {
      throw Exception('주소 추가에 실패했습니다: $e');
    }
  }

  Future<Address> updateAddress(String addressId, Address address) async {
    try {
      final response = await _apiClient.put('/address/$addressId', data: address.toJson());
      return Address.fromJson(response.data);
    } catch (e) {
      throw Exception('주소 수정에 실패했습니다: $e');
    }
  }

  Future<void> deleteAddress(String addressId) async {
    try {
      await _apiClient.delete('/address/$addressId');
    } catch (e) {
      throw Exception('주소 삭제에 실패했습니다: $e');
    }
  }

  Future<void> setDefaultAddress(String addressId) async {
    try {
      await _apiClient.put('/address/$addressId', data: {'isDefault': true});
    } catch (e) {
      throw Exception('기본 주소 설정에 실패했습니다: $e');
    }
  }
}