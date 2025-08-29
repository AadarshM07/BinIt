import 'package:flutter/material.dart';

class PointsPackage {
  final int points;
  final int priceInRupees;
  const PointsPackage(this.points, this.priceInRupees);
}

class BillingDialog extends StatelessWidget {
  final List<PointsPackage> packages;
  const BillingDialog({super.key, required this.packages});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Points Package',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              const Text(
                'Choose a package to proceed. You can integrate payment later.',
                style: TextStyle(color: Colors.black54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: packages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final pkg = packages[index];
                    return Material(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        title: Text('${pkg.points} points',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('₹${pkg.priceInRupees}',
                            style: const TextStyle(color: Colors.black87)),
                        trailing: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop(pkg);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Select'),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
