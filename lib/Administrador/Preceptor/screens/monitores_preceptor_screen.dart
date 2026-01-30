import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Importamos el Provider y el modelo que ya usabas
import 'package:gestion_dormitorios/Usuario/presentation/user_provider.dart';
import 'package:gestion_dormitorios/Administrador/Preceptor/models/monitor_info_model.dart'; 

class MonitoresScreen extends StatefulWidget {
  const MonitoresScreen({super.key});

  @override
  State<MonitoresScreen> createState() => _MonitoresScreenState();
}

class _MonitoresScreenState extends State<MonitoresScreen> {
  final TextEditingController _matriculaController = TextEditingController();
  // BORRADO: Ya no usamos UsuarioService directamente aquí

  @override
  void initState() {
    super.initState();
    // Llamamos al Provider para cargar los datos al iniciar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchMonitores();
    });
  }

  Future<void> _asignarMonitor() async {
    final matricula = _matriculaController.text.trim();
    if (matricula.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa la matrícula.'), backgroundColor: Colors.orange),
      );
      return;
    }

    final userProvider = context.read<UserProvider>();
    
    try {
      // Usamos el método del Provider que ya tiene la lógica SOLID
      await userProvider.cambiarRol(matricula, 2); // 2 es para Monitor
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Monitor asignado correctamente'), backgroundColor: Colors.green),
      );
      _matriculaController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _quitarMonitor(String matricula, String nombre) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Acción'),
        content: Text('¿Quitar rol de monitor a $nombre?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Quitar Rol'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      // Usamos el Provider para volverlo estudiante regular (Rol 3)
      await context.read<UserProvider>().cambiarRol(matricula, 3);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rol quitado con éxito'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Escuchamos los cambios en el Provider
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Monitores'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => userProvider.fetchMonitores(),
                child: userProvider.isLoading 
                  ? const Center(child: CircularProgressIndicator())
                  : userProvider.usuarios.isEmpty 
                    ? const Center(child: Text('No hay monitores.'))
                    : ListView.builder(
                        itemCount: userProvider.usuarios.length,
                        itemBuilder: (context, index) {
                          final monitor = userProvider.usuarios[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(child: Text(monitor.nombre[0])),
                              title: Text(monitor.nombre),
                              subtitle: Text('Matrícula: ${monitor.id}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.person_remove, color: Colors.red),
                                onPressed: () => _quitarMonitor(monitor.id!, monitor.nombre),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
            // ... (Resto de tu UI de TextField y Botón de asignar igual que antes)
            const Divider(),
            TextField(
              controller: _matriculaController,
              decoration: const InputDecoration(labelText: 'Matrícula'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: userProvider.isLoading ? null : _asignarMonitor,
              child: Text(userProvider.isLoading ? 'Procesando...' : 'Asignar Monitor'),
            ),
          ],
        ),
      ),
    );
  }
}