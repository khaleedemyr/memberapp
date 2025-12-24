import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../l10n/app_localizations.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'email_verification_check_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const Color primaryYellow = Color(0xFFFFD700);
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _namaLengkapController = TextEditingController();
  final _mobilePhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _pinController = TextEditingController();
  final _referralMemberIdController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isPinVisible = false;
  bool _isLoading = false;
  
  DateTime? _selectedDate;
  String? _selectedJenisKelamin;
  int? _selectedPekerjaanId;
  List<Map<String, dynamic>> _occupations = [];

  @override
  void initState() {
    super.initState();
    _loadOccupations();
  }

  Future<void> _loadOccupations() async {
    try {
      final occupations = await ApiService.getOccupations();
      setState(() {
        _occupations = occupations;
      });
    } catch (e) {
      print('Error loading occupations: $e');
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _namaLengkapController.dispose();
    _mobilePhoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pinController.dispose();
    _referralMemberIdController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFFFD700),
              onPrimary: Colors.black,
              surface: Colors.grey,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your date of birth'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedJenisKelamin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your gender'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedPekerjaanId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your occupation'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await ApiService.register(
        email: _emailController.text.trim(),
        namaLengkap: _namaLengkapController.text.trim(),
        mobilePhone: _mobilePhoneController.text.trim(),
        tanggalLahir: DateFormat('yyyy-MM-dd').format(_selectedDate!),
        jenisKelamin: _selectedJenisKelamin!,
        pekerjaanId: _selectedPekerjaanId!, // Now required, so use ! operator
        password: _passwordController.text,
        pin: _pinController.text.isNotEmpty ? _pinController.text : null,
        referralMemberId: _referralMemberIdController.text.trim().isNotEmpty 
            ? _referralMemberIdController.text.trim().toUpperCase() 
            : null,
      );

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'];
        final member = data['member'];
        final token = data['token'];
        final requiresEmailVerification = data['requires_email_verification'] ?? false;
        final emailVerificationSent = data['email_verification_sent'] ?? false;

        // Don't save login state if email verification is required
        // User must verify email first before they can login
        if (!requiresEmailVerification) {
          await AuthService.login(member['id'].toString(), token);
        }

        if (mounted) {
          if (requiresEmailVerification && emailVerificationSent) {
            // Navigate to email verification check screen
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => EmailVerificationCheckScreen(
                  email: member['email'] ?? _emailController.text.trim(),
                ),
              ),
            );
          } else {
            // If no email verification required, go to home
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Registration successful!'),
                backgroundColor: Colors.green,
              ),
            );

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          }
        }
      } else {
        // Handle error response
        final errorMessage = response['message'] ?? 'Registration failed';
        final errorType = response['error_type'];
        final errors = response['errors'];
        final suggestion = response['suggestion'];
        
        String displayMessage = errorMessage;
        
        // Build detailed error message
        if (errors != null && errors is Map) {
          final errorList = <String>[];
          errors.forEach((key, value) {
            if (value is List && value.isNotEmpty) {
              errorList.addAll(value.map((e) => e.toString()));
            } else if (value != null) {
              errorList.add(value.toString());
            }
          });
          if (errorList.isNotEmpty) {
            displayMessage = errorList.join('\n');
          }
        }
        
        // Add suggestion if available
        if (suggestion != null && suggestion.toString().isNotEmpty) {
          displayMessage += '\n\n$suggestion';
        }
        
        throw Exception(displayMessage);
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Registration failed';
        
        // Parse error message
        final errorString = e.toString();
        if (errorString.contains('email') || errorString.contains('Email')) {
          if (errorString.contains('already') || errorString.contains('terdaftar')) {
            errorMessage = errorString.replaceAll('Exception: ', '');
          } else {
            errorMessage = 'Email ini sudah terdaftar. Silakan gunakan email lain atau login dengan email tersebut.';
          }
        } else if (errorString.contains('mobile_phone') || errorString.contains('Mobile phone') || errorString.contains('Nomor HP')) {
          if (errorString.contains('already') || errorString.contains('terdaftar')) {
            errorMessage = errorString.replaceAll('Exception: ', '');
          } else {
            errorMessage = 'Nomor HP ini sudah terdaftar. Silakan gunakan nomor HP lain atau login dengan nomor HP tersebut.';
          }
        } else {
          // Use the error message from exception (remove "Exception: " prefix if present)
          errorMessage = errorString.replaceAll('Exception: ', '');
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              errorMessage,
              style: const TextStyle(fontSize: 14),
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // Back button
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 20),

                // Logo JUSTUS GROUP
                Center(
                  child: Image.asset(
                    'assets/images/logohitamkotak.png',
                    width: 280,
                    height: 280,
                    fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback jika logo tidak ditemukan
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            children: [
                              TextSpan(
                                text: 'JUST',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'serif',
                                  height: 1.0,
                                ),
                              ),
                              TextSpan(
                                text: 'Us',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: primaryYellow,
                                  fontFamily: 'sans-serif',
                                  height: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'GROUP',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                            color: Colors.white70,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    );
                  },
                  ),
                ),

                const SizedBox(height: 40),
                Center(
                  child: Text(
                    AppLocalizations.of(context)?.createAccount ?? 'CREATE ACCOUNT',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // Email Field
                _buildLabel(AppLocalizations.of(context)?.email ?? 'EMAIL'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: Colors.black),
                  decoration: _buildInputDecoration(AppLocalizations.of(context)?.enterYourEmail ?? 'Enter your email'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)?.pleaseEnterYourEmail ?? 'Please enter your email';
                    }
                    if (!value.contains('@')) {
                      return AppLocalizations.of(context)?.pleaseEnterValidEmail ?? 'Please enter a valid email';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Nama Lengkap Field
                _buildLabel(AppLocalizations.of(context)?.fullName ?? 'FULL NAME'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _namaLengkapController,
                  style: const TextStyle(color: Colors.black),
                  decoration: _buildInputDecoration(AppLocalizations.of(context)?.enterYourFullName ?? 'Enter your full name'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)?.pleaseEnterYourFullName ?? 'Please enter your full name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Mobile Phone Field
                _buildLabel(AppLocalizations.of(context)?.mobilePhone ?? 'MOBILE PHONE'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _mobilePhoneController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(color: Colors.black),
                  decoration: _buildInputDecoration(AppLocalizations.of(context)?.enterYourMobileNumber ?? 'Enter your mobile number'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)?.pleaseEnterYourMobileNumber ?? 'Please enter your mobile number';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Date of Birth Field
                _buildLabel(AppLocalizations.of(context)?.dateOfBirth ?? 'DATE OF BIRTH'),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedDate == null
                              ? (AppLocalizations.of(context)?.selectDateOfBirthPlaceholder ?? 'Select date of birth')
                              : DateFormat('yyyy-MM-dd').format(_selectedDate!),
                          style: TextStyle(
                            color: _selectedDate == null ? Colors.grey[400] : Colors.black,
                            fontSize: 14,
                          ),
                        ),
                        const Icon(Icons.calendar_today, color: Colors.grey),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Gender Field
                _buildLabel(AppLocalizations.of(context)?.gender ?? 'GENDER'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text(AppLocalizations.of(context)?.male ?? 'Male', style: const TextStyle(color: Colors.white)),
                        value: 'L',
                        groupValue: _selectedJenisKelamin,
                        onChanged: (value) {
                          setState(() {
                            _selectedJenisKelamin = value;
                          });
                        },
                        activeColor: primaryYellow,
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: Text(AppLocalizations.of(context)?.female ?? 'Female', style: const TextStyle(color: Colors.white)),
                        value: 'P',
                        groupValue: _selectedJenisKelamin,
                        onChanged: (value) {
                          setState(() {
                            _selectedJenisKelamin = value;
                          });
                        },
                        activeColor: primaryYellow,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Occupation Field (Required)
                _buildLabel('OCCUPATION *'),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: _selectedPekerjaanId,
                  decoration: _buildInputDecoration('Select occupation'),
                  items: _occupations.map((occupation) {
                    return DropdownMenuItem<int>(
                      value: occupation['id'] as int,
                      child: Text(occupation['name'] as String),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedPekerjaanId = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select your occupation';
                    }
                    return null;
                  },
                  style: const TextStyle(color: Colors.black),
                ),

                const SizedBox(height: 24),

                // Password Field
                _buildLabel('PASSWORD'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  style: const TextStyle(color: Colors.black),
                  decoration: _buildInputDecoration('Enter your password').copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        color: Colors.grey[600],
                      ),
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Confirm Password Field
                _buildLabel('CONFIRM PASSWORD'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: !_isConfirmPasswordVisible,
                  style: const TextStyle(color: Colors.black),
                  decoration: _buildInputDecoration('Confirm your password').copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        color: Colors.grey[600],
                      ),
                      onPressed: () {
                        setState(() {
                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // PIN Field (Optional)
                _buildLabel('PIN (Optional)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _pinController,
                  obscureText: !_isPinVisible,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.black),
                  decoration: _buildInputDecoration('Enter PIN (4-6 digits)').copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isPinVisible ? Icons.visibility : Icons.visibility_off,
                        color: Colors.grey[600],
                      ),
                      onPressed: () {
                        setState(() {
                          _isPinVisible = !_isPinVisible;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      if (value.length < 4 || value.length > 6) {
                        return 'PIN must be 4-6 digits';
                      }
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // Referral Member ID Field (Optional)
                _buildLabel('REFERRAL CODE (Optional)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _referralMemberIdController,
                  style: const TextStyle(color: Colors.black),
                  textCapitalization: TextCapitalization.characters,
                  decoration: _buildInputDecoration('Enter referral member ID'),
                  validator: (value) {
                    // Optional field, no validation needed
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.only(left: 8.0),
                  child: Text(
                    'If you have a referral code, enter it here. The referrer will receive 50 bonus points.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // SIGN UP Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(
                          color: Colors.white,
                          width: 1.5,
                        ),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            AppLocalizations.of(context)?.signUp ?? 'SIGN UP',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 30),

                // Login Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${AppLocalizations.of(context)?.alreadyHaveAccount ?? 'Already have an account?'} ",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },
                      child: Text(
                        AppLocalizations.of(context)?.login ?? 'LOG IN',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: Colors.white,
        letterSpacing: 0.5,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      hintText: hint,
      hintStyle: TextStyle(
        color: Colors.grey[400],
        fontSize: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
    );
  }
}

