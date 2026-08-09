import 'package:krishinetra/features/recommendation/domain/models/soil_models.dart';

/// In-memory history of saved soil assessments. In-memory only in this
/// build — it survives in-app navigation but resets on a full page
/// reload; swapping this for local persistent storage (e.g. Hive or
/// `shared_preferences`) is the natural next step for durable history.
final class SoilReportHistoryStore {
  final List<SoilHealthAssessment> _reports = [];

  List<SoilHealthAssessment> get reports => List.unmodifiable(_reports);

  void add(SoilHealthAssessment assessment) {
    _reports.insert(0, assessment);
  }

  void clear() => _reports.clear();
}

/// App-wide singleton.
final SoilReportHistoryStore reportHistoryStore = SoilReportHistoryStore();
