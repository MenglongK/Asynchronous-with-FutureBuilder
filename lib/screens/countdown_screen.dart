import 'package:flutter/material.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key});

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  static const int _totalSeconds = 10;
  late Stream<int> _timerStream;
  int _streamKey = 0; // Incremented to rebuild/reset stream

  @override
  void initState() {
    super.initState();
    _timerStream = _createCountdownStream(_totalSeconds);
  }

  /// Asynchronous generator producing a countdown stream from [start] down to 0
  Stream<int> _createCountdownStream(int start) async* {
    for (int i = start; i >= 0; i--) {
      yield i;
      if (i > 0) {
        await Future.delayed(const Duration(seconds: 1));
      }
    }
  }

  void _restartCountdown() {
    setState(() {
      _streamKey++;
      _timerStream = _createCountdownStream(_totalSeconds);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise 3: Countdown Timer'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: StreamBuilder<int>(
            key: ValueKey(_streamKey),
            stream: _timerStream,
            builder: (context, snapshot) {
              final int remaining = snapshot.data ?? _totalSeconds;
              final double progress = remaining / _totalSeconds;
              final bool isDone =
                  snapshot.connectionState == ConnectionState.done || remaining == 0;
              final bool isWaiting = snapshot.connectionState == ConnectionState.waiting;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Built with async* Stream & StreamBuilder',
                      style: TextStyle(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Circular countdown indicator
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 180,
                        height: 180,
                        child: CircularProgressIndicator(
                          value: isWaiting ? 1.0 : progress,
                          strokeWidth: 12,
                          backgroundColor: colorScheme.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDone
                                ? Colors.green
                                : (remaining <= 3 ? Colors.redAccent : colorScheme.primary),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            isDone ? '🎉' : '$remaining',
                            style: TextStyle(
                              fontSize: isDone ? 44 : 52,
                              fontWeight: FontWeight.bold,
                              color: isDone
                                  ? Colors.green
                                  : (remaining <= 3 ? Colors.redAccent : colorScheme.onSurface),
                            ),
                          ),
                          Text(
                            isDone ? "Time's up!" : 'seconds left',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDone ? Colors.green : colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ConnectionState badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDone
                          ? Colors.green.withValues(alpha: 0.12)
                          : colorScheme.secondaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isDone ? Icons.check_circle : Icons.sync,
                          size: 16,
                          color: isDone ? Colors.green : colorScheme.secondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'ConnectionState: ${snapshot.connectionState.name}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isDone ? Colors.green : colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Control buttons
                  ElevatedButton.icon(
                    onPressed: _restartCountdown,
                    icon: const Icon(Icons.replay),
                    label: Text(isDone ? 'Restart Countdown (10s)' : 'Reset Countdown'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
