import 'package:dio/dio.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000/api/v1';

  final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
  ));

  String? _token;

  void setToken(String token) => _token = token;

  Map<String, String> get _authHeaders => {
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // UC1 — Connexion
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _dio.post('/auth/login',
      data: {'email': email, 'password': password});
    _token = response.data['data']['token'];
    return response.data;
  }

  // UC2 — Liste des concours
  Future<List<dynamic>> getConcours() async {
    final response = await _dio.get('/concours');
    return response.data['data'];
  }

  // UC4 — Créer inscription
  Future<Map<String, dynamic>> creerInscription(String concoursId) async {
    final response = await _dio.post('/inscriptions',
      data: {'concours_id': concoursId},
      options: Options(headers: _authHeaders));
    return response.data['data'];
  }

  // UC8 — Initier paiement
  Future<Map<String, dynamic>> initierPaiement({
    required String inscriptionId,
    required String moyenPaiementId,
    required String numeroTelephone,
  }) async {
    final response = await _dio.post('/paiements/initier',
      data: {
        'inscription_id': inscriptionId,
        'moyen_paiement_id': moyenPaiementId,
        'numero_telephone': numeroTelephone,
      },
      options: Options(headers: _authHeaders));
    return response.data['data'];
  }

  // UC14 — Reçu
  Future<Map<String, dynamic>> getRecu(String inscriptionId) async {
    final response = await _dio.get('/recus/$inscriptionId',
      options: Options(headers: _authHeaders));
    return response.data['data'];
  }
}
