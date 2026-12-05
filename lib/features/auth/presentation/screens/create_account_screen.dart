import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_radii.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bars.dart';
import '../controllers/register_controller.dart';
import '../widgets/auth_components.dart';
import '../widgets/auth_scaffold.dart';

/// Registration screen matching Figma `Create account` (`36:307`).
class CreateAccountScreen extends GetView<RegisterController> {
  const CreateAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = controller.isLoading.value;
      final formError = controller.formError.value;
      final nameServerError = controller.fieldErrors['name'];
      final emailServerError = controller.fieldErrors['email'];
      final passwordServerError = controller.fieldErrors['password'];

      return AuthScaffold(
        topBar: AppBackTopBar(
          backLabel: 'Log in',
          onBack: isLoading ? null : controller.goToLogin,
        ),
        body: Form(
          key: controller.formKey,
          autovalidateMode: controller.autovalidateMode.value,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthScreenHeading(
                title: 'Create an account',
                subtitle: 'Use one account to buy and sell.',
              ),
              const SizedBox(height: 36),
              AppTextField(
                label: 'Full name',
                hintText: 'Your name',
                controller: controller.nameController,
                errorText: nameServerError,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                enabled: !isLoading,
                validator: controller.validateName,
                onChanged: (_) => controller.onFieldChanged('name'),
              ),
              const SizedBox(height: AppSpacing.s16),
              AppTextField(
                label: 'Email address',
                hintText: 'you@example.com',
                controller: controller.emailController,
                errorText: emailServerError,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                enabled: !isLoading,
                validator: controller.validateEmail,
                onChanged: (_) => controller.onFieldChanged('email'),
              ),
              const SizedBox(height: AppSpacing.s16),
              AppTextField(
                label: 'Password',
                hintText: 'At least 6 characters',
                controller: controller.passwordController,
                errorText: passwordServerError,
                obscureText: true,
                showObscureToggle: true,
                textInputAction: TextInputAction.done,
                enabled: !isLoading,
                validator: controller.validatePassword,
                onChanged: (_) => controller.onFieldChanged('password'),
                onSubmitted: (_) => controller.submit(),
              ),
              if (formError != null) ...[
                const SizedBox(height: AppSpacing.s16),
                AuthErrorBanner(message: formError),
              ],
            ],
          ),
        ),
        bottomActions: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppPrimaryButton(
              label: 'Create account',
              isLoading: isLoading,
              onPressed: controller.submit,
            ),
            const SizedBox(height: AppSpacing.s12),
            AuthTextLink(
              label: 'Already have an account? Log in',
              enabled: !isLoading,
              onTap: controller.goToLogin,
            ),
          ],
        ),
      );
    });
  }
}
