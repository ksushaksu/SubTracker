import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://lwwkuuropljpnlibgpyp.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imx3d2t1dXJvcGxqcG5saWJncHlwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc3OTk1MjQsImV4cCI6MjA5MzM3NTUyNH0.I6ivwa4-QaZRGa4wIhuOQwqgpKIScenugsCaladc9zg',
  );

  // Добавь эти две строки:
  Intl.defaultLocale = 'ru_RU';
  await initializeDateFormatting('ru_RU');

  runApp(const SubTrackerApp());
}

class SubTrackerApp extends StatelessWidget {
  const SubTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SubTracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'SFProDisplay',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFAA7FC6),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// ============ ПРОВЕРКА АВТОРИЗАЦИИ ============
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      return const MainShell();
    }
    return const LoginPage();
  }
}

// ============ ОСНОВНАЯ ОБОЛОЧКА С НАВИГАЦИЕЙ ============
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    NotificationsPage(),
    ProfilePage(),
  ];

  void _goToPage(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        height: 65,
        padding: const EdgeInsets.only(top: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFEDE0F4),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(7),
            topRight: Radius.circular(7),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(26),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Главная
            IconButton(
              onPressed: () => _goToPage(0),
              icon: Icon(
                size: 36,
                _currentIndex == 0 ? Icons.home : Icons.home_outlined,
                color: _currentIndex == 0
                    ? const Color(0xFFAA7FC6)
                    : const Color(0xFF101A44),
              ),
            ),
            // Добавить
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddSubscriptionPage(),
                  ),
                );
              },
              icon: const Icon(
                Icons.add_circle_outline,
                size: 36,
                color: Color(0xFF101A44),
              ),
            ),
            // Профиль
            IconButton(
              onPressed: () => _goToPage(2),
              icon: Icon(
                size: 36,
                _currentIndex == 2 ? Icons.person : Icons.person_outlined,
                color: _currentIndex == 2
                    ? const Color(0xFFAA7FC6)
                    : const Color(0xFF101A44),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============ ЭКРАН ВХОДА ============
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Заполните все поля')));
      return;
    }

    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainShell()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Неверный email или пароль')),
        );
      }
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDE0F4),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 100,
              decoration: const BoxDecoration(
                color: Color(0xFFAA7FC6),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: const Column(mainAxisAlignment: MainAxisAlignment.center),
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Вход',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Migra',
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildTextField(
                    _emailController,
                    'Почта',
                    'example@mail.ru',
                    Icons.email_outlined,
                    false,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    _passwordController,
                    'Пароль',
                    'Введите пароль',
                    Icons.lock_outlined,
                    _obscurePassword,
                    suffix: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 170,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF101A44),
                        foregroundColor: Color(0xFFFFFEFF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35),
                        ),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 20,
                        ),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Color(0xFFFFFEFF),
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Войти',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SizedBox(height: 8),
                  const Text(
                    'или',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, color: Color(0xFF101A44)),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 270,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RegisterPage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFFEFF),
                        foregroundColor: const Color(0xFF101A44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35),
                        ),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 30,
                        ),
                      ),
                      child: const Text(
                        'Зарегистрироваться',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon,
    bool obscure, {
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: label == 'Почта'
          ? TextInputType.emailAddress
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFAA7FC6), width: 2),
        ),
      ),
    );
  }
}

// ============ ЭКРАН РЕГИСТРАЦИИ ============
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Заполните все поля')));
      return;
    }
    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароль должен быть минимум 6 символов')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainShell()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Ошибка: ${e.toString()}')));
      }
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDE0F4),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 100,
              decoration: const BoxDecoration(
                color: Color(0xFFAA7FC6),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const Text(
                    'Регистрация',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 48,
                      fontFamily: 'Migra',
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF101A44),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildTextField(
                    _nameController,
                    'Имя',
                    'Введите имя',
                    Icons.person_outline,
                    false,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    _emailController,
                    'Почта',
                    'example@mail.ru',
                    Icons.email_outlined,
                    false,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    _passwordController,
                    'Пароль',
                    'Минимум 6 символов',
                    Icons.lock_outlined,
                    _obscurePassword,
                    suffix: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 270,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFFEFF),
                        foregroundColor: const Color(0xFF101A44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(35),
                        ),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 30,
                        ),
                      ),
                      child: _loading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Color(0xFF101A44),
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Зарегистрироваться',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Уже есть аккаунт? '),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          'Войти',
                          style: TextStyle(
                            color: Color(0xFF101A44),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon,
    bool obscure, {
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: label == 'Почта'
          ? TextInputType.emailAddress
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFAA7FC6), width: 2),
        ),
      ),
    );
  }
}

