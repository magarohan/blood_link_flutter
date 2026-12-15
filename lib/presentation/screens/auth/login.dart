import 'package:blood_link/bloc/auth/main_bloc.dart';
import 'package:blood_link/bloc/auth/main_event.dart';
import 'package:blood_link/bloc/auth/main_state.dart';
import 'package:blood_link/core/constants/enums.dart';
import 'package:blood_link/core/constants/icons.dart';
import 'package:blood_link/presentation/screens/admin/admin_home.dart';
import 'package:blood_link/presentation/screens/auth/signup.dart';
import 'package:blood_link/presentation/screens/blood_bank.dart';
import 'package:blood_link/presentation/screens/home.dart';
import 'package:blood_link/presentation/widgets/custom_button_widget.dart';
import 'package:blood_link/presentation/widgets/custom_dropdown_widget.dart';
import 'package:blood_link/presentation/widgets/custom_text_field.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../config/app_config.dart';
import '../../../core/constants/colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  late AppConfig config;
  final List<String> userType = ["Donor", "Hospital", "Blood Bank", "Admin"];
  String? _selectedUserType;

  @override
  void initState() {
    super.initState();
    _selectedUserType = null;
    _initialize();
  }

  Future<void> _initialize() async {
    config = await AppConfig.loadFromAsset();
    if (mounted) {
      context.read<MainBloc>().add(AuthCheckRequested());
    }
  }

  void _login() {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Both Email and Password are required')),
      );
      return;
    }

    context.read<MainBloc>().add(LoginRequested(
          email: email,
          password: password,
        ));
  }

  void _handleNavigation(String userType) async {
    if (userType == 'admin') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const AdminHome()),
      );
    } else if (userType == 'donor') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else if (userType == 'bloodBank') {
      final prefs = await SharedPreferences.getInstance();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => BloodBankDashboard(
            bloodBankId: prefs.getString('bloodBankId') ?? '',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MainBloc, MainState>(
      listener: (context, state) {
        if (state.status == AppStatus.success && state.userType != null) {
          _handleNavigation(state.userType!);
        } else if (state.status == AppStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error ?? 'Authentication failed')),
          );
        }
      },
      child: BlocBuilder<MainBloc, MainState>(
        builder: (context, state) {
          if (state.status == AppStatus.loading && state.userType == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final isLoading = state.status == AppStatus.loading;
          final scheme = Theme.of(context).colorScheme;
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: MyColors.primarySoft,
                              shape: BoxShape.circle,
                            ),
                            child: Image.asset('assets/blood_drop.png',
                                height: 56),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Blood Link',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.primary,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Connecting donors with those in need',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 32),
                        CustomTextField(
                          icon: SvgPicture.asset(
                            kMailIcon,
                            colorFilter: ColorFilter.mode(
                                MyColors.primaryColor, BlendMode.srcIn),
                          ),
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          hint: "email@bloodlink.com",
                          label: "Email address",
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          isPassword: true,
                          label: "Password",
                          icon: SvgPicture.asset(
                            kPasswordIcon,
                            colorFilter: ColorFilter.mode(
                                MyColors.primaryColor, BlendMode.srcIn),
                          ),
                          controller: _passwordController,
                          hint: "Enter your password",
                        ),
                        const SizedBox(height: 16),
                        CustomDropdownWidget(
                          label: "User type",
                          items: userType,
                          value: _selectedUserType,
                          hint: "Select",
                          onChanged: (value) {
                            setState(() {
                              _selectedUserType = value;
                            });
                          },
                        ),
                        const SizedBox(height: 28),
                        CustomButton(
                          type: ButtonType.icon,
                          icon: kLoginIcon,
                          title: "Log in",
                          onPressed: _login,
                          iconSize: 20,
                          color: AppColors.kPrimary,
                          isIconAtFirst: true,
                          isLoading: isLoading,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                "New to Blood Link?",
                                style: TextStyle(
                                    color: scheme.onSurfaceVariant,
                                    fontSize: 13),
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 20),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SignupScreen(),
                              ),
                            );
                          },
                          child: const Text("Create an account"),
                        ),
                        const SizedBox(height: 28),
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: _ValueTile(
                                icon: Icons.favorite_outline,
                                title: "Be a donor",
                                subtitle: "Save lives",
                              ),
                            ),
                            Expanded(
                              child: _ValueTile(
                                icon: Icons.search,
                                title: "Find donors",
                                subtitle: "When you need it",
                              ),
                            ),
                            Expanded(
                              child: _ValueTile(
                                icon: Icons.groups_outlined,
                                title: "Build",
                                subtitle: "A healthier community",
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
          );
        },
      ),
    );
  }
}

class _ValueTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _ValueTile(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: scheme.primary, size: 22),
        ),
        const SizedBox(height: 8),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        Text(subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
      ],
    );
  }
}
