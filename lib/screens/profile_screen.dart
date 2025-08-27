import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/user_provider.dart';
import '../widgets/auth_service.dart';
import 'login_screen.dart';
import 'favorite_screen.dart';
import '../screens/order_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int points = 1230;
  bool _logoutHover = false;

  @override
  void initState() {
    super.initState();
    _loadFromPrefsIfNeeded();
  }

  Future<void> _loadFromPrefsIfNeeded() async {
    final userProv = Provider.of<UserProvider>(context, listen: false);
    if (!userProv.isSignedIn) {
      final prefs = await SharedPreferences.getInstance();
      final loginType = prefs.getString('loginType') ?? 'api';
      final name = prefs.getString('name') ?? 'Người dùng';
      final email = prefs.getString('email') ?? 'Email chưa cập nhật';
      final photoUrl = prefs.getString('photoUrl');

      if (loginType == 'google') {
        // Google: chỉ cần set vào API mode vì GoogleSignIn không chạy lại khi reload
        userProv.setApiUser(name: name, email: email, photoUrl: photoUrl);
      } else {
        userProv.setApiUser(name: name, email: email, photoUrl: photoUrl);
      }
    }
  }

  Future<void> _logout() async {
    await AuthService.signOut(context);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Colors.blueAccent),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String label) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: Colors.black,
          radius: 24,
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProv = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 10),
              CircleAvatar(
                radius: 50,
                backgroundImage:
                    (userProv.photoUrl != null && userProv.photoUrl!.isNotEmpty)
                        ? NetworkImage(userProv.photoUrl!)
                        : const AssetImage('assets/images/avatar.png')
                            as ImageProvider,
              ),
              const SizedBox(height: 16),
              Text(
                'Xin chào 👋',
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
              Text(
                userProv.name ?? 'Người dùng',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                userProv.email ?? 'Email chưa cập nhật',
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
              const SizedBox(height: 20),

              // Info Cards
              _buildInfoCard(
                Icons.email,
                'Email',
                userProv.email ?? 'Email chưa cập nhật',
              ),
              _buildInfoCard(Icons.phone, 'Số điện thoại', '---'),
              _buildInfoCard(
                Icons.star,
                'Hạng thành viên',
                (userProv.googleUser != null)
                    ? 'Thành viên Google'
                    : 'Thành viên thường',
              ),
              _buildInfoCard(
                Icons.card_giftcard,
                'Điểm thưởng',
                '$points điểm',
              ),

              const SizedBox(height: 20),

              // Action Items
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const OrderScreen(),
                          ),
                        );
                      },
                      child: _buildActionItem(Icons.receipt_long, 'Đơn hàng'),
                    ),
                  ),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const FavoriteScreen(),
                          ),
                        );
                      },
                      child: _buildActionItem(
                        Icons.favorite_border,
                        'Ưa thích',
                      ),
                    ),
                  ),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: _buildActionItem(Icons.card_giftcard, 'Voucher'),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Logout Button
              MouseRegion(
                onEnter: (_) => setState(() => _logoutHover = true),
                onExit: (_) => setState(() => _logoutHover = false),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _logoutHover ? Colors.red[700] : Colors.redAccent,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout, size: 24),
                    label: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Đăng xuất', style: TextStyle(fontSize: 16)),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
