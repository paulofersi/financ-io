import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../viewmodels/auth_viewmodel.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authViewModelProvider).isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.pop()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recuperar senha',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enviaremos um link para seu e-mail',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            AppTextField(
              controller: _emailCtrl,
              label: 'E-mail',
              hint: 'seu@email.com',
              icon: Icons.email_outlined,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        await ref
                            .read(authViewModelProvider.notifier)
                            .resetPassword(_emailCtrl.text.trim());
                        if (!context.mounted) return;
                        final authState = ref.read(authViewModelProvider);
                        if (authState.isError) {
                          context.showSnack(authState.error!, isError: true);
                          return;
                        }
                        context.showSnack('E-mail de recuperação enviado!');
                        context.pop();
                      },
                child: const Text('Enviar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
