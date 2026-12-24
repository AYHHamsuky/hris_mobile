import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hris_mobile/core/locale/formats.dart';
import 'package:hris_mobile/features/leave/carryover_note.dart';
import 'package:hris_mobile/features/leave/leave_models.dart';
import 'package:hris_mobile/l10n/generated/app_localizations.dart';

LeaveBalance annualBalance(Map<String, dynamic> carryover) => LeaveBalance.fromJson({
  'leave_type_id': 2,
  'leave_type_name': 'Executive Cadre - Annual Leave',
  'days_allowed': 40,
  'days_taken': 0,
  'days_pending': 0,
  'days_remaining': 40,
  ...carryover,
});

/// Only the app's own strings are loaded: Flutter ships no Material or Cupertino
/// strings for Hausa, and the note needs neither.
Future<void> pumpNote(WidgetTester tester, LeaveBalance balance, {Locale locale = const Locale('en')}) {
  return tester.pumpWidget(
    Localizations(
      locale: locale,
      delegates: const [AppL10n.delegate, DefaultWidgetsLocalizations.delegate],
      child: Directionality(textDirection: TextDirection.ltr, child: CarryoverNote(balance)),
    ),
  );
}

void main() {
  // The app loads its date formats at startup; the note's dates need them too.
  setUpAll(AppFormats.init);

  test('balances from an older server parse with no carryover', () {
    final b = annualBalance({});

    expect(b.carriedOverDays, 0);
    expect(b.carryoverLeft, 0);
    expect(b.carryoverExpiresOn, isNull);
  });

  testWidgets('shows the carried-over days and the deadline before any are used', (tester) async {
    await pumpNote(
      tester,
      annualBalance({
        'carried_over_days': 10,
        'carried_over_from_year': 2026,
        'carryover_left': 10,
        'carryover_expires_on': '2027-03-31',
      }),
    );

    expect(find.text('Includes 10 day(s) carried over from 2026 — use by Mar 31, 2027'), findsOneWidget);
  });

  testWidgets('counts down as carried-over days are used', (tester) async {
    await pumpNote(
      tester,
      annualBalance({
        'carried_over_days': 10,
        'carried_over_from_year': 2026,
        'carryover_left': 4,
        'carryover_expires_on': '2027-03-31',
      }),
    );

    expect(find.text('4 of 10 carried-over day(s) left — use by Mar 31, 2027'), findsOneWidget);
  });

  testWidgets('says how many lapsed after the deadline', (tester) async {
    await pumpNote(
      tester,
      annualBalance({
        'carried_over_days': 10,
        'carried_over_from_year': 2026,
        'carryover_left': 0,
        'carryover_expires_on': '2027-03-31',
        'carryover_expired_days': 6,
      }),
    );

    expect(find.text('6 carried-over day(s) expired on Mar 31, 2027'), findsOneWidget);
  });

  testWidgets('shows nothing without a carryover', (tester) async {
    await pumpNote(tester, annualBalance({}));

    expect(find.byType(Text), findsNothing);
  });

  testWidgets('is translated into Hausa', (tester) async {
    await pumpNote(
      tester,
      annualBalance({
        'carried_over_days': 10,
        'carried_over_from_year': 2026,
        'carryover_left': 10,
        'carryover_expires_on': '2027-03-31',
      }),
      locale: const Locale('ha'),
    );

    expect(find.textContaining('31 Mar 2027'), findsOneWidget);
    expect(find.textContaining('Ya haɗa da kwanaki 10'), findsOneWidget);
  });
}
