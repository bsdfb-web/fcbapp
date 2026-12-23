import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/match_model.dart';

class ApiService {
  static const String _apiKey = 'YOUR_API_SPORTS_KEY';
  static const String _liveUrl =
      'https://v3.football.api-sports.io/fixtures?team=529&live=all';

  static const String _seasonUrl =
      'https://v3.football.api-sports.io/fixtures?team=529&season=2024';

  Future<MatchModel> fetchLiveMatch() async {
    final headers = {'x-apisports-key': _apiKey};

    try {
      final liveResponse = await http.get(Uri.parse(_liveUrl), headers: headers);
      if (liveResponse.statusCode != 200) {
        throw Exception('HTTP ${liveResponse.statusCode}: ${liveResponse.body}');
      }
      final liveData = jsonDecode(liveResponse.body);
      final liveErrors = liveData['errors'];
      if (liveErrors is Map && liveErrors.isNotEmpty) {
        throw Exception('API Error (Live): $liveErrors');
      }
      final liveList = liveData['response'] as List? ?? [];
      if (liveList.isNotEmpty) {
        return MatchModel.fromJson(liveList[0]);
      }

      final seasonResponse = await http.get(Uri.parse(_seasonUrl), headers: headers);
      if (seasonResponse.statusCode != 200) {
        throw Exception('HTTP ${seasonResponse.statusCode}: ${seasonResponse.body}');
      }
      final seasonData = jsonDecode(seasonResponse.body);
      final seasonErrors = seasonData['errors'];
      if (seasonErrors is Map && seasonErrors.isNotEmpty) {
        throw Exception('API Error (Season): $seasonErrors');
      }
      final seasonList = seasonData['response'] as List? ?? [];
      if (seasonList.isNotEmpty) {
        final finishedMatches = seasonList.where((m) {
          final status = m['fixture']?['status']?['short'];
          return status == 'FT' || status == 'AET' || status == 'PEN';
        }).toList();

        if (finishedMatches.isNotEmpty) {
          finishedMatches.sort((a, b) {
            final tA = a['fixture']?['timestamp'] ?? 0;
            final tB = b['fixture']?['timestamp'] ?? 0;
            return (tB as num).compareTo(tA as num);
          });
          return MatchModel.fromJson(finishedMatches.first);
        }

        return MatchModel.fromJson(seasonList.last);
      }

      throw Exception('No matches found for the 2024 season');
    } catch (e) {
      rethrow;
    }
  }
}