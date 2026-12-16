import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mobile/features/auth/models/auth_response.dart';
import 'package:mobile/features/auth/service/auth_service.dart';
import 'package:mobile/features/auth/widgets/profile_header.dart';
import 'package:mobile/features/auth/widgets/profile_info_card.dart';
import 'package:mobile/features/auth/widgets/profile_logout_button.dart';
import 'package:mobile/utils/app_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({this.authService, this.logout, super.key});

  final AuthService? authService;
  final Future<AuthResponse> Function()? logout;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final AuthService _authService = widget.authService ?? AuthService();
  Map<String, dynamic>? _profile;
  String? _errorMessage;
  bool _isLoadingProfile = true;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (mounted && !_isLoadingProfile) {
      setState(() {
        _isLoadingProfile = true;
        _errorMessage = null;
      });
    }

    try {
      final preferences = await AppPreferences.getInstance();
      final userJson = preferences.getUserJson();
      if (userJson == null || userJson.isEmpty) {
        throw const FormatException('Không tìm thấy thông tin tài khoản.');
      }

      final decoded = jsonDecode(userJson);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Thông tin tài khoản không hợp lệ.');
      }

      if (!mounted) return;
      setState(() {
        _profile = decoded;
        _isLoadingProfile = false;
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _isLoadingProfile = false;
      });
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất?'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất khỏi tài khoản?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isLoggingOut = true);
    final response = await (widget.logout ?? _authService.logout)();
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context)
        .pushNamedAndRemoveUntil<void>('/login', (route) => false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          response.success
              ? response.message
              : '${response.message} Phiên đăng nhập trên thiết bị đã được xóa.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    final role = profile?['role']?.toString();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F6FA),
        foregroundColor: const Color(0xFF172B4D),
        elevation: 0,
        title: const Text(
          'Hồ sơ tài xế',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _isLoadingProfile
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  if (_errorMessage != null)
                    _ProfileLoadError(
                      message: _errorMessage!,
                      onRetry: _loadProfile,
                    )
                  else ...[
                    ProfileHeader(
                      fullName: profile?['fullName']?.toString() ?? 'Tài xế',
                      email: profile?['email']?.toString() ?? '',
                    ),
                    const SizedBox(height: 24),
                    ProfileInfoCard(
                      fullName: profile?['fullName']?.toString(),
                      email: profile?['email']?.toString(),
                      accountId: profile?['id']?.toString(),
                      role: _roleLabel(role),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Thông tin được lấy từ tài khoản đăng nhập. Hiện chưa hỗ trợ chỉnh sửa hồ sơ trong ứng dụng.',
                      style: TextStyle(
                        color: Color(0xFF738096),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  ProfileLogoutButton(
                    isLoading: _isLoggingOut,
                    onPressed: _confirmLogout,
                  ),
                ],
              ),
      ),
    );
  }

  String _roleLabel(String? role) {
    switch (role?.toUpperCase()) {
      case 'DRIVER':
        return 'Tài xế';
      case 'ADMIN':
        return 'Quản trị viên';
      default:
        return role ?? 'Tài xế';
    }
  }
}

class _ProfileLoadError extends StatelessWidget {
  const _ProfileLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(Icons.person_off_outlined, color: Color(0xFF738096)),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Thử lại')),
        ],
      ),
    );
  }
}