// ============ ГЛАВНЫЙ ЭКРАН — СПИСОК ПОДПИСОК ============
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id;

    return Scaffold(
      backgroundColor: const Color(0xFFEDE0F4),
      appBar: AppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              iconSize: 36,
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsPage()),
                );
              },
            ),
          ),
        ],
        toolbarHeight: 150,
        title: const Text(
          'Мои подписки',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Migra',
            fontSize: 48,
          ),
        ),
        backgroundColor: const Color(0xFFEDE0F4),
        foregroundColor: const Color(0xFF101A44),
        centerTitle: true,
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: userId != null
            ? Supabase.instance.client
                  .from('subscriptions')
                  .select()
                  .eq('user_id', userId)
                  .order('next_billing_date')
            : null,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFAA7FC6)),
            );
          }

          final subscriptions = snapshot.data ?? [];

          if (subscriptions.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.subscriptions_rounded,
                    size: 80,
                    color: Color(0xFFAA7FC6),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'У вас пока нет подписок',
                    style: TextStyle(fontSize: 18, color: Color(0xFF101A44)),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Нажмите +, чтобы добавить',
                    style: TextStyle(fontSize: 14, color: Color(0xFF101A44)),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: subscriptions.length,
              itemBuilder: (context, index) {
                final sub = subscriptions[index];
                return _buildSubscriptionCard(sub);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildSubscriptionCard(Map<String, dynamic> sub) {
    final nextDate = DateTime.parse(
      sub['next_billing_date'].toString(),
    ).add(const Duration(days: 30));
    final formattedDate = DateFormat('d MMMM yyyy', 'ru').format(nextDate);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EditSubscriptionPage(subscription: sub),
            ),
          );
          if (result == true) setState(() {});
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFAA7FC6).withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.card_membership,
                  color: Color(0xFFAA7FC6),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sub['name'] ?? '',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF101A44),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Дата следующего списания: $formattedDate',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF101A44),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${sub['cost']} ${sub['currency'] ?? '₽'}'
                    .replaceAll('RUB', '₽')
                    .replaceAll('USD', '\$'),
                style: const TextStyle(
                  fontSize: 20,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF101A44),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============ ДОБАВЛЕНИЕ ПОДПИСКИ ============
class AddSubscriptionPage extends StatefulWidget {
  const AddSubscriptionPage({super.key});

  @override
  State<AddSubscriptionPage> createState() => _AddSubscriptionPageState();
}

class _AddSubscriptionPageState extends State<AddSubscriptionPage> {
  final _nameController = TextEditingController();
  final _costController = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 30));
  String _periodType = 'monthly';
  int _reminderDays = 3;

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final cost = double.tryParse(_costController.text.trim());
    final userId = Supabase.instance.client.auth.currentUser?.id;

    if (name.isEmpty || cost == null || userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните обязательные поля')),
      );
      return;
    }

    try {
      await Supabase.instance.client.from('subscriptions').insert({
        'user_id': userId,
        'name': name,
        'cost': cost,
        'next_billing_date': DateFormat('yyyy-MM-dd').format(_selectedDate),
        'period_type': _periodType,
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Подписка добавлена!')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Ошибка: ${e.toString()}')));
      }
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDE0F4),
      appBar: AppBar(
        toolbarHeight: 150,
        title: const Text(
          'Добавление\nподписки',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Migra',
            fontWeight: FontWeight.bold,
            fontSize: 48,
            height: 1.1,
          ),
        ),
        backgroundColor: const Color(0xFFEDE0F4),
        foregroundColor: const Color(0xFF101A44),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Название подписки',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: _inputDecoration('Например, Кинопоиск'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Стоимость',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _costController,
              keyboardType: TextInputType.number,
              decoration: _inputDecoration('Стоимость'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Дата оформления',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Color(0xFF101A44)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('d MMMM yyyy', 'ru').format(_selectedDate)),
                    const Icon(Icons.calendar_today, color: Color(0xFFAA7FC6)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Периодичность списания',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'monthly', label: Text('Месяц')),
                ButtonSegment(value: 'yearly', label: Text('Год')),
              ],
              selected: {_periodType},
              onSelectionChanged: (val) =>
                  setState(() => _periodType = val.first),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected))
                    return const Color(0xFFAA7FC6);
                  return const Color(0xFFFFFEFF);
                }),
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected))
                    return const Color(0xFFFFFEFF);
                  return const Color(0xFF101A44);
                }),
                side: WidgetStateProperty.all(BorderSide.none),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Напомнить за...',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              value: _reminderDays,
              decoration: _inputDecoration(''),
              items: [1, 2, 3, 5, 7]
                  .map((d) => DropdownMenuItem(value: d, child: Text('$d дн.')))
                  .toList(),
              onChanged: (val) => setState(() => _reminderDays = val!),
            ),
            const SizedBox(height: 32),
            Center(
              child: SizedBox(
                width: 250,
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFFEFF),
                    foregroundColor: Color(0xFF101A44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35),
                    ),
                  ),
                  child: const Text(
                    'Добавить подписку',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFAA7FC6), width: 2),
      ),
    );
  }
}

