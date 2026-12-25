import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mpm/utils/urls.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';

class MatrimonialMediaViewer {
  static String resolve(String? path) {
    final value = (path ?? '').trim();
    if (value.isEmpty || value == 'null') return '';
    if (value.startsWith('http://') || value.startsWith('https://')) return value;
    if (File(value).existsSync()) return value;
    final relative = value.replaceFirst(RegExp(r'^/+'), '').replaceFirst(RegExp(r'^public/'), '');
    return Urls.imagePathUrl + relative;
  }

  static String fileName(String? path) {
    final value = (path ?? '').trim();
    if (value.isEmpty) return '';
    return value.split(RegExp(r'[\\/]')).last;
  }

  static Future<void> viewPhoto(BuildContext context, String? path) async {
    final resolved = resolve(path);
    if (resolved.isEmpty) {
      _message(context, 'Photo is not available');
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _FullPhotoView(path: resolved),
      ),
    );
  }

  static Future<void> viewBiodata(BuildContext context, String? path) async {
    final resolved = resolve(path);
    if (resolved.isEmpty) {
      _message(context, 'Biodata file is not available');
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _BiodataFileView(path: resolved),
      ),
    );
  }

  static Future<String> download(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Download failed');
    }
    final directory = await getTemporaryDirectory();
    final name = fileName(url).isEmpty ? 'biodata.pdf' : fileName(url);
    final file = File('${directory.path}/$name');
    await file.writeAsBytes(response.bodyBytes, flush: true);
    return file.path;
  }

  static void _message(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}

class MatrimonialProfilePhoto extends StatelessWidget {
  const MatrimonialProfilePhoto({
    super.key,
    required this.path,
    required this.name,
    this.borderRadius = 12,
  });

  final String path;
  final String name;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final resolved = MatrimonialMediaViewer.resolve(path);
    final fallback = Container(
      color: MatrimonialColors.primaryTint,
      alignment: Alignment.center,
      child: Text(
        name.isEmpty ? '?' : name.substring(0, 1),
        style: const TextStyle(
          color: MatrimonialColors.primaryText,
          fontWeight: FontWeight.w700,
          fontSize: 28,
        ),
      ),
    );
    Widget image;
    if (resolved.startsWith('http')) {
      image = Image.network(
        resolved,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => fallback,
      );
    } else if (resolved.isNotEmpty) {
      image = Image.file(
        File(resolved),
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => fallback,
      );
    } else {
      image = fallback;
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: image,
    );
  }
}

class _FullPhotoView extends StatelessWidget {
  const _FullPhotoView({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final image = path.startsWith('http')
        ? Image.network(
            path,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Center(
              child: Text('Could not load photo', style: TextStyle(color: Colors.white)),
            ),
          )
        : Image.file(File(path), fit: BoxFit.contain);
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      appBar: AppBar(
        backgroundColor: MatrimonialColors.appBar,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('Photo', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 18)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: image,
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              color: const Color(0xFF1A1A1A),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: const Text(
                'Pinch to zoom',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BiodataFileView extends StatefulWidget {
  const _BiodataFileView({required this.path});

  final String path;

  @override
  State<_BiodataFileView> createState() => _BiodataFileViewState();
}

class _BiodataFileViewState extends State<_BiodataFileView> {
  bool _loading = true;
  String? _error;
  String? _localPath;
  Uint8List? _pdfBytes;

  bool get _isPdf {
    final name = MatrimonialMediaViewer.fileName(_localPath ?? widget.path).toLowerCase();
    return name.endsWith('.pdf') || name.isEmpty;
  }

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    try {
      final localPath = widget.path.startsWith('http')
          ? await MatrimonialMediaViewer.download(widget.path)
          : widget.path;
      Uint8List? bytes;
      final lower = MatrimonialMediaViewer.fileName(localPath).toLowerCase();
      if (lower.endsWith('.pdf') || lower.isEmpty) {
        bytes = await File(localPath).readAsBytes();
      }
      if (!mounted) return;
      setState(() {
        _localPath = localPath;
        _pdfBytes = bytes;
        _loading = false;
      });
      if (bytes == null) {
        final result = await OpenFilex.open(localPath);
        if (result.type != ResultType.done && mounted) {
          setState(() => _error = result.message);
        }
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not open biodata file';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MatrimonialScaffold(
      title: 'Biodata',
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: MatrimonialColors.primary))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: MatrimonialColors.muted)),
                  ),
                )
              : _pdfBytes != null && _isPdf
                  ? PdfPreview(
                      build: (_) async => _pdfBytes!,
                      pdfFileName: MatrimonialMediaViewer.fileName(_localPath).isEmpty
                          ? 'biodata.pdf'
                          : MatrimonialMediaViewer.fileName(_localPath),
                      canChangeOrientation: false,
                      canChangePageFormat: false,
                      canDebug: false,
                      allowPrinting: false,
                      allowSharing: true,
                      scrollViewDecoration: const BoxDecoration(color: MatrimonialColors.background),
                      loadingWidget: const Center(child: CircularProgressIndicator(color: MatrimonialColors.primary)),
                    )
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              height: 72,
                              width: 72,
                              decoration: const BoxDecoration(
                                color: MatrimonialColors.primaryTint,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.description_outlined, color: MatrimonialColors.primary, size: 34),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Biodata file opened',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              MatrimonialMediaViewer.fileName(_localPath),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: MatrimonialColors.muted),
                            ),
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: _localPath == null ? null : () => OpenFilex.open(_localPath!),
                              style: MatrimonialColors.primaryButton,
                              child: const Text('Open again'),
                            ),
                          ],
                        ),
                      ),
                    ),
    );
  }
}

class MatrimonialViewButton extends StatelessWidget {
  const MatrimonialViewButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.visibility_outlined, size: 18),
      label: Text(label),
      style: MatrimonialColors.outlineButton.copyWith(
        minimumSize: const WidgetStatePropertyAll(Size.fromHeight(42)),
      ),
    );
  }
}
