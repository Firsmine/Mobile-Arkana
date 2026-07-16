import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import '../../providers/auth_provider.dart';
import '../world_detail_screen.dart';

class WorldbuildingTab extends StatefulWidget {
  const WorldbuildingTab({super.key});

  @override
  State<WorldbuildingTab> createState() => _WorldbuildingTabState();
}

class _WorldbuildingTabState extends State<WorldbuildingTab> {
  List<dynamic> _worlds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchWorlds();
  }

  Future<void> _fetchWorlds() async {
    setState(() => _isLoading = true);
    final res = await ApiService.get('/worlds');
    if (res['success'] == true) {
      setState(() {
        _worlds = res['data'] ?? [];
      });
    }
    setState(() => _isLoading = false);
  }

  void _showCreateWorldDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final mapController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Create New World', style: TextStyle(color: Colors.white)),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'World Name',
                      labelStyle: TextStyle(color: Colors.grey),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF2E2E3E))),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF8B5CF6))),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: descController,
                    maxLines: 3,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      labelStyle: TextStyle(color: Colors.grey),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF2E2E3E))),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF8B5CF6))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: mapController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Map Image URL (Optional)',
                      labelStyle: TextStyle(color: Colors.grey),
                      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF2E2E3E))),
                      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF8B5CF6))),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6)),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final res = await ApiService.post('/worlds', {
                  'name': nameController.text.trim(),
                  'description': descController.text.trim(),
                  'map_image': mapController.text.trim().isEmpty ? null : mapController.text.trim(),
                });
                if (res['success'] == true && mounted) {
                  Navigator.of(context).pop();
                  _fetchWorlds();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('World created successfully'), backgroundColor: Colors.green),
                  );
                }
              },
              child: const Text('Create', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    final isWriterOrAdmin = user != null && (user['role'] == 'writer' || user['role'] == 'admin');

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F15),
      floatingActionButton: isWriterOrAdmin
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF8B5CF6),
              onPressed: _showCreateWorldDialog,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _fetchWorlds,
        color: const Color(0xFF8B5CF6),
        backgroundColor: const Color(0xFF1E1E28),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'World Archives',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Explore the lore and settings behind your favorite stories',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF9CA3AF),
                ),
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.0),
                        child: CircularProgressIndicator(color: Color(0xFF8B5CF6)),
                      ),
                    )
                  : _worlds.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 80.0),
                            child: Text(
                              'No worlds registered yet',
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _worlds.length,
                          itemBuilder: (context, index) {
                            final world = _worlds[index];
                            return _buildWorldCard(world);
                          },
                        ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorldCard(dynamic world) {
    final mapImage = world['map_image'] ?? '';
    final name = world['name'] ?? 'Unnamed World';
    final desc = world['description'] ?? 'No description provided.';
    final factionCount = world['factions']?.length ?? 0;
    final characterCount = world['characters']?.length ?? 0;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => WorldDetailScreen(worldId: world['id']),
          ),
        ).then((_) => _fetchWorlds());
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E28),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2E2E3E)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cover
              SizedBox(
                height: 140,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    mapImage.startsWith('http')
                        ? Image.network(
                            mapImage,
                            fit: BoxFit.cover,
                            errorBuilder: (c, o, s) => Container(color: const Color(0xFF2E2E3E)),
                          )
                        : Container(color: const Color(0xFF2E2E3E)),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  ],
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      desc,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.people_outline, color: Color(0xFF8B5CF6), size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '$characterCount Characters',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        const SizedBox(width: 16),
                        const Icon(Icons.flag_outlined, color: Color(0xFFEC4899), size: 16),
                        const SizedBox(width: 4),
                        Text(
                          '$factionCount Factions',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
