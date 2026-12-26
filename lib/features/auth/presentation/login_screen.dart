import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../home/presentation/root_shell.dart';
import '../data/auth_repository.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthRepository _authRepo = AuthRepository();
  final TextEditingController _phoneController = TextEditingController();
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
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: SunvineColors.navy,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: SunvineColors.primary,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Sunvine EV',
                        style: TextStyle(
                          color: SunvinePalette.of(context).textPrimary,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Charge fast across India',
                        style: TextStyle(
                          color: SunvinePalette.of(context).textSecondary,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 36),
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
                                Text(
                                  '+91',
                                  style: TextStyle(
                                    color: SunvineColors.textSecondary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: SunvinePalette.of(context).border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: SunvinePalette.of(context).border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: SunvinePalette.of(context).textPrimary,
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
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: _acceptedTerms && !_loading
                              ? (_otpRequested ? _verifyOtp : _requestOtp)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SunvinePalette.of(context)
                                .chipSelectedBg,
                            foregroundColor: SunvinePalette.of(context)
                                .chipSelectedFg,
                            elevation: 0,
                            shape: const StadiumBorder(),
                          ),
                          icon: Icon(
                            _otpRequested
                                ? Icons.verified_rounded
                                : Icons.arrow_forward_rounded,
                            color: SunvinePalette.of(context).isDark
                                ? SunvineColors.navy
                                : SunvineColors.primary,
                            size: 19,
                          ),
                          label: Text(
                            _loading
                                ? 'Please wait...'
                                : (_otpRequested ? 'Verify OTP' : 'Send OTP'),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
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
                            activeColor: SunvineColors.primary,
                            checkColor: SunvineColors.navy,
                            onChanged: (v) =>
                                setState(() => _acceptedTerms = v ?? false),
                          ),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                text: 'By continuing, I accept the ',
                                style: TextStyle(
                                  color: SunvinePalette.of(context).textPrimary,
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
