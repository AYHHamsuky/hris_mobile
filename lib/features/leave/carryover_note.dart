import 'package:flutter/material.dart';

import '../../core/locale/formats.dart';
import '../../l10n/generated/app_localizations.dart';
import 'leave_models.dart';

/// The line under an annual leave balance about days carried over from last
/// year: how many can still be used and the deadline (31 March), or how many
/// lapsed once it has passed. Nothing is shown for balances with no carryover.
class CarryoverNote extends StatelessWidget {
  const CarryoverNote(this.balance, {super.key});

  final LeaveBalance balance;

  @override
  Widget build(BuildContext context) {
    final b = balance;
    final l = AppL10n.of(context);
    final date = AppFormats.dateString(b.carryoverExpiresOn, context);

    if (b.carryoverLeft > 0) {
      final text = b.carryoverLeft == b.carriedOverDays
          ? l.leaveCarryoverIncludes(b.carriedOverDays, b.carriedOverFromYear ?? '', date)
          : l.leaveCarryoverLeft(b.carryoverLeft, b.carriedOverDays, date);

      return Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          border: Border.all(color: Colors.amber.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.event_busy_outlined, size: 14, color: Colors.amber.shade900),
            const SizedBox(width: 6),
            Expanded(
              child: Text(text, style: TextStyle(fontSize: 11, color: Colors.amber.shade900)),
            ),
          ],
        ),
      );
    }

    if (b.carryoverExpiredDays > 0) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          l.leaveCarryoverExpired(b.carryoverExpiredDays, date),
          style: const TextStyle(fontSize: 11, color: Colors.black54),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
