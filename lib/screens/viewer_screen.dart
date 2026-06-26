import 'dart:io';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../api/api_service.dart';
import '../providers/socket_provider.dart';
import '../providers/auth_provider.dart';

class ViewerScreen extends StatefulWidget {
  final String projectId;
  final String modelId;
  final String modelName;
  final String? roomId;

  const ViewerScreen({
    super.key,
    required this.projectId,
    required this.modelId,
    required this.modelName,
    this.roomId,
  });

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  String? _localPath;
  bool _isLoading = true;
  String _error = '';
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _downloadModel();
    _setupSocket();
  }

  void _setupSocket() {
    final socket = context.read<SocketProvider>();
    final auth = context.read<AuthProvider>();

    socket.connect();

    if (widget.roomId != null) {
      socket.joinRoom(widget.roomId!, auth.user?['name'] ?? 'Mobile User');
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _downloadModel() async {
    try {
      final apiService = ApiService();
      final response = await apiService.exportToGlb(widget.projectId, widget.modelId);

      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/${widget.modelId}.glb');
      await file.writeAsBytes(response.data);

      setState(() {
        _localPath = file.path;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Erro ao carregar modelo: $e';
        _isLoading = false;
      });
    }
  }

  void _sendMessage() {
    if (_messageController.text.isNotEmpty) {
      context.read<SocketProvider>().sendMessage(_messageController.text);
      _messageController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.modelName),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat),
            onPressed: () => _showChat(),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  void _showChat() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          height: 400,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text('Chat Multiplayer', style: TextStyle(fontWeight: FontWeight.bold)),
              Expanded(
                child: Consumer<SocketProvider>(
                  builder: (context, socket, _) {
                    return ListView.builder(
                      itemCount: socket.messages.length,
                      itemBuilder: (context, index) {
                        final msg = socket.messages[index];
                        return ListTile(
                          title: Text(msg['userName'] ?? 'User'),
                          subtitle: Text(msg['message'] ?? ''),
                        );
                      },
                    );
                  },
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(hintText: 'Digite sua mensagem...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _sendMessage,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Convertendo IFC para GLB...'),
          ],
        ),
      );
    }

    if (_error.isNotEmpty) {
      return Center(child: Text(_error));
    }

    if (_localPath == null) {
      return const Center(child: Text('Erro inesperado'));
    }

    return ModelViewer(
      backgroundColor: const Color.fromARGB(0xFF, 0xEE, 0xEE, 0xEE),
      src: 'file://$_localPath',
      alt: widget.modelName,
      ar: true,
      autoRotate: true,
      cameraControls: true,
    );
  }
}
