import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../login_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  int _followersCount = 0;
  int _followingCount = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _fetchFollowStats();
  }

  Future<void> _fetchFollowStats() async {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    if (user == null) return;
    setState(() => _isLoadingStats = true);
    final res = await ApiService.get('/users/${user['id']}');
    if (res['success'] == true) {
      setState(() {
        _followersCount = res['data']['followers_count'] ?? 0;
        _followingCount = res['data']['following_count'] ?? 0;
      });
    }
    setState(() => _isLoadingStats = false);
  }

  void _showEditProfileDialog() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;
    if (user == null) return;

    final nameController = TextEditingController(text: user['name']);
    final bioController = TextEditingController(text: user['bio']);
    final avatarController = TextEditingController(text: user['avatar']);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E28),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Edit Profile', style: TextStyle(color: Colors.white)),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Name', labelStyle: TextStyle(color: Colors.grey)),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: bioController,
                  maxLines: 2,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Bio', labelStyle: TextStyle(color: Colors.grey)),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: avatarController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Avatar Image URL', labelStyle: TextStyle(color: Colors.grey)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6)),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final success = await authProvider.updateProfile(
                  nameController.text.trim(),
                  bioController.text.trim(),
                  avatarController.text.trim(),
                );
                if (success && mounted) {
                  Navigator.pop(context);
                  _fetchFollowStats();
                }
              },
              child: const Text('Save'),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    if (user == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F0F15),
        body: Center(child: Text('Profile not loaded', style: TextStyle(color: Colors.white))),
      );
    }

    final avatar = user['avatar'] ?? '';
    final name = user['name'] ?? 'User';
    final email = user['email'] ?? '';
    final bio = user['bio'] ?? 'No bio set yet.';
    final role = user['role'] ?? 'reader';

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F15),
      body: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'My Profile',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            const SizedBox(height: 32),

            // Profile Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E28),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF2E2E3E)),
              ),
              child: Column(
                children: [
                  avatar.toString().startsWith('http')
                      ? CircleAvatar(radius: 50, backgroundImage: NetworkImage(avatar))
                      : const CircleAvatar(radius: 50, backgroundColor: Color(0xFF8B5CF6), child: Icon(Icons.person, size: 50, color: Colors.white)),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: role == 'writer' || role == 'admin'
                          ? const Color(0xFFEC4899).withOpacity(0.15)
                          : const Color(0xFF8B5CF6).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      role.toString().toUpperCase(),
                      style: TextStyle(
                        color: role == 'writer' || role == 'admin' ? const Color(0xFFEC4899) : const Color(0xFF8B5CF6),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Color(0xFF2E2E3E)),
                  const SizedBox(height: 12),

                  // Followers/Following
                  _isLoadingStats
                      ? const SizedBox(height: 40, child: Center(child: CircularProgressIndicator(color: Color(0xFF8B5CF6))))
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Column(
                              children: [
                                Text('$_followersCount', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                const Text('Followers', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
                              ],
                            ),
                            Container(width: 1, height: 32, color: const Color(0xFF2E2E3E)),
                            Column(
                              children: [
                                Text('$_followingCount', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                const Text('Following', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
                              ],
                            ),
                          ],
                        ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bio Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E28),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF2E2E3E)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('About Me', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 8),
                  Text(bio, style: const TextStyle(color: Color(0xFF9CA3AF), height: 1.4, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Settings buttons
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              tileColor: const Color(0xFF1E1E28),
              leading: const Icon(Icons.edit_outlined, color: Color(0xFF8B5CF6)),
              title: const Text('Edit Profile Bio', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey),
              onTap: _showEditProfileDialog,
            ),
            const SizedBox(height: 12),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              tileColor: const Color(0xFF1E1E28),
              leading: const Icon(Icons.logout_outlined, color: Colors.redAccent),
              title: const Text('Sign Out', style: TextStyle(color: Colors.white)),
              trailing: const Icon(Icons.chevron_right, color: Colors.grey),
              onTap: () async {
                await authProvider.logout();
                if (mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
