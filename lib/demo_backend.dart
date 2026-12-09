// Self-contained interactive demo backend for Owner Trial APK only.
// Never imported by lib/main.dart or shipped in production store builds.
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:strength_studio/api.dart';

class DemoCredentials implements Credentials {
  String? _value;
  @override
  Future<String?> read() async => _value;
  @override
  Future<void> write(String value) async => _value = value;
  @override
  Future<void> delete() async => _value = null;
}

class DemoAccount {
  const DemoAccount({
    required this.id,
    required this.email,
    required this.password,
    required this.role,
    required this.displayName,
    required this.token,
  });

  final String id;
  final String email;
  final String password;
  final String role;
  final String displayName;
  final String token;
}

const demoClientAccount = DemoAccount(
  id: '11111111-1111-4111-8111-111111111111',
  email: 'sara.client@strength-studio.demo',
  password: 'DemoClient2026!',
  role: 'CLIENT',
  displayName: 'Sara Al-Harbi',
  token: 'demo-client-token',
);

const demoCoachAccount = DemoAccount(
  id: '22222222-2222-4222-8222-222222222222',
  email: 'layla.coach@strength-studio.demo',
  password: 'DemoCoach2026!',
  role: 'COACH',
  displayName: 'Coach Layla',
  token: 'demo-coach-token',
);

/// Stateful in-memory HTTP client simulating full Strength Studio Client & Coach
/// business scenarios with zero network I/O.
class DemoHttpClient extends http.BaseClient {
  DemoHttpClient();

  String _locale = 'en';
  bool _emailEnabled = true;
  int _seq = 100;

  final List<Map<String, Object?>> _clientBookings = [
    {
      'id': 'b1111111-1111-4111-8111-111111111111',
      'sessionTypeName': 'Strength Training (1-on-1)',
      'startsAt': '2026-12-10T15:00:00Z',
      'coachName': 'Coach Layla',
      'status': 'CONFIRMED',
      'attendanceStatus': 'NOT_VERIFIED',
    },
    {
      'id': 'b2222222-2222-4222-8222-222222222222',
      'sessionTypeName': 'Mobility & Core',
      'startsAt': '2026-12-06T14:00:00Z',
      'coachName': 'Coach Layla',
      'status': 'CONFIRMED',
      'attendanceStatus': 'VERIFIED',
      'attendanceOutcome': 'ATTENDED',
    },
  ];

  final List<Map<String, Object?>> _clientChanges = [
    {
      'id': 'c1111111-1111-4111-8111-111111111111',
      'kind': 'RESCHEDULE',
      'status': 'PENDING',
      'reason': 'Requested evening slot after work',
      'sourceStartsAt': '2026-12-10T15:00:00Z',
      'targetStartsAt': '2026-12-12T17:00:00Z',
    },
  ];

  final List<Map<String, Object?>> _refunds = [
    {
      'id': 'r1111111-1111-4111-8111-111111111111',
      'bucket': 'UNAPPLIED',
      'requestedAmount': '150.00',
      'status': 'REQUESTED',
      'reason': 'Overpayment on installment 1',
      'createdAt': '2026-12-05T10:30:00Z',
    },
  ];

  final List<Map<String, Object?>> _clientNotifications = [
    {
      'id': 'n1111111-1111-4111-8111-111111111111',
      'category': 'BOOKING',
      'resourceId': 'b1111111-1111-4111-8111-111111111111',
      'title': 'Booking confirmed',
      'text': 'Your Strength Training session with Coach Layla is confirmed.',
      'readAt': null,
      'createdAt': '2026-12-08T12:00:00Z',
    },
    {
      'id': 'n2222222-2222-4222-8222-222222222222',
      'category': 'ATTENDANCE',
      'resourceId': 'b2222222-2222-4222-8222-222222222222',
      'title': 'Attendance verified',
      'text':
          'Your Mobility & Core attendance was verified (1 session deducted).',
      'readAt': '2026-12-07T09:00:00Z',
      'createdAt': '2026-12-06T18:00:00Z',
    },
  ];

  final List<Map<String, Object?>> _coachNotifications = [
    {
      'id': 'cn111111-1111-4111-8111-111111111111',
      'category': 'COACH_RETURN',
      'resourceId': 's1111111-1111-4111-8111-111111111111',
      'title': 'Attendance returned for review',
      'text':
          'Admin returned Nora Al-Qahtani attendance for revision before verification.',
      'readAt': null,
      'createdAt': '2026-12-08T11:30:00Z',
    },
  ];

