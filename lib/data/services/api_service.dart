import 'package:dio/dio.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000/api/v1';
  static const String aangaraaKey = 'M1S6-1329-VDIN-HZ5R';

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

  // UC8 — Initier paiement via AangaraaPay
  Future<Map<String, dynamic>> initierPaiement({
    required String inscriptionId,
    required String operateur, // Orange_Cameroon ou MTN_Cameroon
    required String numeroTelephone,
  }) async {
    final response = await _dio.post('/paiements/initier',
      data: {
        'inscription_id':   inscriptionId,
        'operateur':        operateur,
        'numero_telephone': numeroTelephone,
      },
      options: Options(headers: _authHeaders));
    return response.data['data'];
  }

  // UC11 — Vérifier statut paiement
  Future<String> getStatutPaiement(String paiementId) async {
    final response = await _dio.get('/paiements/$paiementId/statut',
      options: Options(headers: _authHeaders));
    return response.data['data']['statut'];
  }

  // UC14 — Reçu
  Future<Map<String, dynamic>> getRecu(String inscriptionId) async {
    final response = await _dio.get('/recus/$inscriptionId',
      options: Options(headers: _authHeaders));
    return response.data['data'];
  }
}
