import 'package:flutter/material.dart';

/// Top status bar (time, signal, wifi, battery) - static UI.
class StatusBarWidget extends StatelessWidget {
  const StatusBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '9:41',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.signal_cellular_alt, size: 16, color: Theme.of(context).colorScheme.onSurface),
                const SizedBox(width: 4),
                Icon(Icons.wifi, size: 16, color: Theme.of(context).colorScheme.onSurface),
                const SizedBox(width: 4),
                Icon(Icons.battery_full, size: 20, color: Theme.of(context).colorScheme.onSurface),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