  final List<Map<String, Object?>> _roster = [
    {
      'bookingId': 'rb111111-1111-4111-8111-111111111111',
      'clientDisplayName': 'Sara Al-Harbi',
      'bookingStatus': 'CONFIRMED',
      'reviewStatus': 'UNSUBMITTED',
      'revision': 0,
      'outcome': null,
    },
    {
      'bookingId': 'rb222222-2222-4222-8222-222222222222',
      'clientDisplayName': 'Nora Al-Qahtani',
      'bookingStatus': 'CONFIRMED',
      'reviewStatus': 'RETURNED',
      'revision': 2,
      'outcome': 'ATTENDED',
    },
    {
      'bookingId': 'rb333333-3333-4333-8333-333333333333',
      'clientDisplayName': 'Maha Al-Otaibi',
      'bookingStatus': 'CONFIRMED',
      'reviewStatus': 'VERIFIED',
      'revision': 1,
      'outcome': 'ATTENDED',
    },
  ];

  DemoAccount? _actorFrom(http.BaseRequest req) {
    final auth = req.headers['authorization'] ?? req.headers['Authorization'] ?? '';
    if (auth.contains(demoClientAccount.token)) return demoClientAccount;
    if (auth.contains(demoCoachAccount.token)) return demoCoachAccount;
    return null;
  }

