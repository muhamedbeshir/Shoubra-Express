import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';

/// Provider for the singleton ApiClient instance.
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});
