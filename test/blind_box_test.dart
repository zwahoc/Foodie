import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:taste_spot/data/repositories/blind_box_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Blind Box looks up cuisines for all 500 candidates within the URL limit',
    () async {
      final ids = List.generate(
        500,
        (i) => '00000000-0000-4000-8000-${i.toString().padLeft(12, '0')}',
      );
      final requested = <String>[];
      final client = MockClient((request) async {
        final url = request.url;
        expect(url.toString().length, lessThan(8192));
        final table = url.pathSegments.last;
        if (table == 'Restaurant') {
          final rows = ids.map((id) => {'restaurant_Id': id}).toList();
          return http.Response(jsonEncode(rows), 200, request: request);
        }
        if (table == 'Restaurant_Cuisine') {
          final filter = url.queryParameters['RestaurantId']!;
          requested.addAll(
            RegExp(r'[0-9a-f-]{36}').allMatches(filter).map((m) => m[0]!),
          );
        } else {
          expect(table, 'collections');
        }
        return http.Response('[]', 200, request: request);
      });
      SharedPreferences.setMockInitialValues({});
      await Supabase.initialize(
        url: 'https://example.invalid',
        anonKey: 'testKey',
        httpClient: client,
      );
      addTearDown(Supabase.instance.dispose);

      final deck = await BlindBoxRepository.instance.fetchRecommendations(
        userId: 'sample',
      );
      expect(deck, hasLength(20));
      expect(requested, unorderedEquals(ids));
    },
  );
}
