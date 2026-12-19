import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../../home/presentation/root_shell.dart';
import '../data/auth_repository.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthRepository _authRepo = AuthRepository();
  final TextEditingController _phoneController = TextEditingController(
    text: '9876543210',
  );
  final TextEditingController _otpController = TextEditingController();
  bool _acceptedTerms = true;
  bool _otpRequested = false;
  bool _loading = false;
  String? _devOtpHint;
  String? _errorText;

  Future<void> _requestOtp() async {
    if (!_acceptedTerms || _loading) return;
    setState(() {
      _loading = true;
      _errorText = null;
    });
    try {
      final res = await _authRepo.requestOtp(_phoneController.text.trim());
      if (!mounted) return;
      setState(() {
        _otpRequested = res.sent;
        _devOtpHint = res.devOtp;
        if (res.devOtp != null) {
          _otpController.text = res.devOtp!;
        }
      });
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() => _errorText = err.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _errorText = null;
    });
    try {
      await _authRepo.verifyOtp(
        _phoneController.text.trim(),
        _otpController.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const RootShell()),
      );
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() => _errorText = err.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 40,
                  maxWidth: 460,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const SizedBox(height: 36),
                      const SunvineWordmark(fontSize: 36),
                      const SizedBox(height: 18),
                      const Text(
                        'Electric vehicle charging station for everyone.\nDiscover. Charge. Pay.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: SunvineColors.navy,
                          fontSize: 15,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 44),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: 'Mobile Number',
                          labelStyle: const TextStyle(
                            color: SunvineColors.textSecondary,
                          ),
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(left: 14, right: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('🇮🇳', style: TextStyle(fontSize: 18)),
                                SizedBox(width: 6),
                                Text(
                                  '+91',
                                  style: TextStyle(
                                    color: SunvineColors.textSecondary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: SunvineColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: SunvineColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: SunvineColors.navy,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      if (_otpRequested) ...[
                        const SizedBox(height: 14),
                        TextField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: InputDecoration(
                            labelText: '6-digit OTP',
                            helperText: _devOtpHint != null
                                ? 'Dev OTP: $_devOtpHint'
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                      if (_errorText != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _errorText!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      PrimaryButton(
                        label: _loading
                            ? 'Please wait...'
                            : (_otpRequested ? 'Verify OTP' : 'Continue'),
                        onPressed: _acceptedTerms && !_loading
                            ? (_otpRequested ? _verifyOtp : _requestOtp)
                            : null,
                      ),
                      const SizedBox(height: 40),
                      const Row(
                        children: [
                          Expanded(child: Divider(color: SunvineColors.border)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                color: SunvineColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: SunvineColors.border)),
                        ],
                      ),
                      const SizedBox(height: 28),
                      InkWell(
                        onTap: _acceptedTerms && !_loading ? _requestOtp : null,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            color: SunvineColors.navy,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'G',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: _acceptedTerms,
                            activeColor: SunvineColors.navy,
                            onChanged: (v) =>
                                setState(() => _acceptedTerms = v ?? false),
                          ),
                          const Expanded(
                            child: Text.rich(
                              TextSpan(
                                text: 'By continuing, I accept the ',
                                style: TextStyle(
                                  color: SunvineColors.textPrimary,
                                  fontSize: 13,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Terms & Conditions',
                                    style: TextStyle(
                                      color: SunvineColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(text: ' and '),
                                  TextSpan(
                                    text: 'Privacy Policy',
                                    style: TextStyle(
                                      color: SunvineColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
