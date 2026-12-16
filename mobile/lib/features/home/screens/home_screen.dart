import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mobile/features/home/models/driver_home_assignment.dart';
import 'package:mobile/features/home/services/driver_home_service.dart';
import 'package:mobile/features/home/widgets/home_assignment_section.dart';
import 'package:mobile/features/home/widgets/home_colors.dart';
import 'package:mobile/features/home/widgets/home_error_message.dart';
import 'package:mobile/features/home/widgets/home_header.dart';
import 'package:mobile/features/home/widgets/home_loading_indicator.dart';
import 'package:mobile/features/home/widgets/home_shipments_button.dart';
import 'package:mobile/features/home/widgets/reject_reason_dialog.dart';
import 'package:mobile/features/auth/screens/profile_screen.dart';
import 'package:mobile/features/shipments/screens/shipment_list_screen.dart';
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
  int? _processingAssignmentId;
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
                  onProfileTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ProfileScreen(),
                      ),
                    );
                  },
                  refreshing: _isLoading,
                ),
                const SizedBox(height: 24),
                HomeShipmentsButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ShipmentListScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                if (_errorMessage != null) ...[
                  HomeErrorMessage(
                    message: _errorMessage!,
                    onRetry: _loadHomeData,
                    isLoading: _isLoading,
                  ),
                  const SizedBox(height: 20),
                ],
                if (_homeData == null && _isLoading)
                  const HomeLoadingIndicator()
                else if (_homeData != null) ...[
                  HomeAssignmentSection(
                    title: 'Lời mời giao hàng',
                    assignments: _homeData!.offeredAssignments,
                    isOffer: true,
                    processingAssignmentId: _processingAssignmentId,
                    onAccept: _respondToAssignment,
                    onReject: _rejectAssignment,
                  ),
                  const SizedBox(height: 24),
                  HomeAssignmentSection(
                    title: 'Đơn đang thực hiện',
                    assignments: _homeData!.acceptedAssignments,
                    isOffer: false,
                    processingAssignmentId: _processingAssignmentId,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _rejectAssignment(DriverHomeAssignment assignment) async {
    final reason = await RejectReasonDialog.show(context);
    if (reason == null || !mounted) return;
    await _respondToAssignment(assignment, rejectionReason: reason);
  }

  Future<void> _respondToAssignment(
    DriverHomeAssignment assignment, {
    String? rejectionReason,
  }) async {
    if (_processingAssignmentId != null) return;

    setState(() {
      _processingAssignmentId = assignment.id;
      _errorMessage = null;
    });

    try {
      if (rejectionReason == null) {
        await _homeRepository.acceptAssignment(assignment.id);
      } else {
        await _homeRepository.rejectAssignment(
          assignmentId: assignment.id,
          shipmentId: assignment.shipment.id,
          reason: rejectionReason,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            rejectionReason == null
                ? 'Đã chấp nhận lời mời giao hàng.'
                : 'Đã từ chối lời mời giao hàng.',
          ),
        ),
      );
      await _loadHomeData();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _processingAssignmentId = null;
        });
      }
    }
  }
}