// ============ РЕДАКТИРОВАНИЕ / УДАЛЕНИЕ ПОДПИСКИ ============
class EditSubscriptionPage extends StatefulWidget {
  final Map<String, dynamic> subscription;
  const EditSubscriptionPage({super.key, required this.subscription});

  @override
  State<EditSubscriptionPage> createState() => _EditSubscriptionPageState();
}

class _EditSubscriptionPageState extends State<EditSubscriptionPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _costController;
  late DateTime _selectedDate;
  late String _periodType;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final sub = widget.subscription;
    _nameController = TextEditingController(text: sub['name'] ?? '');
    _costController = TextEditingController(
      text: sub['cost']?.toString() ?? '',
    );
    _selectedDate =
        DateTime.tryParse(sub['next_billing_date']?.toString() ?? '') ??
        DateTime.now();
    _periodType = sub['period_type'] ?? 'monthly';
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      await Supabase.instance.client
          .from('subscriptions')
          .update({
            'name': _nameController.text.trim(),
            'cost': double.tryParse(_costController.text.trim()) ?? 0,
            'next_billing_date': DateFormat('yyyy-MM-dd').format(_selectedDate),
            'period_type': _periodType,
          })
          .eq('id', widget.subscription['id']);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Изменения сохранены')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    }
    setState(() => _loading = false);
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить подписку?'),
        content: const Text('Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Удалить',
              style: TextStyle(color: Color(0xFFB70B0D)),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await Supabase.instance.client
          .from('subscriptions')
          .delete()
          .eq('id', widget.subscription['id']);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Подписка удалена')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDE0F4),
      appBar: AppBar(
        toolbarHeight: 150,
        title: Text(
          widget.subscription['name'] ?? 'Изменение\nподписки',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 48,
            height: 1.1,
          ),
        ),
        backgroundColor: const Color(0xFFEDE0F4),
        foregroundColor: const Color(0xFF101A44),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Название подписки',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: _inputDecoration(),
            ),
            const SizedBox(height: 20),
            const Text(
              'Стоимость',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _costController,
              keyboardType: TextInputType.number,
              decoration: _inputDecoration(),
            ),
            const SizedBox(height: 20),
            const Text(
              'Дата оформления',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Color(0xFF101A44)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('d MMMM yyyy', 'ru').format(_selectedDate)),
                    const Icon(Icons.calendar_today, color: Color(0xFFAA7FC6)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Периодичность списания',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'monthly', label: Text('Месяц')),
                ButtonSegment(value: 'yearly', label: Text('Год')),
              ],
              selected: {_periodType},
              onSelectionChanged: (val) =>
                  setState(() => _periodType = val.first),
            ),
            const SizedBox(height: 32),
            Center(
              child: SizedBox(
                width: 250,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFFEFF),
                    foregroundColor: Color(0xFF101A44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35),
                    ),
                  ),
                  child: const Text(
                    'Сохранить изменения',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 250,
                height: 50,
                child: OutlinedButton(
                  onPressed: _delete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Color(0xFFB70B0D),
                    side: const BorderSide(color: Color(0xFFB70B0D)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35),
                    ),
                  ),
                  child: const Text(
                    'Удалить подписку',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFAA7FC6), width: 2),
      ),
    );
  }
}

