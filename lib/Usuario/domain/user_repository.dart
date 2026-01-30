import 'package:gestion_dormitorios/Administrador/Preceptor/models/monitor_info_model.dart';

abstract class UserRepository {
  // Estos son tus métodos originales adaptados a la interfaz
  Future<List<MonitorInfo>> getMonitores();
  Future<void> asignarMonitor(String usuarioID);
  Future<void> quitarMonitor(String usuarioID);
}