import 'package:flutter/material.dart';
import '../domain/user_repository.dart';
import 'package:gestion_dormitorios/Administrador/Preceptor/models/monitor_info_model.dart';

class UserProvider extends ChangeNotifier {
  final UserRepository repository;
  UserProvider(this.repository);

  List<MonitorInfo> monitores = [];
  bool isLoading = false;

  Future<void> cargarMonitores() async {
    isLoading = true;
    notifyListeners();
    try {
      monitores = await repository.getMonitores();
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cambiarRol(String id, bool esAsignar) async {
    try {
      if (esAsignar) {
        await repository.asignarMonitor(id);
      } else {
        await repository.quitarMonitor(id);
      }
      await cargarMonitores(); // Recarga la lista automáticamente
    } catch (e) {
      debugPrint("Error al cambiar rol: $e");
    }
  }
}