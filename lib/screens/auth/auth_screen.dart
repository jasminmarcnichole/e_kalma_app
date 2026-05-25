import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/app_user.dart';
import '../../services/firebase_user_service.dart';
import '../../widgets/app_logo.dart';

const _deepGreen = Color(0xFF123524);
const _pineGreen = Color(0xFF0F5132);
const _sage = Color(0xFF9CAF62);
const _mist = Color(0xFFF5F8F1);
const _softGreen = Color(0xFFEAF4E4);
const _textMuted = Color(0xFF567262);

class AuthScreen extends StatefulWidget {
  final void Function(String name, String email, UserRole role) onLoginSuccess;
  final void Function(String name, String email) onRegisterSuccess;

  const AuthScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onRegisterSuccess,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool loading = false;
  UserRole selectedRole = UserRole.student;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  Future<void> handleAuth() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (!isLogin && name.isEmpty) {
      return showMessage('Please enter your name.');
    }
    if (email.isEmpty || !email.contains('@')) {
      return showMessage('Please enter a valid email address.');
    }
    if (password.length < 6) {
      return showMessage('Password must be at least 6 characters.');
    }
    if (!isLogin && password != confirmPassword) {
      return showMessage('Passwords do not match.');
    }

    setState(() => loading = true);

    try {
      if (FirebaseUserService.available) {
        if (isLogin) {
          final user = await FirebaseUserService.signIn(
            email: email,
            password: password,
            selectedRole: selectedRole,
          );
          if (!mounted) return;
          widget.onLoginSuccess(user.name, user.email, user.role);
        } else {
          await FirebaseUserService.registerStudent(
            name: name,
            email: email,
            password: password,
          );
          if (!mounted) return;
          widget.onRegisterSuccess(name, email);
        }
        return;
      }

      showMessage('Firebase is unavailable. Continuing in local offline mode.');
      if (isLogin) {
        widget.onLoginSuccess(
          selectedRole == UserRole.counselor
              ? 'Counselor Account'
              : 'Student User',
          email,
          selectedRole,
        );
      } else {
        widget.onRegisterSuccess(name, email);
      }
    } on FirebaseAuthException catch (error) {
      showMessage(_authErrorMessage(error));
    } catch (error) {
      showMessage('Firebase sign-in failed: ${error.toString()}');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void setAuthMode(bool login) {
    setState(() {
      isLogin = login;
      if (!isLogin) {
        selectedRole = UserRole.student;
      }
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(behavior: SnackBarBehavior.floating, content: Text(message)),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _mist,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                const _AuthTopBand(),
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 48,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 4),
                        const Center(
                          child: AppLogo(
                            width: 300,
                            height: 128,
                            borderRadius: BorderRadius.all(Radius.circular(20)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _AuthCard(
                          isLogin: isLogin,
                          selectedRole: selectedRole,
                          nameController: nameController,
                          emailController: emailController,
                          passwordController: passwordController,
                          confirmPasswordController: confirmPasswordController,
                          hidePassword: hidePassword,
                          hideConfirmPassword: hideConfirmPassword,
                          onModeChanged: setAuthMode,
                          onRoleChanged: (role) {
                            setState(() => selectedRole = role);
                          },
                          onTogglePassword: () {
                            setState(() => hidePassword = !hidePassword);
                          },
                          onToggleConfirmPassword: () {
                            setState(
                              () => hideConfirmPassword = !hideConfirmPassword,
                            );
                          },
                          onSubmit: loading ? null : () => handleAuth(),
                          loading: loading,
                        ),
                        const SizedBox(height: 18),
                        _AuthFooter(
                          isLogin: isLogin,
                          onPressed: () => setAuthMode(!isLogin),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AuthTopBand extends StatelessWidget {
  const _AuthTopBand();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        height: 250,
        decoration: const BoxDecoration(
          color: _deepGreen,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
        ),
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  final bool isLogin;
  final UserRole selectedRole;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool hidePassword;
  final bool hideConfirmPassword;
  final ValueChanged<bool> onModeChanged;
  final ValueChanged<UserRole> onRoleChanged;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final VoidCallback? onSubmit;
  final bool loading;

  const _AuthCard({
    required this.isLogin,
    required this.selectedRole,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.hidePassword,
    required this.hideConfirmPassword,
    required this.onModeChanged,
    required this.onRoleChanged,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.onSubmit,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 28,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthModeSwitch(isLogin: isLogin, onChanged: onModeChanged),
          const SizedBox(height: 24),
          Text(
            isLogin ? 'Welcome back' : 'Create your account',
            style: const TextStyle(
              color: _deepGreen,
              fontSize: 28,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isLogin
                ? 'Sign in to continue your calm wellness space.'
                : 'Start with a student account and personalize your plan.',
            style: const TextStyle(
              color: _textMuted,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 22),
          if (isLogin)
            Row(
              children: [
                Expanded(
                  child: RoleButton(
                    title: 'Student',
                    subtitle: 'Wellness tools',
                    icon: Icons.person_outline,
                    selected: selectedRole == UserRole.student,
                    onTap: () => onRoleChanged(UserRole.student),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RoleButton(
                    title: 'Counselor',
                    subtitle: 'Support desk',
                    icon: Icons.support_agent_outlined,
                    selected: selectedRole == UserRole.counselor,
                    onTap: () => onRoleChanged(UserRole.counselor),
                  ),
                ),
              ],
            )
          else
            const _StudentAccountNotice(),
          const SizedBox(height: 20),
          if (!isLogin) ...[
            AuthTextField(
              controller: nameController,
              label: 'Full Name',
              icon: Icons.person_outline,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
          ],
          AuthTextField(
            controller: emailController,
            label: 'Email Address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          AuthTextField(
            controller: passwordController,
            label: 'Password',
            icon: Icons.lock_outline,
            obscureText: hidePassword,
            textInputAction: isLogin
                ? TextInputAction.done
                : TextInputAction.next,
            suffixIcon: IconButton(
              onPressed: onTogglePassword,
              icon: Icon(
                hidePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
          if (!isLogin) ...[
            const SizedBox(height: 14),
            AuthTextField(
              controller: confirmPasswordController,
              label: 'Confirm Password',
              icon: Icons.lock_reset_outlined,
              obscureText: hideConfirmPassword,
              textInputAction: TextInputAction.done,
              suffixIcon: IconButton(
                onPressed: onToggleConfirmPassword,
                icon: Icon(
                  hideConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onSubmit,
              icon: loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(isLogin ? Icons.login : Icons.person_add_alt_1),
              label: Text(
                loading
                    ? 'Connecting...'
                    : isLogin
                    ? 'Login'
                    : 'Register',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _pineGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _authErrorMessage(FirebaseAuthException error) {
  return switch (error.code) {
    'operation-not-allowed' =>
      'Enable Email/Password sign-in in Firebase Authentication first.',
    'user-not-found' => 'No Firebase account found for this email.',
    'wrong-password' || 'invalid-credential' => 'Incorrect email or password.',
    'email-already-in-use' => 'This email is already registered.',
    'weak-password' => 'Use a stronger password.',
    'counselor-role-required' =>
      'This Firebase account is not marked as a counselor yet.',
    _ => error.message ?? 'Firebase authentication failed.',
  };
}

class AuthModeSwitch extends StatelessWidget {
  final bool isLogin;
  final ValueChanged<bool> onChanged;

  const AuthModeSwitch({
    super.key,
    required this.isLogin,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5EA),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: _AuthModeTab(
              label: 'Sign in',
              selected: isLogin,
              onTap: () => onChanged(true),
            ),
          ),
          Expanded(
            child: _AuthModeTab(
              label: 'Create',
              selected: !isLogin,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AuthModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: selected ? _deepGreen : _textMuted,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class RoleButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const RoleButton({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? _softGreen : const Color(0xFFF9FBF7),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? _sage : const Color(0xFFE2EADF),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 34,
                    width: 34,
                    decoration: BoxDecoration(
                      color: selected ? _pineGreen : Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: selected ? Colors.white : _pineGreen,
                      size: 19,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    color: selected ? _sage : const Color(0xFFB8C4B0),
                    size: 18,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  color: _deepGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudentAccountNotice extends StatelessWidget {
  const _StudentAccountNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _softGreen,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD8E7CF)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_outlined, color: _pineGreen),
          SizedBox(width: 11),
          Expanded(
            child: Text(
              'Student accounts can be created in the app. Counselor accounts are managed through the E-Kalma website.',
              style: TextStyle(
                color: _deepGreen,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          color: _textMuted,
          fontWeight: FontWeight.w600,
        ),
        prefixIcon: Icon(icon, color: _pineGreen),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFF8FBF6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE2EADF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _sage, width: 1.6),
        ),
      ),
    );
  }
}

class _AuthFooter extends StatelessWidget {
  final bool isLogin;
  final VoidCallback onPressed;

  const _AuthFooter({required this.isLogin, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: _pineGreen),
      child: Text(
        isLogin
            ? 'No account yet? Create one'
            : 'Already have an account? Login',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}
