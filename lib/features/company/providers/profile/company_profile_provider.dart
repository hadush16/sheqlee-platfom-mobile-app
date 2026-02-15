import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/core/network/network_provider.dart';
import 'package:shqlee_free/data/models/company_model.dart'; // Ensure path is correct

class CompanyProfileNotifier extends StateNotifier<CompanyModel> {
  final AppNetworkClient _client;

  // Pass the client through the constructor
  CompanyProfileNotifier(this._client)
    : super(
        CompanyModel(
          id: '',
          name: 'Sheqlee Co., Ltd.',
          domain: 'https://sheqlee.com/',
        ),
      );

  void setInitialData(CompanyModel company) => state = company;
  void updateProfileImage(String path) {
    state = (profileImagePath: path) as CompanyModel;
  }

  void updateName(String name) {
    state = CompanyModel(
      id: state.id,
      name: name,
      domain: state.domain,
      description: state.description,
      location: state.location,
      size: state.size,
    );
  }

  void updateDomain(String domain) {
    state = CompanyModel(
      id: state.id,
      name: state.name,
      domain: domain,
      description: state.description,
      location: state.location,
      size: state.size,
    );
  }

  // ADD THIS METHOD TO FIX THE ERROR
  void updateDescription(String desc) {
    state = CompanyModel(
      id: state.id,
      name: state.name,
      domain: state.domain,
      description: desc, // Update description here
      location: state.location,
      size: state.size,
    );
  }

  void updateSize(String size) {
    state = CompanyModel(
      id: state.id,
      name: state.name,
      domain: state.domain,
      description: state.description,
      location: state.location,
      size: size,
    );
  }

  void updateLocation(String location) {
    state = CompanyModel(
      id: state.id,
      name: state.name,
      domain: state.domain,
      description: state.description,
      location: location,
      size: state.size,
    );
  }

  // In CompanyProfileNotifier
  // void updateProfileImage(String path) {
  //   state = state.copyWith(profileImagePath: path);
  // }

  // NEW METHOD: Fixes the error and saves to backend
  Future<bool> saveProfile() async {
    try {
      final response = await _client.patch('/companies/my-company', {
        "name": state.name,
        "domain": state.domain,
        "description": state.description,
        "companySize": state.size,
        "location": state.location,
      });
      return response['success'] == true;
    } catch (e) {
      return false;
    }
  }
}

// The Provider definition
final companyProfileProvider =
    StateNotifierProvider<CompanyProfileNotifier, CompanyModel>((ref) {
      // Automatically uses your safe HTTP client with the correct http:// URL
      final client = ref.watch(httpClientProvider);
      return CompanyProfileNotifier(client);
    });
