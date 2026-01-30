import 'package:gestion_dormitorios/core/api/api_client.dart';
import 'package:gestion_dormitorios/Usuario/domain/user_repository.dart';
import 'package:gestion_dormitorios/Usuario/data/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final ApiClient apiClient;

  UserRepositoryImpl(this.apiClient);

  @override
  Future<List<User>> getMonitores() async {
    final response = await apiClient.get('/usuarios/monitores');
    final List<dynamic> data = response['data']; // Ajustado a tu respuesta de Node.js
    return data.map((json) => User.fromJson(json)).toList();
  }

  @override
  Future<void> actualizarRol(String usuarioID, int nuevoRol) async {
    await apiClient.put('/usuarios/$usuarioID/rol', {'nuevoRol': nuevoRol});
  }

  @override
  Future<List<User>> getUsers() async {
    final response = await apiClient.get('/usuarios');
    final List<dynamic> data = response['data'];
    return data.map((json) => User.fromJson(json)).toList();
  }

  @override
  Future<void> createUser(User user) async {
    await apiClient.post('/usuarios', user.toJson());
  }
}