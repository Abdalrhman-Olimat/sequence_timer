import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/timer_service.dart';
import '../services/audio_service.dart';

/// Screen displaying the currently running timer
class ActiveTimerScreen extends StatefulWidget {
  const ActiveTimerScreen({super.key});

  @override
  State<ActiveTimerScreen> createState() => _ActiveTimerScreenState();
}

class _ActiveTimerScreenState extends State<ActiveTimerScreen> {
  bool _isNavigatingBack = false;

  void _stopAndNavigateBack(TimerService timerService) {
    if (_isNavigatingBack) return;
    _isNavigatingBack = true;
    timerService.stop();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TimerService>(
      builder: (context, timerService, child) {
        // If no timer is running, go back to home
        if (timerService.currentGroup == null && !_isNavigatingBack) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!_isNavigatingBack) {
              _isNavigatingBack = true;
              Navigator.of(context).pop();
            }
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return PopScope(
          canPop: false, // Prevent default back navigation
          onPopInvoked: (didPop) async {
            if (!didPop) {
              _stopAndNavigateBack(timerService);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(timerService.currentGroup!.name),
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => _stopAndNavigateBack(timerService),
              ),
              actions: [
              // Test sound button (for debugging)
              if (true) // You can change this to false to hide the button
                IconButton(
                  icon: const Icon(Icons.volume_up),
                  onPressed: () {
                    AudioService().testNotificationSound();
                  },
                  tooltip: 'Test Sound',
                ),
              IconButton(
                icon: const Icon(Icons.stop),
                onPressed: () => _stopAndNavigateBack(timerService),
                tooltip: 'Stop Timer',
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Progress indicator
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 250,
                          height: 250,
                          child: CircularProgressIndicator(
                            value: 1.0 - timerService.progress,
                            strokeWidth: 12,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              timerService.isRunning
                                  ? Colors.blue
                                  : timerService.isPaused
                                      ? Colors.orange
                                      : Colors.grey,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Current time display
                            Text(
                              timerService.formattedRemainingTime,
                              style: const TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'monospace',
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Current timer name
                            if (timerService.currentTimer != null)
                              Text(
                                timerService.currentTimer!.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey,
                                ),
                                textAlign: TextAlign.center,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Timer info section
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      // Current cycle and timer info
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  const Text(
                                    'Cycle',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    '${timerService.currentCycle}',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  const Text(
                                    'Timer',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    '${timerService.currentTimerIndex + 1}/${timerService.currentGroup!.timers.length}',
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Next timer info
                      if (timerService.nextTimer != null)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.skip_next,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Next:',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Text(
                                        timerService.nextTimer!.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  timerService.nextTimer!.formattedDuration,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Control buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Pause/Resume button
                    ElevatedButton.icon(
                      onPressed: timerService.isRunning
                          ? timerService.pause
                          : timerService.isPaused
                              ? timerService.resume
                              : null,
                      icon: Icon(
                        timerService.isRunning
                            ? Icons.pause
                            : Icons.play_arrow,
                      ),
                      label: Text(
                        timerService.isRunning ? 'Pause' : 'Resume',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: timerService.isRunning
                            ? Colors.orange
                            : Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),

                    // Skip button
                    ElevatedButton.icon(
                      onPressed: timerService.currentGroup?.timers.length != null &&
                              timerService.currentGroup!.timers.length > 1
                          ? timerService.skipToNext
                          : null,
                      icon: const Icon(Icons.skip_next),
                      label: const Text('Skip'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),

                    // Stop button
                    ElevatedButton.icon(
                      onPressed: () => _stopAndNavigateBack(timerService),
                      icon: const Icon(Icons.stop),
                      label: const Text('Stop'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Timer list at bottom
                if (timerService.currentGroup!.timers.length > 1)
                  SizedBox(
                    height: 60,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: timerService.currentGroup!.timers.length,
                      itemBuilder: (context, index) {
                        final timer = timerService.currentGroup!.timers[index];
                        final isActive = index == timerService.currentTimerIndex;
                        
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: Chip(
                            label: Text(
                              '${index + 1}. ${timer.name}',
                              style: TextStyle(
                                color: isActive ? Colors.white : Colors.black,
                                fontSize: 12,
                              ),
                            ),
                            backgroundColor: isActive 
                                ? Theme.of(context).primaryColor 
                                : Colors.grey[200],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ), // End Scaffold
      ); // End PopScope
      }, // End Consumer builder
    ); // End Consumer
  } // End build method
} // End class
