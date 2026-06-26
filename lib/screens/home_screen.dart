import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../api/api_service.dart';
import 'viewer_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final apiService = ApiService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ArxisVR - Modelos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.logout(),
          ),
        ],
      ),
      body: FutureBuilder(
        future: apiService.getIfcModels(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }

          final models = snapshot.data?.data as List? ?? [];

          if (models.isEmpty) {
            return const Center(child: Text('Nenhum modelo encontrado.'));
          }

          return ListView.builder(
            itemCount: models.length,
            itemBuilder: (context, index) {
              final model = models[index];
              return ListTile(
                leading: const Icon(Icons.view_in_ar),
                title: Text(model['name'] ?? 'Modelo sem nome'),
                subtitle: Text('Tenant: ${model['tenantId']}'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ViewerScreen(
                        projectId: model['projectId'] ?? '',
                        modelId: model['id'] ?? '',
                        modelName: model['name'] ?? 'Modelo',
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
