import 'package:flutter/material.dart';

class HomeErrorMessage extends StatelessWidget {
  const HomeErrorMessage({
    required this.message,
    required this.onRetry,
    required this.isLoading,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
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
              message,
              style: const TextStyle(color: Color(0xFF9C3434), fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: isLoading ? null : onRetry,
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }
}
