import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shqlee_free/core/network/network_provider.dart';
import 'package:shqlee_free/features/auth/providers/user_provider.dart';

final authProvider = Provider((ref) => AuthNotifier(ref));

class AuthNotifier {
  final Ref ref;
  AuthNotifier(this.ref);

  Future<bool> logout() async {
    try {
      final client = ref.read(httpClientProvider);
      await client.get('/auth/logout');
    } catch (_) {}
    _clearAll();
    return true;
  }

  void _clearAll() {
    ref.invalidate(userProvider);
  }
}
