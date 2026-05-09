import 'package:flutter/material.dart';
import '../../data/services/firebase_service.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  bool isLoading = false;

  // Gunakan GlobalKey untuk validasi Form
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _pwController = TextEditingController();
  final _nameController = TextEditingController();

  // Fungsi untuk menerjemahkan Error Firebase ke Bahasa Indonesia
  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return "Email tidak terdaftar.";
      case 'wrong-password':
        return "Password salah.";
      case 'email-already-in-use':
        return "Email sudah digunakan oleh akun lain.";
      case 'invalid-email':
        return "Format email tidak valid.";
      case 'weak-password':
        return "Password terlalu lemah (minimal 6 karakter).";
      case 'network-request-failed':
        return "Koneksi internet bermasalah.";
      default:
        return "Terjadi kesalahan: $code";
    }
  }

  void _submit() async {
    // 1. Validasi Form secara lokal (Email & Password format)
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    final service = FirebaseService();

    try {
      if (isLogin) {
        await service.signIn(
          email: _emailController.text.trim(),
          password: _pwController.text.trim(),
        );
      } else {
        await service.signUp(
          email: _emailController.text.trim(),
          password: _pwController.text.trim(),
          name: _nameController.text.trim(),
        );
      }

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
      }
    } on Exception catch (e) {
      // 2. Tangkap error dan tampilkan pesan yang sudah diterjemahkan
      String errorMessage = "Gagal memproses data.";

      // Ambil kode error dari string Exception Firebase
      if (e.toString().contains('] ')) {
        String code = e.toString().split('] ')[0].split('/').last;
        errorMessage = _mapFirebaseError(code);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111319),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Form(
            key: _formKey, // Bungkus dengan Form
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock_person_rounded,
                  size: 80,
                  color: Color(0xFF818CF8),
                ),
                const SizedBox(height: 20),
                Text(
                  isLogin ? "Welcome Back" : "Register Account",
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 30),

                if (!isLogin)
                  _buildField(
                    _nameController,
                    "Full Name",
                    Icons.person,
                    validator: (v) =>
                        v!.isEmpty ? "Nama tidak boleh kosong" : null,
                  ),

                _buildField(
                  _emailController,
                  "Email",
                  Icons.email,
                  validator: (v) {
                    if (v!.isEmpty) return "Email tidak boleh kosong";
                    if (!v.contains('@')) return "Format email salah";
                    return null;
                  },
                ),

                _buildField(
                  _pwController,
                  "Password",
                  Icons.lock,
                  obscure: true,
                  validator: (v) =>
                      v!.length < 6 ? "Password minimal 6 karakter" : null,
                ),

                const SizedBox(height: 25),
                isLoading
                    ? const CircularProgressIndicator(color: Color(0xFF818CF8))
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF818CF8),
                          minimumSize: const Size(double.infinity, 55),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        onPressed: _submit,
                        child: Text(
                          isLogin ? "LOGIN" : "CREATE ACCOUNT",
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                TextButton(
                  onPressed: () => setState(() => isLogin = !isLogin),
                  child: Text(
                    isLogin
                        ? "Don't have an account? Register"
                        : "Already have an account? Login",
                    style: const TextStyle(color: Colors.white54),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        // Gunakan TextFormField untuk validasi
        controller: controller,
        obscureText: obscure,
        validator: validator,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white30),
          prefixIcon: Icon(icon, color: const Color(0xFF818CF8)),
          filled: true,
          fillColor: const Color(0xFF1E212A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          errorStyle: const TextStyle(color: Colors.redAccent),
        ),
      ),
    );
  }
}
