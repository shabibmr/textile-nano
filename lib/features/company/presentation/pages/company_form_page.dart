import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/company.dart';
import '../bloc/company_bloc.dart';
import '../bloc/company_event.dart';
import '../bloc/company_state.dart';

class CompanyFormPage extends StatefulWidget {
  final Company? company;

  const CompanyFormPage({super.key, this.company});

  @override
  State<CompanyFormPage> createState() => _CompanyFormPageState();
}

class _CompanyFormPageState extends State<CompanyFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _companyNameController;
  late final TextEditingController _legalNameController;
  late final TextEditingController _addressController;
  late final TextEditingController _gstinController;
  late final TextEditingController _panController;
  late final TextEditingController _logoController;
  late final TextEditingController _baseCurrencyController;
  DateTime? _fiscalYearStart;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _companyNameController =
        TextEditingController(text: widget.company?.companyName ?? '');
    _legalNameController =
        TextEditingController(text: widget.company?.legalName ?? '');
    _addressController =
        TextEditingController(text: widget.company?.address ?? '');
    _gstinController = TextEditingController(text: widget.company?.gstin ?? '');
    _panController = TextEditingController(text: widget.company?.pan ?? '');
    _logoController = TextEditingController(text: widget.company?.logo ?? '');
    _baseCurrencyController = TextEditingController(
      text: widget.company?.baseCurrency ?? 'INR',
    );
    _fiscalYearStart = widget.company?.fiscalYearStart;
    _isActive = widget.company?.isActive ?? true;
  }

  @override
  void dispose() {
    _companyNameController.dispose();
    _legalNameController.dispose();
    _addressController.dispose();
    _gstinController.dispose();
    _panController.dispose();
    _logoController.dispose();
    _baseCurrencyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.company != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Company' : 'New Company'),
      ),
      body: BlocListener<CompanyBloc, CompanyState>(
        listener: (context, state) {
          if (state is CompanyOperationSuccess) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is CompanyError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _companyNameController,
                decoration: const InputDecoration(
                  labelText: 'Company Name',
                  hintText: 'Enter company name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter company name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _legalNameController,
                decoration: const InputDecoration(
                  labelText: 'Legal Name',
                  hintText: 'Enter legal name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  hintText: 'Enter company address',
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
              TextFormField(
                controller: _panController,
                decoration: const InputDecoration(
                  labelText: 'PAN',
                  hintText: 'Enter PAN (10 characters)',
                  border: OutlineInputBorder(),
                ),
                maxLength: 10,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _baseCurrencyController,
                decoration: const InputDecoration(
                  labelText: 'Base Currency',
                  hintText: 'Enter currency code (e.g., INR, USD)',
                  border: OutlineInputBorder(),
                ),
                maxLength: 3,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _fiscalYearStart ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) {
                    setState(() {
                      _fiscalYearStart = date;
                    });
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Fiscal Year Start',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _fiscalYearStart != null
                        ? DateFormat('yyyy-MM-dd').format(_fiscalYearStart!)
                        : 'Select fiscal year start date',
                  ),
                ),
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
                onPressed: _saveCompany,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
                child: Text(isEditing ? 'Update Company' : 'Create Company'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveCompany() {
    if (_formKey.currentState!.validate()) {
      final company = Company(
        id: widget.company?.id,
        companyName: _companyNameController.text,
        legalName: _legalNameController.text.isNotEmpty
            ? _legalNameController.text
            : null,
        address:
            _addressController.text.isNotEmpty ? _addressController.text : null,
        gstin: _gstinController.text.isNotEmpty ? _gstinController.text : null,
        pan: _panController.text.isNotEmpty ? _panController.text : null,
        logo: _logoController.text.isNotEmpty ? _logoController.text : null,
        fiscalYearStart: _fiscalYearStart,
        baseCurrency: _baseCurrencyController.text,
        isActive: _isActive,
      );

      if (widget.company != null) {
        context.read<CompanyBloc>().add(UpdateCompanyEvent(company));
      } else {
        context.read<CompanyBloc>().add(CreateCompanyEvent(company));
      }
    }
  }
}
