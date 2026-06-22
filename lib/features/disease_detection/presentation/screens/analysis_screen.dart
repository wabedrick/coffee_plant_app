import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/disease_detection_providers.dart';
import '../widgets/confidence_bar.dart';
import '../../../../core/providers/firebase_providers.dart';

/// Analysis screen showing the detection results
class AnalysisScreen extends ConsumerStatefulWidget {
  final String imagePath;

  const AnalysisScreen({super.key, required this.imagePath});

  @override
  ConsumerState<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends ConsumerState<AnalysisScreen> {
  bool _isSavingToHistory = false;

  @override
  void initState() {
    super.initState();
    // Trigger detection when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(detectionStateProvider.notifier).detectDisease(widget.imagePath);
      _saveToHistoryWhenReady();
    });
  }

  Future<void> _saveToHistoryWhenReady() async {
    // Wait for detection to complete
    await Future.delayed(const Duration(milliseconds: 500));

    final detectionState = ref.read(detectionStateProvider);
    final user = ref.read(currentUserProvider);

    if (detectionState.result != null && user != null && !_isSavingToHistory) {
      _isSavingToHistory = true;

      // Optional: Upload image to cloud storage
      final storageService = ref.read(storageServiceProvider);
      final uploadResult = await storageService.uploadImage(
        filePath: widget.imagePath,
        userId: user.uid,
      );

      String? imageUrl;
      uploadResult.fold(
        (error) {
          // Continue without cloud URL if upload fails
          debugPrint('Cloud upload failed: $error');
        },
        (url) {
          imageUrl = url;
        },
      );

      // Save to Firestore
      final historyRepo = ref.read(historyRepositoryProvider);
      await historyRepo.saveDetection(
        userId: user.uid,
        imagePath: widget.imagePath,
        imageUrl: imageUrl,
        prediction: detectionState.result!,
      );

      // Log analytics
      final analytics = ref.read(analyticsServiceProvider);
      await analytics.logDetection(
        diseaseName: detectionState.result!.detectedDisease,
        confidence: detectionState.result!.confidence,
        isReliable: detectionState.result!.isReliable,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final detectionState = ref.watch(detectionStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Analysis Results')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Display the captured image
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(widget.imagePath),
                height: 300,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 24),

            // Detection results
            if (detectionState.isLoading)
              const _LoadingCard()
            else if (detectionState.error != null)
              _ErrorCard(error: detectionState.error!)
            else if (detectionState.result != null)
              _ResultsCard(
                result: detectionState.result!,
                onViewDetails: () {
                  ref
                      .read(
                        diseaseInfoProvider(
                          detectionState.result!.detectedDisease,
                        ).future,
                      )
                      .then((disease) {
                        if (disease != null) {
                          context.push('/disease-detail', extra: disease);
                        }
                      });
                },
              ),

            const SizedBox(height: 16),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ref.read(detectionStateProvider.notifier).reset();
                      context.go('/camera');
                    },
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Scan Again'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.go('/');
                    },
                    icon: const Icon(Icons.home),
                    label: const Text('Home'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ========== Loading Card Widget ==========
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Analyzing image...',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 8),
            Text(
              'AI is detecting plant diseases',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== Error Card Widget ==========
class _ErrorCard extends StatelessWidget {
  final String error;

  const _ErrorCard({required this.error});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Detection Failed',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ========== Results Card Widget ==========
class _ResultsCard extends StatelessWidget {
  final dynamic result;
  final VoidCallback onViewDetails;

  const _ResultsCard({required this.result, required this.onViewDetails});

  @override
  Widget build(BuildContext context) {
    final sortedPredictions = result.sortedPredictions;

    return Column(
      children: [
        // Main result card
        Card(
          color: result.isReliable ? Colors.green[50] : Colors.orange[50],
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Icon(
                  result.isReliable ? Icons.check_circle : Icons.warning,
                  color: result.isReliable ? Colors.green : Colors.orange,
                  size: 48,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Detected Disease',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  result.detectedDisease,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Confidence: ${result.confidencePercentage}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: result.isReliable ? Colors.green : Colors.orange,
                  ),
                ),
                if (!result.isReliable) ...[
                  const SizedBox(height: 8),
                  const Text(
                    '⚠️ Low confidence. Consider retaking the image.',
                    style: TextStyle(fontSize: 12, color: Colors.orange),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: onViewDetails,
                  icon: const Icon(Icons.info_outline),
                  label: const Text('View Disease Details'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // All predictions card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'All Predictions',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ...sortedPredictions.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ConfidenceBar(
                      label: entry.key,
                      confidence: entry.value,
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
