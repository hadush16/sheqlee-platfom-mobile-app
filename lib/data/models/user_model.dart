// // lib/models/user_model.dart
// class UserModel {
//   final String id;
//   final String name;
//   final String email;
//   final String? profilePic;
//   final String? accountType;
//   final String? companyId; // ID of the company they own
//   final String? companyName; // Matches 'accountType' (professional/employer)

//   UserModel({
//     required this.id,
//     required this.name,
//     required this.email,
//     required this.accountType,
//     this.profilePic,
//     this.companyId,
//     this.companyName,
//   });

//   factory UserModel.fromJson(Map<String, dynamic> json) {
//     // 1. Handle the Role/AccountType strictly
//     // We check 'role' (Node.js default) and 'accountType' (Register default)
//     final String rawRole = (json['role'] ?? json['accountType'] ?? '')
//         .toString()
//         .toLowerCase()
//         .trim();

//     // 2. Handle Company Data
//     String? cId;
//     String? cName;
//     final company = json['company'];
//     if (company is Map) {
//       cId = company['_id'];
//       cName = company['name'];
//     } else {
//       cId = company?.toString();
//     }

//     return UserModel(
//       id: json['_id'] ?? json['id'] ?? '',
//       name: json['name'] ?? '',
//       email: json['email'] ?? '',
//       // Use 'professional' as the absolute last fallback to avoid null errors
//       accountType: rawRole.isNotEmpty ? rawRole : 'professional',
//       profilePic: json['profilePic'],
//       companyId: cId,
//       companyName: cName,
//     );
//   }
// }
// class UserModel {
//   final String id;
//   final String name;
//   final String email;
//   final String? profilePic;
//   final String? accountType; // 'employer' or 'professional'
//   final String? companyId;
//   final String? companyName;

//   UserModel({
//     required this.id,
//     required this.name,
//     required this.email,
//     this.accountType,
//     this.profilePic,
//     this.companyId,
//     this.companyName,
//   });

//   factory UserModel.fromJson(Map<String, dynamic> json) {
//     final company = json['company'];
//     final rawRole = (json['role'] ?? json['accountType'] ?? '')
//         .toString()
//         .toLowerCase()
//         .trim();

//     return UserModel(
//       id: json['_id'] ?? json['id'] ?? '',
//       name: json['name'] ?? '',
//       email: json['email'] ?? '',
//       accountType: rawRole.isNotEmpty ? rawRole : null,
//       profilePic: json['profilePic'],
//       companyId: company is Map ? company['_id'] : company?.toString(),
//       companyName: company is Map ? company['name'] : null,
//     );
//   }

//   bool get isEmployer => accountType == 'employer';
//   bool get isProfessional => accountType == 'professional';

//   bool get isValidAccountType =>
//       accountType == 'employer' || accountType == 'professional';
// }
class UserModel {
  final String id;
  final String name;
  final String email;
  final String? accountType;
  final String? profilePic;
  final String? companyId;
  final String? companyName;
  final String? token;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.accountType,
    this.profilePic,
    this.companyId,
    this.companyName,
    this.token,
  });

  // factory UserModel.fromJson(Map<String, dynamic> json) {
  //   final type = json['accountType']?.toString().toLowerCase().trim();
  //   final company = json['company'];

  //   return UserModel(
  //     id: json['_id'] ?? json['id'] ?? '',
  //     name: json['name'] ?? '',
  //     email: json['email'] ?? '',
  //     accountType: type,
  //     profilePic: json['profilePic'],
  //     token: json['token'],
  //     companyId: company is Map ? company['_id'] : company?.toString(),
  //     companyName: company is Map ? company['name'] : null,
  //   );
  // }
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // 1. Determine if we are looking at the root response or just the user object
    // If 'data' exists, we pull user details from json['data']['user']
    final bool hasNestedData = json.containsKey('data') && json['data'] is Map;
    final userData = hasNestedData ? (json['data']['user'] ?? json) : json;

    // 2. Extract Token (Always from the root if available)
    final String? token = json['token'];

    // 3. Extract Company info
    final company = userData['company'];
    final type = userData['accountType']?.toString().toLowerCase().trim();

    return UserModel(
      id: userData['_id'] ?? userData['id'] ?? '',
      name: userData['name'] ?? '',
      email: userData['email'] ?? '',
      accountType: type,
      profilePic: userData['profilePic'],
      token: token, // This will now be populated!
      companyId: company is Map ? company['_id'] : company?.toString(),
      companyName: company is Map ? company['name'] : null,
    );
  }

  bool get isEmployer => accountType == 'employer';
  bool get isProfessional => accountType == 'professional';

  bool get isValidAccountType =>
      accountType == 'employer' || accountType == 'professional';
}
