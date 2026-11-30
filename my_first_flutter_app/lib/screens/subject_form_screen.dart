import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subject.dart';
import '../viewmodels/subject_viewmodel.dart';

class SubjectFormScreen extends StatefulWidget {
  final Subject? subject; // null = add mode

  const SubjectFormScreen({super.key, this.subject});

  @override
  State<SubjectFormScreen> createState() => _SubjectFormScreenState();
}

class _SubjectFormScreenState extends State<SubjectFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _codeCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _unitsCtrl;
  late final TextEditingController _descCtrl;

  bool _isSaving = false;

  bool get _isEdit => widget.subject != null;

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController(text: widget.subject?.subjectCode ?? '');
    _nameCtrl = TextEditingController(text: widget.subject?.subjectName ?? '');
    _unitsCtrl = TextEditingController(text: widget.subject?.units.toString() ?? '');
    _descCtrl = TextEditingController(text: widget.subject?.description ?? '');
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _unitsCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final subject = Subject(
        subjectId: widget.subject?.subjectId,
        subjectCode: _codeCtrl.text.trim(),
        subjectName: _nameCtrl.text.trim(),
        units: int.parse(_unitsCtrl.text.trim()),
        description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      );

      final vm = context.read<SubjectViewModel>();
      final ok = _isEdit ? await vm.update(subject) : await vm.create(subject);

      if (!mounted) return;
      if (ok) {
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Save failed. Check for duplicate subject code.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Subject' : 'Add Subject')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _codeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Subject Code',
                  hintText: 'e.g. CS101',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Subject Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _unitsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Units (1–6)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required.';
                  final n = int.tryParse(v.trim());
                  if (n == null || n < 1 || n > 6) return 'Enter 1–6.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_isEdit ? 'Save Changes' : 'Add Subject'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}