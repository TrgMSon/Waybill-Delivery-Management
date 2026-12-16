import 'package:flutter/material.dart';

import '../models/driver_home_assignment.dart';
import 'driver_assignment_card.dart';
import 'home_colors.dart';
import 'home_section_header.dart';

class HomeAssignmentSection extends StatelessWidget {
  const HomeAssignmentSection({
    required this.title,
    required this.assignments,
    required this.isOffer,
    this.processingAssignmentId,
    this.onAccept,
    this.onReject,
    super.key,
  });

  final String title;
  final List<DriverHomeAssignment> assignments;
  final bool isOffer;
  final int? processingAssignmentId;
  final ValueChanged<DriverHomeAssignment>? onAccept;
  final ValueChanged<DriverHomeAssignment>? onReject;

  @override
  Widget build(BuildContext context) {
    final accept = onAccept;
    final reject = onReject;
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
                actionsDisabled: processingAssignmentId != null,
                isSubmitting: processingAssignmentId == assignment.id,
                onAccept: accept == null ? null : () => accept(assignment),
                onReject: reject == null ? null : () => reject(assignment),
              ),
            ),
          ),
      ],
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
