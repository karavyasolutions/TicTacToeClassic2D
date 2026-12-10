import 'package:flutter/material.dart';

import '../services/app_services.dart';
import '../widgets/branded_logo_widget.dart';
import '../widgets/neon_background.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppServices.maybeOf(context);
    final sound = services?.soundService;
    final theme = Theme.of(context);

    return NeonBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Row(
            children: [
              BrandedLogoWidget(size: 28),
              SizedBox(width: 12),
              Text('Privacy Policy 🔒'),
            ],
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () {
              sound?.playTapSound();
              Navigator.pop(context);
            },
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                color: theme.colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                  side: BorderSide(
                    color: theme.colorScheme.primary.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                elevation: 12,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(
                                alpha: 0.2,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.security_rounded,
                              size: 32,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              'Disclaimer & Privacy Policy',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'This application is designed strictly for entertainment purposes only.',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildSection(
                        '1. User Responsibility',
                        'You use this application entirely at your own risk. We are not responsible for any loss, damage or harm resulting from its use, to the extent permitted by applicable law.',
                      ),
                      _buildSection(
                        '2. Advertisements',
                        'This application may display advertisements provided by third-party advertising partners. We are not responsible for third-party advertisements, products, services or external links.',
                      ),
                      _buildSection(
                        '3. In-App Purchases',
                        'This application may offer optional in-app purchases. All purchases are subject to the applicable platform\'s payment, refund and cancellation policies. Please review purchases carefully before confirming.',
                      ),
                      _buildSection(
                        '4. Privacy',
                        'We respect your privacy. The application or its third-party partners may collect certain information for advertising, analytics and app functionality, as described in the applicable privacy policy.',
                      ),
                      _buildSection(
                        '5. No Guarantee',
                        'We do not guarantee uninterrupted, error-free operation or availability of the application. We are not liable for technical issues, device problems or data loss, to the extent permitted by law.',
                      ),
                      _buildSection(
                        '6. Acceptance',
                        'By using this application, you agree to this disclaimer and applicable terms.',
                      ),
                      const SizedBox(height: 20),
                      Divider(color: Colors.white.withValues(alpha: 0.2)),
                      const SizedBox(height: 12),
                      const Center(
                        child: Text(
                          'Thank you for playing! Enjoy responsibly.\n© All Rights Reserved',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white70,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