// ============ УВЕДОМЛЕНИЯ ============
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id;

    return Scaffold(
      backgroundColor: const Color(0xFFEDE0F4),
      appBar: AppBar(
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              iconSize: 36,
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsPage()),
                );
              },
            ),
          ),
        ],
        toolbarHeight: 150,
        title: const Text(
          'Уведомления',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Migra',
            fontWeight: FontWeight.bold,
            fontSize: 48,
            height: 1.1,
          ),
        ),
        backgroundColor: const Color(0xFFEDE0F4),
        foregroundColor: const Color(0xFF101A44),
        centerTitle: true,
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: userId != null
            ? Supabase.instance.client
                  .from('subscriptions')
                  .select()
                  .eq('user_id', userId)
                  .lte(
                    'next_billing_date',
                    DateTime.now()
                        .add(const Duration(days: 7))
                        .toIso8601String(),
                  )
                  .gte('next_billing_date', DateTime.now().toIso8601String())
                  .order('next_billing_date')
            : null,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFAA7FC6)),
            );
          }
          final subs = snapshot.data ?? [];

          if (subs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 80,
                    color: Color(0xFF101A44),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Нет предстоящих списаний',
                    style: TextStyle(fontSize: 18, color: Color(0xFF101A44)),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: subs.length,
            itemBuilder: (context, index) {
              final sub = subs[index];
              final nextDate = DateTime.parse(
                sub['next_billing_date'].toString(),
              );
              final daysLeft = nextDate.difference(DateTime.now()).inDays;
              final cost = sub['cost'].toString();
              final currency = (sub['currency'] ?? 'RUB').toString().replaceAll(
                'RUB',
                '₽',
              );

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 16,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xFFAA7FC6).withAlpha(25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.notifications_active,
                          color: Color(0xFFAA7FC6),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sub['name'] ?? '',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF101A44),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              daysLeft == 0
                                  ? 'Списание сегодня — $cost $currency'
                                  : daysLeft == 1
                                  ? 'Списание завтра — $cost $currency'
                                  : 'Через $daysLeft дн. — $cost $currency',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF101A44),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ============ ПРОФИЛЬ ============
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final name = user?.userMetadata?['name'] ?? 'Пользователь';
    final email = user?.email ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFEDE0F4),
      appBar: AppBar(
        toolbarHeight: 100,
        title: const Text(
          'Профиль',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Migra',
            fontWeight: FontWeight.bold,
            fontSize: 48,
            height: 1.1,
          ),
        ),
        backgroundColor: const Color(0xFFEDE0F4),
        foregroundColor: const Color(0xFF101A44),
        centerTitle: true,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              iconSize: 36,
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const NotificationsPage()),
                );
              },
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 48,
              backgroundColor: Color(0xFFAA7FC6),
              child: Icon(Icons.person, size: 48, color: Color(0xFFFFFEFF)),
            ),
            const SizedBox(height: 16),
            Text(
              name.toString(),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              email.toString(),
              style: const TextStyle(fontSize: 22, color: Color(0xFF101A44)),
            ),
            const SizedBox(height: 32),
            _buildMenuTile(
              Icons.person_outline,
              'Сменить имя пользователя',
              () => _showChangeNameDialog(context, name.toString()),
            ),
            _buildMenuTile(
              Icons.lock_outline,
              'Сменить пароль',
              () => _showChangePasswordDialog(context),
            ),
            _buildMenuTile(
              Icons.notifications_outlined,
              'Push-уведомления',
              () => _showNotificationsDialog(context),
            ),
            _buildMenuTile(Icons.info_outline, 'О приложении', () {
              showAboutDialog(
                context: context,
                applicationName: 'SubTracker',
                applicationVersion: '1.0.0',
                children: [
                  const Text('Приложение для учёта цифровых подписок'),
                ],
              );
            }),
            const Spacer(),
            Center(
              child: SizedBox(
                width: 250,
                height: 50,
                child: OutlinedButton(
                  onPressed: () async {
                    await Supabase.instance.client.auth.signOut();
                    if (context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginPage()),
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB70B0D),
                    side: const BorderSide(color: Color(0xFFB70B0D)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35),
                    ),
                  ),
                  child: const Text(
                    'Выйти из аккаунта',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangeNameDialog(BuildContext context, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Изменить имя'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Новое имя',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                await Supabase.instance.client.auth.updateUser(
                  UserAttributes(data: {'name': newName}),
                );
                if (mounted) {
                  Navigator.pop(ctx);
                  setState(() {});
                }
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _showNotificationsDialog(BuildContext context) {
    bool notificationsEnabled =
        Supabase
            .instance
            .client
            .auth
            .currentUser
            ?.userMetadata?['notifications_enabled'] ??
        true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Push-уведомления'),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Включить уведомления'),
              Switch(
                value: notificationsEnabled,
                activeColor: const Color(0xFFAA7FC6),
                onChanged: (val) async {
                  setDialogState(() => notificationsEnabled = val);
                  await Supabase.instance.client.auth.updateUser(
                    UserAttributes(data: {'notifications_enabled': val}),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Закрыть'),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Изменить пароль'),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Новый пароль',
            hintText: 'Минимум 6 символов',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () async {
              final newPassword = controller.text.trim();
              if (newPassword.length >= 6) {
                await Supabase.instance.client.auth.updateUser(
                  UserAttributes(password: newPassword),
                );
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Пароль изменён')),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Пароль должен быть минимум 6 символов'),
                  ),
                );
              }
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFAA7FC6), size: 22),
      title: Text(
        title,
        style: const TextStyle(fontSize: 18, color: Color(0xFF101A44)),
      ),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFF101A44)),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
