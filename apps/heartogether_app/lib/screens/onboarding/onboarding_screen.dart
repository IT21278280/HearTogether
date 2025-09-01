import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/strings.dart';
import '../../main.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _job = TextEditingController();
  String _hearing = 'moderate';

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    final l = L(lang);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Create Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Row(children:[
                CircleAvatar(
                  radius: 40, 
                  backgroundColor: Colors.grey[300],
                  child: const Icon(Icons.person, size: 40, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(onPressed: (){}, icon: const Icon(Icons.upload), label: const Text('Upload Photo')),
              ]),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name, 
                decoration: InputDecoration(labelText: l.t('full_name')),
                validator: (value) => value?.isEmpty ?? true ? 'Name is required' : null,
              ), 
              const SizedBox(height: 8),
              TextFormField(
                controller: _job, 
                decoration: InputDecoration(labelText: l.t('job_education')),
                validator: (value) => value?.isEmpty ?? true ? 'Job/Education is required' : null,
              ), 
              const SizedBox(height: 8),
              DropdownButtonFormField(
                value: _hearing,
                decoration: InputDecoration(labelText: l.t('hearing_level')),
                items: [
                  DropdownMenuItem(value:'mild', child: Text(l.t('mild'))),
                  DropdownMenuItem(value:'moderate', child: Text(l.t('moderate'))),
                  DropdownMenuItem(value:'severe', child: Text(l.t('severe'))),
                ],
                onChanged: (v){ setState(()=> _hearing = v!); },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: (){ 
                    if(_formKey.currentState!.validate()){ 
                      context.go('/home'); 
                    } 
                  }, 
                  child: Text(l.t('continue'))
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
