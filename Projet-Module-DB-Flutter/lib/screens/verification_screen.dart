import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../l10n/generated/app_localizations.dart';
import '../utils/validators.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  VerificationScreenState createState() => VerificationScreenState();
}

class VerificationScreenState extends State<VerificationScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  void _verify() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      final success = await authProvider.verifyOtp(
        authProvider.userEmail!,
        _otpController.text.trim(),
      );

      if (success) {
        if (!mounted) return;
        // Navigation will be handled by the wrapper/provider notifyListeners
        // authProvider.setVerified(true); // Should be handled inside verifyOtp
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.verificationFailed)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.errorPrefix} $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _resendCode() async {
    setState(() => _isLoading = true);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      await authProvider.resendOtp();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.codeSent)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${AppLocalizations.of(context)!.errorPrefix} $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    // If somehow landed here but already verified, pop or do nothing (wrapper handles it)
    
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.verificationRequired)),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.mark_email_unread, size: 80, color: Theme.of(context).primaryColor),
              const SizedBox(height: 24),
              Text(
                AppLocalizations.of(context)!.verificationRequiredBody,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                authProvider.userEmail ?? 'Unknown Email',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _otpController,
                decoration: InputDecoration(
                  labelText: 'OTP Code',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.key),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => Validators.validateRequired(context, value, 'OTP Code'),
              ),
              const SizedBox(height: 24),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton(
                          onPressed: _verify,
                          child: Text(AppLocalizations.of(context)!.verify),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: _resendCode,
                          child: Text(AppLocalizations.of(context)!.resendCode),
                        ),
                        const SizedBox(height: 24),
                        TextButton.icon(
                          onPressed: () {
                             authProvider.logout();
                             // Navigator handled by wrapper potentially, or manual push
                             Navigator.of(context).pushReplacementNamed('/login');
                          },
                          icon: const Icon(Icons.logout),
                          label: Text(AppLocalizations.of(context)!.logoutToSwitch),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
