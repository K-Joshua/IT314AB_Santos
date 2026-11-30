import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/enrollment.dart';
import '../models/grade.dart';
import '../viewmodels/grade_viewmodel.dart';

class GradeFormScreen extends StatefulWidget {
  final Enrollment enrollment;
  final Grade? grade; // null = add mode

  const GradeFormScreen({
    super.key,
    required this.enrollment,
    this.grade,
  });

  @override
  State<GradeFormScreen> createState() => _GradeFormScreenState();
}

class _GradeFormScreenState extends State<GradeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _valueCtrl;
  late final TextEditingController _remarksCtrl;
  bool _isSaving = false;

  bool get _isEdit => widget.grade != null;

  @override
  void initState() {
    super.initState();
    _valueCtrl = TextEditingController(
      text: widget.grade?.gradeValue.toString() ?? '',
    );
    _remarksCtrl = TextEditingController(
      text: widget.grade?.remarks ?? '',
    );
  }

  @override
  void dispose() {
    _valueCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final grade = Grade(
        gradeId: widget.grade?.gradeId,
        enrollmentId: widget.enrollment.enrollmentId!,
        gradeValue: double.parse(_valueCtrl.text.trim()),
        remarks: _remarksCtrl.text.trim().isEmpty ? null : _remarksCtrl.text.trim(),
      );

      final vm = context.read<GradeViewModel>();

      if (_isEdit) {
        final ok = await vm.update(grade);
        if (!mounted) return;
        if (ok) {
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to update grade.')),
          );
        }
      } else {
        final error = await vm.create(grade);
        if (!mounted) return;
        if (error == null) {
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error)),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Grade' : 'Add Grade')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Enrollment #${widget.enrollment.enrollmentId}'),
              const SizedBox(height: 16),

              TextFormField(
                controller: _valueCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Grade (0–100)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required.';
                  final n = double.tryParse(v.trim());
                  if (n == null || n < 0 || n > 100) return 'Enter 0–100.';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _remarksCtrl,
                decoration: const InputDecoration(
                  labelText: 'Remarks (optional)',
                  hintText: 'Passed / Failed',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _isSaving ? null : _submit,
                child: _isSaving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_isEdit ? 'Save Changes' : 'Save Grade'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}