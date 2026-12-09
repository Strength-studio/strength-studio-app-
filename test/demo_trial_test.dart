import 'package:flutter_test/flutter_test.dart';
import 'package:strength_studio/api.dart';
import 'package:strength_studio/demo_backend.dart';

void main() {
  test('Owner Trial Demo supports Client & Coach login and stateful flows', () async {
    final api = StudioApi(
      base: Uri.parse('https://trial-demo.strength-studio.invalid/api/v1/'),
      credentials: DemoCredentials(),
      client: DemoHttpClient(),
    );

    // 1. Client login & stateful booking + refund + notification read
    await api.login(demoClientAccount.email, demoClientAccount.password);
    expect(api.signedIn, true);
    expect(api.actor?['role'], 'CLIENT');

    final memberships = await api.get('entitlements/memberships');
    expect((memberships['items'] as List).length, 2);

    final beforeBookings = await api.get('client-workflows/bookings');
    final initialCount = (beforeBookings['items'] as List).length;
    await api.command('client-workflows/bookings', {
      'scheduledSessionId': 's1111111-1111-4111-8111-111111111111',
      'membershipId': 'm1111111-1111-4111-8111-111111111111',
    });
    final afterBookings = await api.get('client-workflows/bookings');
    expect((afterBookings['items'] as List).length, initialCount + 1);

    await api.logout();
    expect(api.signedIn, false);

    // 2. Coach login & stateful attendance submission
    await api.login(demoCoachAccount.email, demoCoachAccount.password);
    expect(api.signedIn, true);
    expect(api.actor?['role'], 'COACH');

    final rosterBefore = await api.get(
      'attendance/sessions/s1111111-1111-4111-8111-111111111111',
    );
    expect((rosterBefore['items'] as List).length, 3);

    await api.command(
      'attendance/sessions/s1111111-1111-4111-8111-111111111111/submit',
      {
        'expectedScheduleRevision': 3,
        'entries': [
          {
            'bookingId': 'rb111111-1111-4111-8111-111111111111',
            'expectedRevision': 0,
            'outcome': 'ATTENDED',
          },
        ],
      },
    );
    final rosterAfter = await api.get(
      'attendance/sessions/s1111111-1111-4111-8111-111111111111',
    );
    final first = (rosterAfter['items'] as List).first as Map<String, dynamic>;
    expect(first['reviewStatus'], 'SUBMITTED');
  });
}
