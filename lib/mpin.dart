import 'package:bhumigold/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum MPinPageMode {
  setup, // For initial MPIN setup
  update, // For updating existing MPIN
  verify, // For verifying MPIN on app start
}

class MPinSetupPage extends StatefulWidget {
  final MPinPageMode mode;
  final Function(bool)? onVerificationComplete;
  final bool firstTimeSetup;
  const MPinSetupPage({
    super.key,
    this.mode = MPinPageMode.setup,
    this.onVerificationComplete,
    this.firstTimeSetup = false,
  });

  @override
  State<MPinSetupPage> createState() => _MPinSetupPageState();
}

class _MPinSetupPageState extends State<MPinSetupPage> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final TextEditingController _mpinController = TextEditingController();
  final TextEditingController _confirmMpinController = TextEditingController();
  final TextEditingController _oldMpinController = TextEditingController();
  bool _isBiometricAvailable = false;
  bool _isBiometricEnabled = false;
  bool _isMpinSet = false;
  bool _isMpinEnabled = true;
  bool _isUpdatingMpin = false;
  bool _obscureMpin = true;
  bool _obscureConfirmMpin = true;
  bool _obscureOldMpin = true;
  String? _errorMessage;
  int _remainingAttempts = 3;

  @override
  void initState() {
    super.initState();
    _checkExistingMpin();
  }

  Future<void> _checkBiometrics() async {
    try {
      final bool canAuthenticateWithBiometrics =
          await _localAuth.canCheckBiometrics;
      final bool canAuthenticate =
          canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();
      setState(() {
        _isBiometricAvailable = canAuthenticate;
      });
    } catch (e) {
      setState(() {
        _isBiometricAvailable = false;
      });
    }
  }

  Future<void> _checkExistingMpin() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('mpin') != null) {
      setState(() {
        _isMpinSet = prefs.getString('mpin') != null;
        _isBiometricEnabled = prefs.getBool('biometric_enabled') ?? false;
        _isMpinEnabled = prefs.getBool('mpin_enabled') ?? true;
        if (!_isMpinEnabled) {
          onSuccessAuth();
        } else {
          _checkBiometrics();
        }
      });
    } else {
      onSuccessAuth();
    }
  }

  Future<void> _verifyAndUpdateMpin() async {
    if (_oldMpinController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your current MPIN';
      });
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final currentMpin = prefs.getString('mpin');

    if (_oldMpinController.text != currentMpin) {
      setState(() {
        _errorMessage = 'Current MPIN is incorrect';
      });
      return;
    }

    if (_mpinController.text != _confirmMpinController.text) {
      setState(() {
        _errorMessage = 'New MPINs do not match';
      });
      return;
    }

    if (_mpinController.text.length != 6) {
      setState(() {
        _errorMessage = 'MPIN must be 6 digits';
      });
      return;
    }

    await prefs.setString('mpin', _mpinController.text);
    setState(() {
      _isUpdatingMpin = false;
      _isMpinSet = true;
      _errorMessage = null;
      _oldMpinController.clear();
      _mpinController.clear();
      _confirmMpinController.clear();
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('MPIN updated successfully')),
      );
    }
  }

  void _startMpinUpdate() {
    setState(() {
      _isUpdatingMpin = true;
      _errorMessage = null;
      _oldMpinController.clear();
      _mpinController.clear();
      _confirmMpinController.clear();
    });
  }

  void _cancelMpinUpdate() {
    setState(() {
      _isUpdatingMpin = false;
      _errorMessage = null;
      _oldMpinController.clear();
      _mpinController.clear();
      _confirmMpinController.clear();
    });
  }

  Future<void> _saveMpin() async {
    if (_mpinController.text != _confirmMpinController.text) {
      setState(() {
        _errorMessage = 'MPINs do not match';
      });
      return;
    }

    if (_mpinController.text.length != 6) {
      setState(() {
        _errorMessage = 'MPIN must be 6 digits';
      });
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mpin', _mpinController.text);
    await _checkBiometrics();
    setState(() {
      _isMpinSet = true;
      _errorMessage = null;
      if (_isBiometricAvailable) {
        enableDisableBioMetrics(val: true);
        Navigator.pop(context);
      }
    });
  }

  Future<void> _toggleBiometric() async {
    if (!_isBiometricAvailable) return;

    try {
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to enable biometric login',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (didAuthenticate) {
        enableDisableBioMetrics();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to authenticate')),
      );
    }
  }

  void enableDisableBioMetrics({bool? val}) async {
    final prefs = await SharedPreferences.getInstance();
    bool value = val ?? !_isBiometricEnabled;
    await prefs.setBool('biometric_enabled', value);
    setState(() {
      _isBiometricEnabled = value;
    });
  }

  Future<void> _verifyMpin() async {
    if (_mpinController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your MPIN';
      });
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final storedMpin = prefs.getString('mpin');

    if (_mpinController.text == storedMpin) {
      onSuccessAuth();
    } else {
      setState(() {
        _remainingAttempts--;
        if (_remainingAttempts > 0) {
          _errorMessage =
              'Incorrect MPIN. $_remainingAttempts attempts remaining';
        } else {
          _errorMessage = 'Too many failed attempts. Please try again later.';
          handleLogOut(context);
        }
        _mpinController.clear();
      });
    }
  }

  Future<void> _tryBiometricAuth() async {
    try {
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Authenticate to access the app',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (didAuthenticate) {
        onSuccessAuth();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Biometric authentication failed')),
      );
    }
  }

  Future<void> _toggleMpin() async {
    if (!_isMpinSet) return;

    try {
      // Verify current MPIN before disabling

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('mpin_enabled', !_isMpinEnabled);
      setState(() {
        _isMpinEnabled = !_isMpinEnabled;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isMpinEnabled ? 'MPIN enabled' : 'MPIN disabled'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to toggle MPIN')),
      );
    }
  }

  Future<void> _handleForgotMpin() async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset MPIN'),
          content: const Text(
              'To reset your MPIN, you need to log out of the app. This will clear your MPIN and biometric settings. You can then set up a new MPIN after logging in again.\n\nDo you want to log out now?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      // Clear all MPIN related data

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Logged out successfully. Please login again to set up a new MPIN.')),
        );
        handleLogOut(context);
      }
    }
  }

  void onSuccessAuth() {
    if (widget.onVerificationComplete != null) {
      widget.onVerificationComplete!(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isVerifyMode = widget.mode == MPinPageMode.verify;
    final bool isSetupMode = widget.mode == MPinPageMode.setup;

    // Try biometric auth in background if in verify mode and biometric is enabled
    if (isVerifyMode && _isBiometricEnabled && _isBiometricAvailable) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _tryBiometricAuth();
      });
    }

    return WillPopScope(
      onWillPop: () async {
        if (!_isMpinSet && widget.firstTimeSetup) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Please set mpin to continue')),
          );
          return false;
        }
        if (isVerifyMode) {
          if (widget.onVerificationComplete != null) {
            widget.onVerificationComplete!(false);
          }
          return true;
        }
        return true;
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).primaryColor.withOpacity(0.6),
                Theme.of(context).scaffoldBackgroundColor,
              ],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!isVerifyMode) ...[
                    const SizedBox(height: 20),
                    Icon(
                      Icons.security_rounded,
                      size: 80,
                      color: Theme.of(context).primaryColor,
                    ).animate().scale(
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutBack,
                        ),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    isVerifyMode
                        ? 'Verify MPIN'
                        : _isUpdatingMpin
                            ? 'Update MPIN'
                            : 'Security Setup',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn().slideY(begin: 0.3, end: 0),
                  const SizedBox(height: 8),
                  Text(
                    isVerifyMode
                        ? 'Enter your MPIN to continue'
                        : _isUpdatingMpin
                            ? 'Update your MPIN for enhanced security'
                            : 'Set up additional security for your account',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.grey[600],
                        ),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: const Duration(milliseconds: 200)),
                  const SizedBox(height: 40),
                  if (isVerifyMode) ...[
                    if (_isBiometricEnabled && _isBiometricAvailable)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          'Verify to continue...',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ).animate().fadeIn(),
                    _buildMpinInput(
                      controller: _mpinController,
                      label: 'Enter MPIN',
                      obscureText: _obscureMpin,
                      onToggleObscure: () =>
                          setState(() => _obscureMpin = !_obscureMpin),
                    ).animate().fadeIn().slideX(begin: -0.2, end: 0),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error),
                          textAlign: TextAlign.center,
                        ),
                      ).animate().fadeIn().shake(),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _verifyMpin,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Verify'),
                    )
                        .animate()
                        .fadeIn(delay: const Duration(milliseconds: 400))
                        .slideY(begin: 0.3, end: 0),
                  ] else if (!_isMpinSet &&
                      !_isUpdatingMpin &&
                      isSetupMode) ...[
                    _buildMpinInput(
                      controller: _mpinController,
                      label: 'Enter 6-digit MPIN',
                      obscureText: _obscureMpin,
                      onToggleObscure: () =>
                          setState(() => _obscureMpin = !_obscureMpin),
                    ).animate().fadeIn().slideX(begin: -0.2, end: 0),
                    const SizedBox(height: 16),
                    _buildMpinInput(
                      controller: _confirmMpinController,
                      label: 'Confirm MPIN',
                      obscureText: _obscureConfirmMpin,
                      onToggleObscure: () => setState(
                          () => _obscureConfirmMpin = !_obscureConfirmMpin),
                    )
                        .animate()
                        .fadeIn(delay: const Duration(milliseconds: 200))
                        .slideX(begin: -0.2, end: 0),
                  ] else if (_isUpdatingMpin) ...[
                    _buildMpinInput(
                      controller: _oldMpinController,
                      label: 'Enter Current MPIN',
                      obscureText: _obscureOldMpin,
                      onToggleObscure: () =>
                          setState(() => _obscureOldMpin = !_obscureOldMpin),
                    ).animate().fadeIn().slideX(begin: -0.2, end: 0),
                    const SizedBox(height: 16),
                    _buildMpinInput(
                      controller: _mpinController,
                      label: 'Enter New MPIN',
                      obscureText: _obscureMpin,
                      onToggleObscure: () =>
                          setState(() => _obscureMpin = !_obscureMpin),
                    )
                        .animate()
                        .fadeIn(delay: const Duration(milliseconds: 200))
                        .slideX(begin: -0.2, end: 0),
                    const SizedBox(height: 16),
                    _buildMpinInput(
                      controller: _confirmMpinController,
                      label: 'Confirm New MPIN',
                      obscureText: _obscureConfirmMpin,
                      onToggleObscure: () => setState(
                          () => _obscureConfirmMpin = !_obscureConfirmMpin),
                    )
                        .animate()
                        .fadeIn(delay: const Duration(milliseconds: 400))
                        .slideX(begin: -0.2, end: 0),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error),
                          textAlign: TextAlign.center,
                        ),
                      ).animate().fadeIn().shake(),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _verifyAndUpdateMpin,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Update MPIN'),
                    )
                        .animate()
                        .fadeIn(delay: const Duration(milliseconds: 400))
                        .slideY(begin: 0.3, end: 0),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _cancelMpinUpdate,
                      child: const Text('Cancel'),
                    )
                        .animate()
                        .fadeIn(delay: const Duration(milliseconds: 500)),
                  ],
                  if (!_isMpinSet && !_isUpdatingMpin) ...[
                    const SizedBox(height: 15),
                    ElevatedButton(
                      onPressed: _saveMpin,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Set MPIN'),
                    )
                        .animate()
                        .fadeIn(delay: const Duration(milliseconds: 400))
                        .slideY(begin: 0.3, end: 0)
                  ],
                  if (_isMpinSet && !_isUpdatingMpin && !isVerifyMode) ...[
                    // const SizedBox(height: 24),
                    // _buildMpinToggle(),
                    const SizedBox(height: 16),
                    _buildBiometricToggle(),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _startMpinUpdate,
                      icon: const Icon(Icons.lock_reset),
                      label: const Text('Change MPIN'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(delay: const Duration(milliseconds: 600))
                        .slideY(begin: 0.3, end: 0),
                  ],
                  if (_isMpinSet && !widget.firstTimeSetup) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _handleForgotMpin,
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      child: const Text('Forgot MPIN?'),
                    )
                        .animate()
                        .fadeIn(delay: const Duration(milliseconds: 500)),
                  ],
                  
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMpinInput({
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required VoidCallback onToggleObscure,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6)
      ],
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        suffixIcon: IconButton(
          icon: Icon(obscureText ? Icons.visibility_off : Icons.visibility),
          onPressed: onToggleObscure,
        ),
      ),
    );
  }

  Widget buildMpinToggle() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              _isMpinEnabled ? Icons.lock : Icons.lock_open,
              size: 32,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MPIN Protection',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    _isMpinEnabled
                        ? 'MPIN is required to access the app'
                        : 'MPIN protection is disabled',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
            Switch(
              value: _isMpinEnabled,
              onChanged: (value) => _toggleMpin(),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildBiometricToggle() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(
              _isBiometricEnabled
                  ? Icons.fingerprint
                  : Icons.fingerprint_outlined,
              size: 32,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Biometric Authentication',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'Use your fingerprint or face ID to login',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
            Switch(
              value: _isBiometricEnabled,
              onChanged: (value) => _toggleBiometric(),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().scale();
  }

  @override
  void dispose() {
    _mpinController.dispose();
    _confirmMpinController.dispose();
    _oldMpinController.dispose();
    super.dispose();
  }
}
