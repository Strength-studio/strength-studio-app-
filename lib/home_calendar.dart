import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'design_system.dart';
import 'records.dart';
import 'strings.dart';

/// Compact 7-day upcoming-sessions calendar gadget for Client and Coach home screens.
/// Uses live backend scheduling/booking endpoints only — zero hardcoded demo data.
class StudioHomeCalendar extends StatefulWidget {
  const StudioHomeCalendar({
    super.key,
    required this.api,
    required this.copy,
    required this.isCoach,
    this.onOpenSession,
  });

  final StudioApi api;
  final Copy copy;
  final bool isCoach;
  final ValueChanged<Json>? onOpenSession;

  @override
  State<StudioHomeCalendar> createState() => _StudioHomeCalendarState();
}

class _StudioHomeCalendarState extends State<StudioHomeCalendar> {
  late DateTime weekStart = _riyadhDay(DateTime.now());
  late DateTime selectedDay = _riyadhDay(DateTime.now());
  List<Json> items = const [];
  var loading = true;
  Object? error;

  static DateTime _riyadhDay(DateTime dt) {
    final r = dt.toUtc().add(const Duration(hours: 3));
    return DateTime.utc(r.year, r.month, r.day);
  }

  static DateTime? _itemDay(Json item) {
    final raw = item['startsAt'] ?? item['sessionStartsAt'];
    if (raw == null) return null;
    try {
      return _riyadhDay(DateTime.parse(raw.toString()));
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final from = weekStart.subtract(const Duration(hours: 3));
      final until = from.add(const Duration(days: 7));
      final path = widget.isCoach
          ? 'scheduling/my-sessions?from=${Uri.encodeComponent(formatApiInstant(from))}&until=${Uri.encodeComponent(formatApiInstant(until))}&limit=50'
          : 'client-workflows/bookings?limit=50';
      final data = await widget.api.get(path);
      final raw = (data is Map && data['items'] is List)
          ? (data['items'] as List).whereType<Map>().map(
              (e) => Map<String, dynamic>.from(e),
            )
          : const <Json>[];
      if (mounted) {
        setState(() {
          items = raw.toList();
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e;
          loading = false;
        });
      }
    }
  }

  void _shiftWeek(int deltaDays) {
    setState(() {
      weekStart = weekStart.add(Duration(days: deltaDays));
      selectedDay = weekStart;
    });
    _load();
  }

  String _weekdayShort(DateTime day) {
    const en = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const ar = ['إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت', 'أحد'];
    return widget.copy.ar ? ar[day.weekday - 1] : en[day.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.copy;
    final today = _riyadhDay(DateTime.now());
    final days = [for (var i = 0; i < 7; i++) weekStart.add(Duration(days: i))];
    final markedDays = <DateTime>{
      for (final item in items)
        if (_itemDay(item) != null) _itemDay(item)!,
    };
    final dayItems = [
      for (final item in items)
        if (_itemDay(item) == selectedDay) item,
    ];

    return StudioCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  c.t('Upcoming schedule', 'الجدول القادم'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: c.t('Previous week', 'الأسبوع السابق'),
                onPressed: loading ? null : () => _shiftWeek(-7),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                tooltip: c.t('Next week', 'الأسبوع القادم'),
                onPressed: loading ? null : () => _shiftWeek(7),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: StudioTokens.sm),
          Row(
            children: [
              for (final day in days)
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(
                      StudioTokens.fieldRadius,
                    ),
                    onTap: () => setState(() => selectedDay = day),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: StudioTokens.sm,
                      ),
                      decoration: BoxDecoration(
                        color: day == selectedDay
                            ? StudioTokens.charcoal
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(
                          StudioTokens.fieldRadius,
                        ),
                        border: day == today && day != selectedDay
                            ? Border.all(color: StudioTokens.primary)
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _weekdayShort(day),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              color: day == selectedDay
                                  ? StudioTokens.surface
                                  : StudioTokens.secondaryInk,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: day == selectedDay
                                  ? StudioTokens.surface
                                  : StudioTokens.charcoal,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: markedDays.contains(day)
                                  ? (day == selectedDay
                                        ? StudioTokens.surface
                                        : StudioTokens.primary)
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: StudioTokens.md),
          if (loading)
            StudioLoading(label: c.t('Loading schedule…', 'جارٍ تحميل الجدول…'))
          else if (error != null)
            StudioNotice(
              message: c.error(error!),
              tone: StudioTone.error,
              action: TextButton(
                onPressed: _load,
                child: Text(c.t('Retry', 'إعادة المحاولة')),
              ),
            )
          else if (dayItems.isEmpty)
            Text(
              c.t(
                'No sessions scheduled for this day.',
                'لا توجد جلسات مجدولة لهذا اليوم.',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
            for (final item in dayItems)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${item['sessionTypeName'] ?? c.t('Session', 'جلسة')}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                subtitle: Text(
                  [
                    studioTime(item['startsAt'] ?? item['sessionStartsAt']),
                    if ((item['coachName'] ?? '').toString().isNotEmpty)
                      '${item['coachName']}',
                  ].join(' · '),
                ),
                trailing: item['status'] != null
                    ? StudioStatus(value: item['status'], copy: c)
                    : null,
                onTap: widget.onOpenSession == null
                    ? null
                    : () => widget.onOpenSession!(item),
              ),
        ],
      ),
    );
  }
}