  http.StreamedResponse _json(Object? body, [int status = 200]) {
    final bytes = status == 204
        ? const <int>[]
        : utf8.encode(jsonEncode(body));
    return http.StreamedResponse(
      Stream<List<int>>.value(bytes),
      status,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final path = request.url.path.replaceFirst(RegExp(r'^/api/v1/'), '');
    final method = request.method.toUpperCase();
    Map<String, dynamic> body = {};
    if (request is http.Request && request.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(request.body);
        if (decoded is Map<String, dynamic>) body = decoded;
      } catch (_) {}
    }

    if (path == 'health' || path == 'health/ready') {
      return _json({'status': 'ok', 'mode': 'owner-trial-demo'});
    }

    if (path == 'auth/login' && method == 'POST') {
      final email = (body['email'] ?? '').toString().trim().toLowerCase();
      final password = (body['password'] ?? '').toString();
      for (final acc in [demoClientAccount, demoCoachAccount]) {
        if (acc.email == email && acc.password == password) {
          return _json({
            'accessToken': acc.token,
            'refreshToken': '${acc.token}-refresh',
            'expiresIn': 3600,
            'refreshExpiresAt': '2027-01-01T00:00:00Z',
          });
        }
      }
      return _json({'code': 'INVALID_CREDENTIALS'}, 401);
    }

    if (path == 'auth/refresh' && method == 'POST') {
      final rt = (body['refreshToken'] ?? '').toString();
      for (final acc in [demoClientAccount, demoCoachAccount]) {
        if (rt == '${acc.token}-refresh') {
          return _json({
            'accessToken': acc.token,
            'refreshToken': rt,
            'expiresIn': 3600,
            'refreshExpiresAt': '2027-01-01T00:00:00Z',
          });
        }
      }
      return _json({'code': 'UNAUTHENTICATED'}, 401);
    }

    if (path == 'auth/logout' && method == 'POST') {
      return _json(null, 204);
    }

    if (path == 'auth/register' && method == 'POST') {
      return _json({'accepted': true}, 202);
    }

    if (path == 'auth/request-password-reset' && method == 'POST') {
      return _json({'accepted': true}, 202);
    }

    final actor = _actorFrom(request);
    if (actor == null) return _json({'code': 'UNAUTHENTICATED'}, 401);

    if (path == 'me') {
      return _json({
        'id': actor.id,
        'email': actor.email,
        'role': actor.role,
        'displayName': actor.displayName,
      });
    }

    if (path == 'me/client-profile') {
      return _json({
        'id': actor.id,
        'displayName': actor.displayName,
        'email': actor.email,
      });
    }

    if (path == 'me/account-deletion-request' && method == 'POST') {
      return _json({'status': 'REQUESTED'}, 201);
    }

    if (path == 'notifications/preferences') {
      if (method == 'PUT') {
        _locale = (body['locale'] ?? _locale).toString();
        _emailEnabled = body['emailEnabled'] == true;
        return _json(null, 204);
      }
      return _json({
        'locale': _locale,
        'emailEnabled': _emailEnabled,
        'emailDelivery': 'SMTP',
      });
    }

    if (path == 'notifications') {
      final list = actor.role == 'COACH'
          ? _coachNotifications
          : _clientNotifications;
      final unreadOnly = request.url.queryParameters['unread'] == 'true';
      final filtered = unreadOnly
          ? list.where((n) => n['readAt'] == null).toList()
          : list;
      final unreadCount = list.where((n) => n['readAt'] == null).length;
      return _json({
        'items': filtered,
        'unreadCount': unreadCount,
        'nextCursor': null,
      });
    }

    if (path.startsWith('notifications/') && path.endsWith('/read')) {
      final id = path.split('/')[1];
      final list = actor.role == 'COACH'
          ? _coachNotifications
          : _clientNotifications;
      final markRead = body['read'] != false;
      for (final n in list) {
        if (n['id'] == id) {
          n['readAt'] = markRead ? DateTime.now().toUtc().toIso8601String() : null;
        }
      }
      return _json(null, 204);
    }

    // --- CLIENT ENDPOINTS ---
    if (path == 'entitlements/memberships') {
      return _json({
        'items': [
          {
            'id': 'm1111111-1111-4111-8111-111111111111',
            'packageName': '12-Session Strength Pack',
            'kind': 'SESSION',
            'status': 'ACTIVE',
            'validFrom': '2026-11-15',
            'validThrough': '2027-01-15',
            'balance': 8,
            'usedSessions': 4,
            'allowance': 12,
            'usableSessions': 8,
          },
          {
            'id': 'm2222222-2222-4222-8222-222222222222',
            'packageName': '30-Day Studio Access',
            'kind': 'TIME',
            'status': 'ACTIVE',
            'validFrom': '2026-12-01',
            'validThrough': '2026-12-31',
          },
        ],
        'nextCursor': null,
      });
    }

    if (path.startsWith('entitlements/memberships/')) {
      return _json({
        'id': 'm1111111-1111-4111-8111-111111111111',
        'packageName': '12-Session Strength Pack',
        'kind': 'SESSION',
        'status': 'ACTIVE',
        'validFrom': '2026-11-15',
        'validThrough': '2027-01-15',
        'balance': 8,
        'usedSessions': 4,
        'allowance': 12,
        'usableSessions': 8,
        'entries': [
          {
            'id': 'e1111111-1111-4111-8111-111111111111',
            'kind': 'INITIAL_GRANT',
            'delta': 12,
            'createdAt': '2026-11-15T08:00:00Z',
          },
          {
            'id': 'e2222222-2222-4222-8222-222222222222',
            'kind': 'CONSUMPTION',
            'delta': -1,
            'createdAt': '2026-12-06T18:00:00Z',
          },
        ],
        'nextCursor': null,
      });
    }

    if (path == 'client-workflows/bookings') {
      if (method == 'POST') {
        final newId = 'b-demo-${++_seq}';
        _clientBookings.insert(0, {
          'id': newId,
          'sessionTypeName': 'Strength Training (1-on-1)',
          'startsAt': '2026-12-12T17:00:00Z',
          'coachName': 'Coach Layla',
          'status': 'PENDING_APPROVAL',
          'attendanceStatus': 'NOT_VERIFIED',
        });
        return _json({'bookingId': newId, 'status': 'PENDING_APPROVAL'}, 201);
      }
      return _json({'items': _clientBookings, 'nextCursor': null});
    }

    if (path.startsWith('client-workflows/bookings/') && method == 'POST') {
      final kind = path.endsWith('/cancel') ? 'CANCEL' : 'RESCHEDULE';
      _clientChanges.insert(0, {
        'id': 'c-demo-${++_seq}',
        'kind': kind,
        'status': 'PENDING',
        'reason': (body['reason'] ?? 'Requested in demo').toString(),
        'sourceStartsAt': '2026-12-10T15:00:00Z',
        'targetStartsAt': '2026-12-12T17:00:00Z',
      });
      return _json({'status': 'PENDING'}, 201);
    }

    if (path == 'client-workflows/sessions') {
      return _json({
        'items': [
          {
            'id': 's1111111-1111-4111-8111-111111111111',
            'sessionTypeName': 'Strength Training (1-on-1)',
            'startsAt': '2026-12-12T17:00:00Z',
            'coachName': 'Coach Layla',
            'availableSeats': 2,
          },
          {
            'id': 's2222222-2222-4222-8222-222222222222',
            'sessionTypeName': 'Mobility & Core',
            'startsAt': '2026-12-13T15:00:00Z',
            'coachName': 'Coach Layla',
            'availableSeats': 4,
          },
        ],
        'nextCursor': null,
      });
    }

    if (path.startsWith('client-workflows/sessions/') &&
        path.endsWith('/memberships')) {
      return _json({
        'items': [
          {
            'membershipId': 'm1111111-1111-4111-8111-111111111111',
            'packageLabel': '12-Session Strength Pack',
            'validFrom': '2026-11-15',
            'validThrough': '2027-01-15',
            'eligible': true,
          },
        ],
      });
    }

    if (path == 'client-workflows/changes') {
      return _json({'items': _clientChanges, 'nextCursor': null});
    }

    if (path == 'finance/purchases') {
      return _json({
        'businessDate': '2026-12-09',
        'items': [
          {
            'id': 'p1111111-1111-4111-8111-111111111111',
            'packageName': '12-Session Strength Pack',
            'currency': 'SAR',
            'originalAmount': '2400.00',
            'obligationAmount': '2400.00',
            'settledAmount': '1200.00',
            'outstandingAmount': '1200.00',
            'overdueAmount': '0.00',
          },
        ],
        'nextCursor': null,
      });
    }

    if (path.startsWith('finance/purchases/')) {
      return _json({
        'id': 'p1111111-1111-4111-8111-111111111111',
        'packageName': '12-Session Strength Pack',
        'currency': 'SAR',
        'originalAmount': '2400.00',
        'obligationAmount': '2400.00',
        'settledAmount': '1200.00',
        'outstandingAmount': '1200.00',
        'overdueAmount': '0.00',
        'installments': [
          {
            'sequence': 1,
            'originalDueOn': '2026-11-15',
            'effectiveDueOn': '2026-11-15',
            'scheduledAmount': '1200.00',
            'obligationAmount': '1200.00',
            'paidAmount': '1200.00',
            'outstandingAmount': '0.00',
            'status': 'PAID',
          },
          {
            'sequence': 2,
            'originalDueOn': '2026-12-20',
            'effectiveDueOn': '2026-12-20',
            'scheduledAmount': '1200.00',
            'obligationAmount': '1200.00',
            'paidAmount': '0.00',
            'outstandingAmount': '1200.00',
            'status': 'DUE',
          },
        ],
        'allocations': [
          {
            'id': 'a1111111-1111-4111-8111-111111111111',
            'amount': '1200.00',
            'installmentId': 'inst-1',
            'createdAt': '2026-11-15T09:00:00Z',
          },
        ],
        'settlementAdjustments': [],
        'nextCursor': null,
      });
    }

    if (path == 'finance/payments') {
      return _json({
        'items': [
          {
            'id': 'pay11111-1111-4111-8111-111111111111',
            'amount': '1350.00',
            'availableAmount': '150.00',
            'status': 'AUTHORIZED',
            'authorized': true,
            'method': 'MADA',
            'receivedAt': '2026-11-15T08:45:00Z',
          },
        ],
        'nextCursor': null,
      });
    }

    if (path == 'finance/credit-lots') {
      return _json({
        'items': [
          {
            'id': 'cl111111-1111-4111-8111-111111111111',
            'kind': 'CASH',
            'balanceAmount': '100.00',
            'createdAt': '2026-11-20T10:00:00Z',
          },
        ],
        'nextCursor': null,
      });
    }

    if (path == 'finance/refunds') {
      if (method == 'POST') {
        final newId = 'r-demo-${++_seq}';
        _refunds.insert(0, {
          'id': newId,
          'bucket': (body['bucket'] ?? 'UNAPPLIED').toString(),
          'requestedAmount': (body['amount'] ?? '50.00').toString(),
          'status': 'REQUESTED',
          'reason': (body['reason'] ?? 'Demo refund request').toString(),
          'createdAt': DateTime.now().toUtc().toIso8601String(),
        });
        return _json({'refundId': newId, 'status': 'REQUESTED'}, 201);
      }
      return _json({'items': _refunds, 'nextCursor': null});
    }

    // --- COACH ENDPOINTS ---
    if (path == 'coach-assignments') {
      return _json({
        'items': [
          {
            'client': {'displayName': 'Sara Al-Harbi'},
            'assignedAt': '2026-11-15T08:00:00Z',
          },
          {
            'client': {'displayName': 'Nora Al-Qahtani'},
            'assignedAt': '2026-11-20T09:00:00Z',
          },
          {
            'client': {'displayName': 'Maha Al-Otaibi'},
            'assignedAt': '2026-12-01T10:00:00Z',
          },
        ],
        'nextCursor': null,
      });
    }

    if (path == 'scheduling/my-sessions') {
      return _json({
        'items': [
          {
            'id': 's1111111-1111-4111-8111-111111111111',
            'sessionTypeName': 'Strength Training (1-on-1)',
            'startsAt': '2026-12-08T15:00:00Z',
            'status': 'SCHEDULED',
          },
          {
            'id': 's2222222-2222-4222-8222-222222222222',
            'sessionTypeName': 'Mobility & Core',
            'startsAt': '2026-12-09T17:00:00Z',
            'status': 'SCHEDULED',
          },
        ],
        'nextCursor': null,
      });
    }

    if (path.startsWith('attendance/sessions/') && path.endsWith('/submit')) {
      final entries = (body['entries'] as List<dynamic>?) ?? const [];
      for (final raw in entries) {
        if (raw is Map<String, dynamic>) {
          final bId = raw['bookingId'];
          final outcome = raw['outcome'] ?? 'ATTENDED';
          for (final item in _roster) {
            if (item['bookingId'] == bId) {
              item['reviewStatus'] = 'SUBMITTED';
              item['outcome'] = outcome;
              item['revision'] = ((item['revision'] as int?) ?? 0) + 1;
            }
          }
        }
      }
      return _json({'submitted': entries.length}, 200);
    }

    if (path.startsWith('attendance/sessions/') && path.endsWith('/reaffirm')) {
      final parts = path.split('/');
      final bId = parts.length >= 5 ? parts[4] : '';
      final outcome = (body['outcome'] ?? 'ATTENDED').toString();
      for (final item in _roster) {
        if (item['bookingId'] == bId) {
          item['reviewStatus'] = 'SUBMITTED';
          item['outcome'] = outcome;
          item['revision'] = ((item['revision'] as int?) ?? 0) + 1;
        }
      }
      return _json({'status': 'SUBMITTED'}, 200);
    }

    if (path.startsWith('attendance/sessions/') &&
        path.contains('/participants/')) {
      return _json({
        'items': [
          {
            'id': 'rev-demo-2',
            'revision': 2,
            'outcome': 'ATTENDED',
            'submittedAt': '2026-12-08T16:00:00Z',
            'reviewDecision': {
              'id': 'ret-demo-1',
              'reason':
                  'Please confirm session arrival time before Admin verification.',
            },
            'verification': null,
          },
        ],
        'nextCursor': null,
      });
    }

    if (path.startsWith('attendance/sessions/')) {
      final sessionId = path.split('/')[2];
      return _json({
        'session': {
          'id': sessionId,
          'sessionTypeName': 'Strength Training (1-on-1)',
          'startsAt': '2026-12-08T15:00:00Z',
          'revision': 3,
          'cancelledAt': null,
          'served': null,
        },
        'serverTime': '2026-12-09T12:00:00Z',
        'submissionEnabled': true,
        'items': _roster,
        'nextCursor': null,
      });
    }

    if (path == 'coach/commissions') {
      return _json({
        'items': [
          {
            'id': 'com11111-1111-4111-8111-111111111111',
            'currency': 'SAR',
            'amount': '650.00',
            'paidAmount': '400.00',
            'outstandingAmount': '250.00',
            'status': 'PARTIALLY_PAID',
            'periodLabel': 'December 2026',
            'createdAt': '2026-12-05T12:00:00Z',
          },
        ],
        'nextCursor': null,
      });
    }

    if (path.startsWith('coach/commissions/') && path.endsWith('/payments')) {
      return _json({
        'items': [
          {
            'id': 'cpay1111-1111-4111-8111-111111111111',
            'amount': '400.00',
            'method': 'BANK_TRANSFER',
            'paidAt': '2026-12-06T10:00:00Z',
          },
        ],
        'nextCursor': null,
      });
    }

    if (path.startsWith('coach/commissions/')) {
      return _json({
        'id': 'com11111-1111-4111-8111-111111111111',
        'currency': 'SAR',
        'amount': '650.00',
        'paidAmount': '400.00',
        'outstandingAmount': '250.00',
        'status': 'PARTIALLY_PAID',
        'periodLabel': 'December 2026',
        'createdAt': '2026-12-05T12:00:00Z',
      });
    }

    return _json({'items': [], 'nextCursor': null});
  }
}
