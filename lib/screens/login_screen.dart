import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _shakeAnimation;

  bool _logoVisible = false;
  bool _formVisible = false;
  bool _isLoading = false;
  bool _isSuccess = false;
  bool _isError = false;

  double _buttonScale = 1.0;
  double _checkmarkScale = 0.0;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _shakeAnimation = Tween<double>(
      begin: -10,
      end: 10,
    ).chain(
      CurveTween(curve: Curves.elasticIn),
    ).animate(_controller);

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _logoVisible = true;
        });
      }
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _formVisible = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _shake() {
    _controller.reset();
    _controller.forward();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        content: Text(message),
      ),
    );
  }

  void _reset() {
    setState(() {
      _isError = false;
      _isSuccess = false;
      _isLoading = false;
      _checkmarkScale = 0.0;

      _emailController.clear();
      _passwordController.clear();
    });
  }

  Future<void> _login() async {
    setState(() {
      _isError = false;
      _isSuccess = false;
      _checkmarkScale = 0.0;
    });

    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      setState(() {
        _isError = true;
      });

      _shake();

      _showError("Будь ласка, заповніть усі поля");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (_emailController.text == "test@test.com" &&
        _passwordController.text == "123456") {
      setState(() {
        _isSuccess = true;
      });

      await Future.delayed(
        const Duration(milliseconds: 100),
      );

      if (!mounted) return;

      setState(() {
        _checkmarkScale = 1.0;
      });
    } else {
      setState(() {
        _isError = true;
      });

      _shake();

      _showError("Невірний email або пароль");

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _isError = false;
          });
        }
      });
    }
  }

  Widget _buildLoginForm() {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: child,
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: "Email",
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: "Password",
              prefixIcon: Icon(Icons.lock),
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 24),

          GestureDetector(
            onTapDown: (_) {
              setState(() {
                _buttonScale = 0.95;
              });
            },
            onTapUp: (_) {
              setState(() {
                _buttonScale = 1.0;
              });
            },
            onTapCancel: () {
              setState(() {
                _buttonScale = 1.0;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              transform: Matrix4.identity()
                ..scale(_buttonScale),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                  ),
                  onPressed: _login,
                  child: const Text(
                    "Login",
                  ),
                ),
              ),
            ),
          ),

          if (_isError)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                "❌ Invalid credentials",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSuccess() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedScale(
          scale: _checkmarkScale,
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          child: const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 100,
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          "Success!",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 20),

        ElevatedButton(
          onPressed: _reset,
          child: const Text("Try Again"),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Animated Login"),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: Colors.red,
          ),
        )
            : _isSuccess
            ? Center(
          child: _buildSuccess(),
        )
            : Stack(
          children: [
            Center(
              child: AnimatedOpacity(
                opacity: _logoVisible ? 1 : 0,
                duration: const Duration(
                  milliseconds: 800,
                ),
                child: const Icon(
                  Icons.lock,
                  size: 100,
                  color: Colors.red,
                ),
              ),
            ),

            AnimatedPositioned(
              duration: const Duration(
                milliseconds: 600,
              ),
              curve: Curves.easeOut,
              left: 24,
              right: 24,
              bottom: _formVisible ? 100 : -300,
              child: Card(
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: _buildLoginForm(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}