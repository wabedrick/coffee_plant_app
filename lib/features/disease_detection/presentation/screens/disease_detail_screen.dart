import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/entities/disease_entity.dart';

/// Disease detail screen showing information about a specific disease
class DiseaseDetailScreen extends StatelessWidget {
  final DiseaseEntity? disease;

  const DiseaseDetailScreen({super.key, this.disease});

  @override
  Widget build(BuildContext context) {
    if (disease == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Disease Details')),
        body: const Center(child: Text('No disease information available')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(disease!.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Download PDF',
            onPressed: () => _downloadDiseasePdf(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (disease!.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  disease!.imageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 200,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image_not_supported, size: 50),
                    );
                  },
                ),
              ),
            const SizedBox(height: 24),

            _buildSection('Description', disease!.description),
            const SizedBox(height: 24),

            _buildSection(
              'Severity',
              disease!.severity,
              color: _getSeverityColor(disease!.severity),
            ),
            const SizedBox(height: 24),

            _buildListSection('Symptoms', disease!.symptoms),
            const SizedBox(height: 24),

            _buildListSection('Treatments', disease!.treatments),
            if (disease!.resources.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildResourceLinks(context, disease!.resources),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _downloadDiseasePdf(BuildContext context) async {
    if (disease == null) return;

    try {
      final baseFont = await PdfGoogleFonts.openSansRegular();
      final boldFont = await PdfGoogleFonts.openSansSemiBold();
      final italicFont = await PdfGoogleFonts.openSansItalic();
      final boldItalicFont = await PdfGoogleFonts.openSansSemiBoldItalic();

      final doc = pw.Document();
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(
            base: baseFont,
            bold: boldFont,
            italic: italicFont,
            boldItalic: boldItalicFont,
          ),
          build: (pw.Context pdfContext) => [
            pw.Text(
              disease!.name,
              style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              'Description',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            pw.Text(disease!.description, style: pw.TextStyle(fontSize: 12)),
            pw.SizedBox(height: 16),
            pw.Text(
              'Severity: ${disease!.severity}',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: _pdfSeverityColor(disease!.severity),
              ),
            ),
            pw.SizedBox(height: 16),
            if (disease!.symptoms.isNotEmpty)
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Symptoms',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  ...disease!.symptoms.map(
                    (symptom) => pw.Bullet(
                      text: symptom,
                      style: pw.TextStyle(fontSize: 12),
                    ),
                  ),
                  pw.SizedBox(height: 16),
                ],
              ),
            if (disease!.treatments.isNotEmpty)
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Treatments',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  ...disease!.treatments.map(
                    (treatment) => pw.Bullet(
                      text: treatment,
                      style: pw.TextStyle(fontSize: 12),
                    ),
                  ),
                  pw.SizedBox(height: 16),
                ],
              ),
            if (disease!.resources.isNotEmpty)
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Further Reading',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  ...disease!.resources.map(
                    (resource) => pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 4),
                      child: pw.UrlLink(
                        destination: resource,
                        child: pw.Text(
                          resource,
                          style: pw.TextStyle(
                            fontSize: 12,
                            color: PdfColor.fromHex('#1E88E5'),
                            decoration: pw.TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 16),
                ],
              ),
            pw.Divider(),
            pw.SizedBox(height: 8),
            pw.Text(
              'Generated by the Coffee Plant Disease Detection App',
              style: pw.TextStyle(
                fontSize: 10,
                color: PdfColor.fromHex('#757575'),
              ),
            ),
          ],
        ),
      );

      final filename =
          '${disease!.name.replaceAll(' ', '_').toLowerCase()}_details.pdf';
      final bytes = await doc.save();
      await Printing.sharePdf(bytes: bytes, filename: filename);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to generate PDF: $e')));
    }
  }

  PdfColor _pdfSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
      case 'severe':
        return PdfColors.red;
      case 'medium':
      case 'moderate':
        return PdfColors.orange;
      case 'low':
      case 'mild':
        return PdfColor.fromHex('#FBC02D');
      default:
        return PdfColor.fromHex('#757575');
    }
  }

  Widget _buildSection(String title, String content, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(content, style: TextStyle(fontSize: 16, color: color)),
      ],
    );
  }

  Widget _buildListSection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(left: 16, top: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ', style: TextStyle(fontSize: 16)),
                Expanded(
                  child: Text(item, style: const TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResourceLinks(BuildContext context, List<String> resources) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Further Reading',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...resources.map(
          (url) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: InkWell(
              onTap: () => _openResourceLink(context, url),
              child: Row(
                children: [
                  const Icon(Icons.open_in_new, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      url,
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
      case 'severe':
        return Colors.red;
      case 'medium':
      case 'moderate':
        return Colors.orange;
      case 'low':
      case 'mild':
        return Colors.yellow[700]!;
      default:
        return Colors.grey;
    }
  }

  Future<void> _openResourceLink(BuildContext context, String url) async {
    final trimmedUrl = url.trim();
    if (trimmedUrl.isEmpty) {
      _showLinkError(context);
      return;
    }

    try {
      final uri = Uri.parse(trimmedUrl);
      final openedExternally = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!openedExternally) {
        final openedFallback = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
        if (!openedFallback) {
          _showLinkError(context);
        }
      }
    } catch (_) {
      _showLinkError(context);
    }
  }

  void _showLinkError(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Could not open link')));
  }
}
