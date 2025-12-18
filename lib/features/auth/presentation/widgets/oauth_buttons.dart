import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';

class OAuthButtons extends StatelessWidget {
  const OAuthButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Google Sign In Button
            OutlinedButton.icon(
              onPressed: isLoading
                  ? null
                  : () {
                      context.read<AuthBloc>().add(
                        const SignInWithGoogleEvent(),
                      );
                    },
              icon: Image.asset(
                'assets/images/google_logo.png',
                height: 24,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.g_mobiledata, size: 24),
              ),
              label: const Text('Continue with Google'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: Theme.of(context).colorScheme.outline),
              ),
            ),

            const SizedBox(height: 12),

            // Apple Sign In Button
            OutlinedButton.icon(
              onPressed: isLoading
                  ? null
                  : () {
                      context.read<AuthBloc>().add(
                        const SignInWithAppleEvent(),
                      );
                    },
              icon: const Icon(Icons.apple, size: 24),
              label: const Text('Continue with Apple'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: Theme.of(context).colorScheme.outline),
              ),
            ),
          ],
        );
      },
    );
  }
}
