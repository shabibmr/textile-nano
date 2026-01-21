import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/branch.dart';
import '../../../company/domain/entities/company.dart';
import '../../../company/presentation/bloc/company_bloc.dart';
import '../../../company/presentation/bloc/company_event.dart';
import '../../../company/presentation/bloc/company_state.dart';
import '../bloc/branch_bloc.dart';
import '../bloc/branch_event.dart';
import '../bloc/branch_state.dart';

class BranchFormPage extends StatefulWidget {
  final Branch? branch;

  const BranchFormPage({super.key, this.branch});

  @override
  State<BranchFormPage> createState() => _BranchFormPageState();
}

class _BranchFormPageState extends State<BranchFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _branchNameController;
  late final TextEditingController _branchCodeController;
  late final TextEditingController _addressController;
  late final TextEditingController _gstinController;
  int? _selectedCompanyId;
  bool _isActive = true;
  List<Company> _companies = [];

  @override
  void initState() {
    super.initState();
    _branchNameController = TextEditingController(
      text: widget.branch?.branchName ?? '',
    );
    _branchCodeController = TextEditingController(
      text: widget.branch?.branchCode ?? '',
    );
    _addressController = TextEditingController(
      text: widget.branch?.address ?? '',
    );
    _gstinController = TextEditingController(text: widget.branch?.gstin ?? '');
    _selectedCompanyId = widget.branch?.companyId;
    _isActive = widget.branch?.isActive ?? true;

    // Load companies for dropdown
    context.read<CompanyBloc>().add(LoadCompaniesEvent());
  }

  @override
  void dispose() {
    _branchNameController.dispose();
    _branchCodeController.dispose();
    _addressController.dispose();
    _gstinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.branch != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Branch' : 'New Branch')),
      body: MultiBlocListener(
        listeners: [
          BlocListener<BranchBloc, BranchState>(
            listener: (context, state) {
              if (state is BranchOperationSuccess) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.green,
                  ),
                );
              } else if (state is BranchError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
          BlocListener<CompanyBloc, CompanyState>(
            listener: (context, state) {
              if (state is CompaniesLoaded) {
                setState(() {
                  _companies = state.companies;
                });
              }
            },
          ),
        ],
        child: BlocBuilder<CompanyBloc, CompanyState>(
          builder: (context, companyState) {
            if (companyState is CompanyLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: _selectedCompanyId,
                    decoration: const InputDecoration(
                      labelText: 'Company',
                      hintText: 'Select company',
                      border: OutlineInputBorder(),
                    ),
                    items: _companies.map((company) {
                      return DropdownMenuItem(
                        value: company.id,
                        child: Text(company.companyName),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCompanyId = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select a company';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _branchNameController,
                    decoration: const InputDecoration(
                      labelText: 'Branch Name',
                      hintText: 'Enter branch name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter branch name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _branchCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Branch Code',
                      hintText: 'Enter branch code (e.g., MH-001)',
                      border: OutlineInputBorder(),
                    ),
                    maxLength: 50,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      hintText: 'Enter branch address',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _gstinController,
                    decoration: const InputDecoration(
                      labelText: 'GSTIN',
                      hintText: 'Enter GSTIN (15 characters)',
                      border: OutlineInputBorder(),
                    ),
                    maxLength: 15,
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Active'),
                    value: _isActive,
                    onChanged: (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _saveBranch,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                    child: Text(isEditing ? 'Update Branch' : 'Create Branch'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _saveBranch() {
    if (_formKey.currentState!.validate()) {
      final branch = Branch(
        id: widget.branch?.id,
        companyId: _selectedCompanyId!,
        branchName: _branchNameController.text,
        branchCode: _branchCodeController.text.isNotEmpty
            ? _branchCodeController.text
            : null,
        address: _addressController.text.isNotEmpty
            ? _addressController.text
            : null,
        gstin: _gstinController.text.isNotEmpty ? _gstinController.text : null,
        isActive: _isActive,
      );

      if (widget.branch != null) {
        context.read<BranchBloc>().add(UpdateBranchEvent(branch));
      } else {
        context.read<BranchBloc>().add(CreateBranchEvent(branch));
      }
    }
  }
}
