import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme/app_theme.dart';
import 'otp_verification_screen.dart';
import '../../features/home/presentation/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLogin = true;
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _departmentController = TextEditingController();

  String? _selectedUniversity;

  final List<String> _universities = [
    'İstanbul Teknik Üniversitesi (İTÜ)',
    'Boğaziçi Üniversitesi',
    'Yıldız Teknik Üniversitesi (YTÜ)',
    'Orta Doğu Teknik Üniversitesi (ODTÜ)',
    'Hacettepe Üniversitesi',
    'Diğer', //all universities added from supabase uni_name table
  ];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _surnameController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        if (_isLogin) {
          // --- LOGIN FLOW ---
          await Supabase.instance.client.auth.signInWithPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          // --- REGISTRATION FLOW ---
          final response = await Supabase.instance.client.auth.signUp(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
            data: {
              'full_name':
                  '${_nameController.text.trim()} ${_surnameController.text.trim()}',
              'first_name': _nameController.text.trim(),
              'last_name': _surnameController.text.trim(),
              'department': _departmentController.text.trim(),
              'university': _selectedUniversity,
            },
          );

          if (!mounted) return;

          if (response.session != null) {
            // Logged in immediately (Email confirm disabled?) or mail adress can confirmed by the user auto serv
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          } else {
            // Email confirmation needed
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  '📨 Doğrulama e-postası gönderildi.\nLütfen Gelen Kutunuzu ve Spam (Gereksiz) klasörünü kontrol edin.\n(Kod yerine Link gelmiş olabilir)',
                ),
                backgroundColor: Colors.green.shade600,
                behavior: SnackBarBehavior.floating,
              ),
            );

            // Navigate to OTP
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => OtpVerificationScreen(
                  email: _emailController.text.trim(),
                  correctCode: '', // Not needed for Supabase
                ),
              ),
            );
          }
        }
      } on AuthException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.message),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Hata: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lütfen email adresinizi girin';
    }
    // Strict EDU validation ONLY for Registration and direct login service!!
    if (!_isLogin) {
      final eduRegex = RegExp(
        r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.(edu|edu\.tr)$",
      );
      if (!eduRegex.hasMatch(value)) {
        return 'Kayıt için .edu uzantılı öğrenci maili gereklidir.';
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                // Header
                Text(
                  _isLogin ? "Tekrar Hoşgeldin!" : "Kampüse Katıl",
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isLogin
                      ? "Giriş yaparak kampüs pazarını keşfetmeye devam et."
                      : "Öğrenci e-postanla doğrulanmış hesabını oluştur.",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 48),

                // Name Only for Registration
                if (!_isLogin)
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: "Ad",
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (val) =>
                              (val?.isEmpty ?? true) ? "Ad gerekli" : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _surnameController,
                          decoration: const InputDecoration(
                            labelText: "Soyad",
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (val) =>
                              (val?.isEmpty ?? true) ? "Soyad gerekli" : null,
                        ),
                      ),
                    ],
                  ),
                if (!_isLogin) const SizedBox(height: 16),

                // Email Field
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: "Öğrenci E-postası",
                    prefixIcon: Icon(Icons.email_outlined),
                    hintText: "ornek@ytu.edu.tr",
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 16),

                // Password Field (Restored)
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: "Şifre",
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                  validator: (val) => (val?.length ?? 0) < 6
                      ? "Şifre en az 6 karakter olmalı"
                      : null,
                ),
                const SizedBox(height: 16),

                // Department Only for Registration
                if (!_isLogin)
                  TextFormField(
                    controller: _departmentController,
                    decoration: const InputDecoration(
                      labelText: "Bölüm",
                      prefixIcon: Icon(Icons.school_outlined),
                    ),
                    validator: (val) =>
                        (val?.isEmpty ?? true) ? "Bölüm gerekli" : null,
                  ),
                if (!_isLogin) const SizedBox(height: 16),

                // University Dropdown (Registration Only)
                if (!_isLogin)
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: "Üniversite Seçin",
                      prefixIcon: Icon(Icons.account_balance_outlined),
                    ),
                    isExpanded: true, // Fix for overflow
                    value: _selectedUniversity,
                    items: _universities.map((uni) {
                      return DropdownMenuItem(
                        value: uni,
                        child: Text(uni, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) =>
                        setState(() => _selectedUniversity = val),
                    validator: (val) =>
                        val == null ? "Lütfen üniversitenizi seçin" : null,
                  ),

                if (!_isLogin) const SizedBox(height: 24),

                // Login/Register Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(_isLogin ? "Giriş Yap" : "Kayıt Ol & Doğrula"),
                ),

                const SizedBox(height: 32),

                // Toggle Mode
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_isLogin ? "Hesabın yok mu?" : "Zaten üye misin?"),
                    TextButton(
                      onPressed: () => setState(() {
                        _isLogin = !_isLogin;
                        _formKey.currentState?.reset();
                        // Clear password on toggle for UX
                        _passwordController.clear();
                      }),
                      child: Text(
                        _isLogin ? "Kayıt Ol" : "Giriş Yap",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
//Supabase oAuth2.0 login and register correction code problem = code 40251