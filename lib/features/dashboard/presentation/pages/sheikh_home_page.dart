import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';

class SheikhHomePage extends StatelessWidget {
  const SheikhHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final name = state is Authenticated ? state.user.fullName : '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة الشيخ'),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthCubit>().signOut(),
          ),
        ],
      ),
      body: Center(child: Text('مرحبًا يا $name')),
    );
  }
}