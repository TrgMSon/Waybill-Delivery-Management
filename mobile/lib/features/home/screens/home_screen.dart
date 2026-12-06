import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mobile/features/home/models/driver_home_assignment.dart';
import 'package:mobile/features/home/services/driver_home_service.dart';
import 'package:mobile/features/home/widgets/driver_assignment_card.dart';
import 'package:mobile/features/home/widgets/home_colors.dart';
import 'package:mobile/features/home/widgets/home_header.dart';
import 'package:mobile/features/home/widgets/home_section_header.dart';
import 'package:mobile/utils/app_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({this.repository, super.key});

  final DriverHomeRepository? repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final DriverHomeRepository _homeRepository =
      widget.repository ?? DriverHomeService();
  DriverHomeData? _homeData;
  String? _driverName;
  String? _errorMessage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  Future<void> _loadHomeData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final preferences = await AppPreferences.getInstance();
      final userJson = preferences.getUserJson();
      if (userJson != null) {
        final user = jsonDecode(userJson);
        if (user is! Map<String, dynamic>) {
          throw const FormatException('Thông tin tài khoản không hợp lệ.');
        }
        _driverName = user['fullName'] as String?;
      }

      final homeData = await _homeRepository.loadHomeData();
      if (!mounted) return;
      setState(() {
        _homeData = homeData;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeColors.canvas,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadHomeData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeHeader(
                  email: _driverName,
                  onRefresh: _loadHomeData,
                  refreshing: _isLoading,
                ),
                const SizedBox(height: 24),
                if (_errorMessage != null) ...[
                  _buildErrorMessage(),
                  const SizedBox(height: 20),
                ],
                if (_homeData == null && _isLoading)
                  const _HomeLoadingIndicator()
                else if (_homeData != null) ...[
                  _buildAssignmentSection(
                    title: 'Lời mời giao hàng',
                    assignments: _homeData!.offeredAssignments,
                    isOffer: true,
                  ),
                  const SizedBox(height: 24),
                  _buildAssignmentSection(
                    title: 'Đơn đang thực hiện',
                    assignments: _homeData!.acceptedAssignments,
                    isOffer: false,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAssignmentSection({
    required String title,
    required List<DriverHomeAssignment> assignments,
    required bool isOffer,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(title: title, trailing: 'Mới nhất'),
        const SizedBox(height: 12),
        if (assignments.isEmpty)
          _EmptyAssignmentMessage(isOffer: isOffer)
        else
          ...assignments.map(
            (assignment) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DriverAssignmentCard(
                assignment: assignment,
                isOffer: isOffer,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEEEE),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFC64747), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: Color(0xFF9C3434), fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: _isLoading ? null : _loadHomeData,
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}

class _HomeLoadingIndicator extends StatelessWidget {
  const _HomeLoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 56),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _EmptyAssignmentMessage extends StatelessWidget {
  const _EmptyAssignmentMessage({required this.isOffer});

  final bool isOffer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            isOffer ? Icons.inbox_outlined : Icons.local_shipping_outlined,
            color: HomeColors.muted,
            size: 28,
          ),
          const SizedBox(height: 8),
          Text(
            isOffer
                ? 'Chưa có lời mời giao hàng'
                : 'Chưa có đơn đang thực hiện',
            textAlign: TextAlign.center,
            style: const TextStyle(color: HomeColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
