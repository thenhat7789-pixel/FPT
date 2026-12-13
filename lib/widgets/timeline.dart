import 'package:flutter/material.dart';

import '../core/app_info.dart';
import '../core/formatters.dart';
import '../data/models.dart';

/// Dòng thời gian xử lý đơn / phiếu, dùng chung cho trang tra cứu và quản trị.
class TimelineView extends StatelessWidget {
  const TimelineView({super.key, required this.events});

  final List<TimelineEvent> events;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const Text(
        'Chưa có cập nhật nào.',
        style: TextStyle(color: BrandColor.muted),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < events.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 22,
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == 0 ? BrandColor.orange : BrandColor.blue,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                    if (i != events.length - 1)
                      Container(
                        width: 2,
                        height: 46,
                        color: BrandColor.border,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        events[i].label,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 14),
                      ),
                      if (events[i].note.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          events[i].note,
                          style: const TextStyle(
                              color: BrandColor.ink, fontSize: 13.5),
                        ),
                      ],
                      const SizedBox(height: 3),
                      Text(
                        '${events[i].by} · ${formatDateTime(events[i].at)}',
                        style: const TextStyle(
                            color: BrandColor.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
