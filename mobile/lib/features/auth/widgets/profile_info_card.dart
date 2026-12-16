import 'package:flutter/material.dart';

class ProfileInfoCard extends StatelessWidget {
  const ProfileInfoCard({
    required this.fullName,
    required this.email,
    required this.accountId,
    required this.role,
    super.key,
  });

  final String? fullName;
  final String? email;
  final String? accountId;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin tài khoản',
            style: TextStyle(
              color: Color(0xFF172B4D),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          _ProfileInfoRow(
            icon: Icons.badge_outlined,
            label: 'Họ và tên',
            value: _valueOrFallback(fullName),
          ),
          _ProfileInfoRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: _valueOrFallback(email),
          ),
          _ProfileInfoRow(
            icon: Icons.tag_outlined,
            label: 'Mã tài khoản',
            value: _valueOrFallback(accountId),
          ),
          _ProfileInfoRow(
            icon: Icons.work_outline_rounded,
            label: 'Vai trò',
            value: role,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  String _valueOrFallback(String? value) =>
      value == null || value.isEmpty ? 'Chưa cập nhật' : value;
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 21, color: const Color(0xFF246BFD)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Color(0xFF738096),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: const TextStyle(
                        color: Color(0xFF172B4D),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1, color: Color(0xFFEEF1F5)),
      ],
    );
  }
}
