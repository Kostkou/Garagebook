import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../repository/currency_repository.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const gold = Color(0xFFD4AF37);

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out of GarageBook?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to sign out. Please try again.'),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Manage your GarageBook account',
              style: TextStyle(color: Colors.white54),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1C),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: gold.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: gold.withValues(alpha: 0.15),
                    child: const Icon(
                      Icons.person_outline,
                      color: gold,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'GarageBook Member',
                    style: TextStyle(
                      color: gold,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user?.email ?? 'No account',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user != null ? 'Signed In' : 'Not Signed In',
                    style: TextStyle(
                      color: user != null ? Colors.greenAccent : Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'PREFERENCES',
              style: TextStyle(color: gold, fontSize: 12, letterSpacing: 2),
            ),

            const SizedBox(height: 12),

            Card(
              color: const Color(0xFF1C1C1C),
              child: ValueListenableBuilder<String>(
                valueListenable: CurrencyRepository.currency,
                builder: (context, value, child) {
                  return ListTile(
                    leading: const Icon(Icons.currency_exchange, color: gold),
                    title: const Text('Preferred Currency'),
                    subtitle: const Text('Select your display currency'),
                    trailing: DropdownButton<String>(
                      value: CurrencyRepository.currentCurrency,
                      dropdownColor: const Color(0xFF1C1C1C),
                      underline: const SizedBox.shrink(),
                      style: const TextStyle(color: gold, fontSize: 16),
                      items: const [
                        DropdownMenuItem(
                          value: 'EUR',
                          child: Text('EUR \u20AC'),
                        ),
                        DropdownMenuItem(value: 'USD', child: Text('USD \$')),
                        DropdownMenuItem(
                          value: 'GBP',
                          child: Text('GBP \u00A3'),
                        ),
                      ],
                      onChanged: (value) async {
                        if (value == null) return;

                        try {
                          await CurrencyRepository.setCurrency(value);
                        } catch (_) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Unable to save currency preference',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 32),
            const Text(
              'ACCOUNT',
              style: TextStyle(color: gold, fontSize: 12, letterSpacing: 2),
            ),
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFF1C1C1C),
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text(
                  'Sign Out',
                  style: TextStyle(color: Colors.redAccent),
                ),
                subtitle: const Text(
                  'Sign out of your account',
                  style: TextStyle(color: Colors.white54),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: Colors.white54,
                ),
                onTap: () => _signOut(context),
              ),
            ),
            const SizedBox(height: 40),
            const Center(
              child: Text(
                'GARAGEBOOK V2',
                style: TextStyle(color: gold, letterSpacing: 3, fontSize: 12),
              ),
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Your Collection. Your Legacy.',
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
