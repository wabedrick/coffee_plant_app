import 'package:firebase_analytics/firebase_analytics.dart';

/// Analytics service for Firebase Analytics events
class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// Get analytics observer for navigation tracking
  FirebaseAnalyticsObserver getAnalyticsObserver() {
    return FirebaseAnalyticsObserver(analytics: _analytics);
  }

  /// Log screen view
  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  /// Log detection event
  Future<void> logDetection({
    required String diseaseName,
    required double confidence,
    required bool isReliable,
  }) async {
    await _analytics.logEvent(
      name: 'disease_detection',
      parameters: {
        'disease_name': diseaseName,
        'confidence': confidence,
        'is_reliable': isReliable,
      },
    );
  }

  /// Log authentication event
  Future<void> logLogin(String method) async {
    await _analytics.logLogin(loginMethod: method);
  }

  /// Log sign up event
  Future<void> logSignUp(String method) async {
    await _analytics.logSignUp(signUpMethod: method);
  }

  /// Log image capture
  Future<void> logImageCapture(String source) async {
    await _analytics.logEvent(
      name: 'image_capture',
      parameters: {
        'source': source, // 'camera' or 'gallery'
      },
    );
  }

  /// Log disease detail view
  Future<void> logDiseaseDetailView(String diseaseName) async {
    await _analytics.logEvent(
      name: 'disease_detail_view',
      parameters: {'disease_name': diseaseName},
    );
  }

  /// Log history view
  Future<void> logHistoryView() async {
    await _analytics.logEvent(name: 'history_view');
  }

  /// Log error
  Future<void> logError(String errorType, String errorMessage) async {
    await _analytics.logEvent(
      name: 'error_occurred',
      parameters: {'error_type': errorType, 'error_message': errorMessage},
    );
  }

  /// Log share event
  Future<void> logShare(String contentType) async {
    await _analytics.logShare(
      contentType: contentType,
      itemId: 'detection_result',
      method: 'app_share',
    );
  }

  /// Set user properties
  Future<void> setUserProperties({
    required String userId,
    String? userType,
  }) async {
    await _analytics.setUserId(id: userId);
    if (userType != null) {
      await _analytics.setUserProperty(name: 'user_type', value: userType);
    }
  }
}
