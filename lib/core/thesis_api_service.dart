import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/thesis.dart';

class ThesisApiService {
  static final String main = dotenv.env['API_MAIN']!;
  static final String latestUrl =
      'https://${dotenv.env['API_MAIN']}${dotenv.env['API_THESES_PATH']}';
  static final String universitiesUrl =
      'https://${dotenv.env['API_MAIN']}${dotenv.env['API_UNIVERSITIES_PATH']}';
  static final String specializationsUrl =
      'https://${dotenv.env['API_MAIN']}${dotenv.env['API_SPECIALIZATIONS_PATH']}';
  static final String themainSearch = dotenv.env['API_SEARCH_PATH']!;
  static final String readyPaperPath = dotenv.env['API_readyPaperPath']!;
  static final String reservedTitlesPath =
      dotenv.env['API_ReservedTitlesPath']!;

  Future<List<Thesis>> fetchTheses() async {
    final response = await http.get(Uri.parse(latestUrl));
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List data =
          decoded is Map && decoded.containsKey('data')
              ? decoded['data']
              : (decoded is List ? decoded : []);
      return data.map((e) => Thesis.fromMap(e)).toList();
    } else {
      throw Exception('Failed to load theses');
    }
  }

  Future<List<Thesis>> reservedTitlesSerch(String title) async {
    print('searchThesesByTitle called with title: $title');
    final Map<String, String> params = {};
    if (title.isNotEmpty) params['q'] = title; // Use 'q' as the new API param
    final uri = Uri.https(main, reservedTitlesPath, params);
    print('searchThesesByTitle URI: $uri');
    final response = await http.get(uri);
    print('searchThesesByTitle response status: ${response.statusCode}');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List data =
          decoded is Map && decoded.containsKey('data') ? decoded['data'] : [];
      print('searchThesesByTitle found ${data.length} results');
      final mapped = <Thesis>[];
      for (var e in data) {
        try {
          final t = Thesis.fromMap(e);
          mapped.add(t);
        } catch (err) {
          print('Error mapping thesis: $err');
        }
      }
      print('searchThesesByTitle mapped ${mapped.length} Thesis objects');
      return mapped;
    } else {
      print('searchThesesByTitle failed');
      throw Exception('Failed to search theses by title');
    }
  }

  Future<List<Thesis>> readyPaperSearch(String name) async {
    print('searchThesesByTitle called with title: $name');
    final Map<String, String> params = {};
    if (name.isNotEmpty) params['q'] = name; // Use 'q' as the new API param
    final uri = Uri.https(main, readyPaperPath, params);
    print('searchThesesByTitle URI: $uri');
    final response = await http.get(uri);
    print('searchThesesByTitle response status: ${response.statusCode}');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List data =
          decoded is Map && decoded.containsKey('data') ? decoded['data'] : [];
      print('searchThesesByTitle found ${data.length} results');
      final mapped = <Thesis>[];
      for (var e in data) {
        try {
          final t = Thesis.fromMap(e);
          mapped.add(t);
        } catch (err) {
          print('Error mapping thesis: $err');
        }
      }
      print('searchThesesByTitle mapped ${mapped.length} Thesis objects');
      return mapped;
    } else {
      print('searchThesesByTitle failed');
      throw Exception('Failed to search theses by title');
    }
  }

  Future<Map<String, dynamic>> mainsearch(
    String query,
    String searchMode,
    int? universityId,
    int? specializationId,
    int? degreeId, {
    int page = 1,
  }) async {
    print(
      'mainsearch called with query: $query, mode: $searchMode, page: $page',
    );

    final Map<String, String> params = {};
    if (searchMode == 'author' && query.isNotEmpty) {
      params['author'] = query;
    } else if (searchMode == 'title' && query.isNotEmpty) {
      params['title'] = query;
    }
    if (universityId != null) params['university_id'] = universityId.toString();
    if (specializationId != null) {
      params['specialization_id'] = specializationId.toString();
    }
    if (degreeId != null) params['degree_id'] = degreeId.toString();
    params['page'] = page.toString();
    final uri = Uri.https(main, themainSearch, params);

    print('mainsearch URI: $uri');
    final response = await http.get(uri);
    print('mainsearch response status: ${response.statusCode}');
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List data =
          decoded is Map && decoded.containsKey('data') ? decoded['data'] : [];
      final pagination =
          decoded is Map && decoded.containsKey('pagination')
              ? decoded['pagination']
              : null;
      print('mainsearch found ${data.length} results');
      final mapped = <Thesis>[];
      for (var e in data) {
        try {
          final t = Thesis.fromMap(e);
          mapped.add(t);
        } catch (err) {
          print('Error mapping thesis: $err');
        }
      }
      print('mainsearch mapped ${mapped.length} Thesis objects');
      return {'theses': mapped, 'pagination': pagination};
    } else {
      print('mainsearch failed');
      throw Exception('Failed to search theses');
    }
  }

  Future<List<University>> fetchUniversities() async {
    final response = await http.get(Uri.parse(universitiesUrl));
    print('Universities status: [33m${response.statusCode}[0m');
    print('Universities body: [36m${response.body}[0m');
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => University.fromMap(e)).toList();
    } else {
      throw Exception('Failed to load universities');
    }
  }

  Future<List<Specialization>> fetchSpecializations() async {
    final response = await http.get(Uri.parse(specializationsUrl));
    print('Specializations status: [33m${response.statusCode}[0m');
    print('Specializations body: [36m${response.body}[0m');
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => Specialization.fromMap(e)).toList();
    } else {
      throw Exception('Failed to load specializations');
    }
  }

  Future<List<Thesis>> searchTheses(
    String query, {
    String? title,
    String? author,
    int? universityId,
    int? specializationId,
    int? degreeId,
    String? year,
  }) async {
    final Map<String, String> params = {};
    if (title != null && title.isNotEmpty) params['title'] = title;
    if (author != null && author.isNotEmpty) params['author'] = author;
    if (universityId != null) params['university_id'] = universityId.toString();
    if (specializationId != null) {
      params['specialization_id'] = specializationId.toString();
    }
    if (degreeId != null) params['degree_id'] = degreeId.toString();
    if (year != null && year.isNotEmpty) params['year'] = year;
    final uri = Uri.https('alalem.c-library.org', '/api/theses/search', params);
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final decoded = json.decode(response.body);
      final List data =
          decoded is Map && decoded.containsKey('data')
              ? decoded['data']
              : (decoded is List ? decoded : []);
      return data.map((e) => Thesis.fromMap(e)).toList();
    } else {
      throw Exception('Failed to search theses');
    }
  }
}
