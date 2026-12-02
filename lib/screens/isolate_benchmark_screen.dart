import 'package:flutter/material.dart';
import '../models/photo.dart';
import '../services/isolate_photo_service.dart';

class IsolateBenchmarkScreen extends StatefulWidget {
  const IsolateBenchmarkScreen({super.key});

  @override
  State<IsolateBenchmarkScreen> createState() => _IsolateBenchmarkScreenState();
}

class _IsolateBenchmarkScreenState extends State<IsolateBenchmarkScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  String? _rawJson;
  bool _isDownloading = false;
  bool _isParsing = false;
  String _currentMode = '';

  int? _mainThreadTimeMs;
  int? _isolateTimeMs;
  List<Photo> _photos = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Continuous rotation to visualize UI thread fluidity / freezing
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _loadRawJson();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadRawJson() async {
    setState(() {
      _isDownloading = true;
      _errorMessage = null;
    });

    try {
      final json = await PhotoService.fetchPhotosRaw();
      setState(() {
        _rawJson = json;
        _isDownloading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isDownloading = false;
      });
    }
  }

  /// Benchmark 1: Parsing on the main thread (blocks UI loop)
  Future<void> _testMainThreadParsing() async {
    if (_rawJson == null) return;

    setState(() {
      _isParsing = true;
      _currentMode = 'Main Thread (Observe the spinner freeze!)';
      _photos = [];
    });

    // Short delay so the status message renders before main thread blocks
    await Future.delayed(const Duration(milliseconds: 50));

    final stopwatch = Stopwatch()..start();
    final parsed = PhotoService.parseOnMainThread(_rawJson!);
    stopwatch.stop();

    setState(() {
      _photos = parsed;
      _mainThreadTimeMs = stopwatch.elapsedMilliseconds;
      _isParsing = false;
      _currentMode = 'Completed on Main Thread';
    });
  }

  /// Benchmark 2: Parsing inside Isolate.run() (runs on background thread)
  Future<void> _testIsolateParsing() async {
    if (_rawJson == null) return;

    setState(() {
      _isParsing = true;
      _currentMode = 'Isolate.run() (Spinner stays 100% smooth!)';
      _photos = [];
    });

    final stopwatch = Stopwatch()..start();
    final parsed = await PhotoService.parseWithIsolate(_rawJson!);
    stopwatch.stop();

    setState(() {
      _photos = parsed;
      _isolateTimeMs = stopwatch.elapsedMilliseconds;
      _isParsing = false;
      _currentMode = 'Completed with Isolate.run()';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bonus: Isolate Benchmark'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_download),
            tooltip: 'Refetch JSON from API',
            onPressed: _isDownloading || _isParsing ? null : _loadRawJson,
          ),
        ],
      ),
      body: _isDownloading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Downloading 5,000 photos JSON (~1.5 MB)...'),
                ],
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 48),
                      const SizedBox(height: 12),
                      Text('Error: $_errorMessage'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadRawJson,
                        child: const Text('Retry Download'),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    // Smoothness visualizer card
                    Card(
                      elevation: 2,
                      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            const Text(
                              'UI Smoothness Visualizer',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Watch this rotating wheel while parsing 5,000 items:',
                              style: TextStyle(
                                fontSize: 13,
                                color: colorScheme.outline,
                              ),
                            ),
                            const SizedBox(height: 16),
                            RotationTransition(
                              turns: _animController,
                              child: Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: SweepGradient(
                                    colors: [
                                      colorScheme.primary,
                                      colorScheme.tertiary,
                                      colorScheme.primaryContainer,
                                      colorScheme.primary,
                                    ],
                                  ),
                                ),
                                child: Center(
                                  child: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: colorScheme.surface,
                                    ),
                                    child: Icon(
                                      Icons.speed,
                                      color: colorScheme.primary,
                                      size: 30,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (_isParsing)
                              Chip(
                                avatar: const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                label: Text(_currentMode),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Test Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _isParsing ? null : _testMainThreadParsing,
                            child: const Column(
                              children: [
                                Icon(Icons.warning_amber_rounded, size: 22),
                                SizedBox(height: 4),
                                Text(
                                  'Main Thread',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '(UI Freezes)',
                                  style: TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _isParsing ? null : _testIsolateParsing,
                            child: const Column(
                              children: [
                                Icon(Icons.bolt, size: 22),
                                SizedBox(height: 4),
                                Text(
                                  'Isolate.run()',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '(Smooth 60 FPS)',
                                  style: TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Results Comparison Card
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Benchmark Results (5,000 Photos)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Divider(height: 20),
                            _buildResultRow(
                              title: 'Without Isolate (Main Thread):',
                              timeMs: _mainThreadTimeMs,
                              verdict: 'Jank / UI Blocked',
                              verdictColor: Colors.red,
                            ),
                            const SizedBox(height: 8),
                            _buildResultRow(
                              title: 'With Isolate.run():',
                              timeMs: _isolateTimeMs,
                              verdict: 'Zero Jank / 60+ FPS',
                              verdictColor: Colors.green,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Parsed Photos Preview
                    if (_photos.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Text(
                          'Parsed ${_photos.length} photos successfully (Previewing first 20):',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _photos.length > 20 ? 20 : _photos.length,
                        itemBuilder: (context, index) {
                          final photo = _photos[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: colorScheme.primaryContainer,
                                child: Text('${photo.id}'),
                              ),
                              title: Text(
                                photo.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text('Album #${photo.albumId}'),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
    );
  }

  Widget _buildResultRow({
    required String title,
    required int? timeMs,
    required String verdict,
    required Color verdictColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
              Text(
                timeMs != null ? '$timeMs ms' : 'Not tested yet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: timeMs != null ? Colors.blueAccent : Colors.grey,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: verdictColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: verdictColor.withValues(alpha: 0.3)),
          ),
          child: Text(
            verdict,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: verdictColor,
            ),
          ),
        ),
      ],
    );
  }
}
