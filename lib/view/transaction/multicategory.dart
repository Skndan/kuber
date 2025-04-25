// /// Created by Balaji Malathi on 4/25/2025 at 13:45.
// import 'package:flutter/material.dart';
// import 'package:flutter_form_builder/flutter_form_builder.dart';
//
// class MultiCategoryTransactionForm extends StatefulWidget {
//   const MultiCategoryTransactionForm({super.key});
//
//   @override
//   State<MultiCategoryTransactionForm> createState() =>
//       _MultiCategoryTransactionFormState();
// }
//
// class _MultiCategoryTransactionFormState
//     extends State<MultiCategoryTransactionForm> {
//   final _formKey = GlobalKey<FormBuilderState>();
//
//   final List<String> categories = ["Food", "Travel", "Shopping", "Bills"];
//   final List<String> selectedCategories = [];
//   final List<Map<String, dynamic>> transactions = [];
//
//   int currentStep = 0;
//
//   int step = 0;
//
//   void _selectCategory(String category) {
//     setState(() {
//       if (selectedCategories.contains(category)) {
//         selectedCategories.remove(category);
//       } else {
//         selectedCategories.add(category);
//       }
//     });
//   }
//
//   // void _onSubmitCategoryDetails() {
//   //   if (_formKey.currentState?.saveAndValidate() ?? false) {
//   //     final formData = _formKey.currentState!.value;
//   //
//   //
//   //     transactions.removeWhere((transaction) => transaction['category'] == selectedCategories[currentStep]);
//   //
//   //     transactions.add({
//   //       ...formData,
//   //       'category': selectedCategories[currentStep],
//   //     });
//   //
//   //
//   //     setState(() {
//   //       if (currentStep < selectedCategories.length - 1) {
//   //         currentStep++;
//   //         _formKey.currentState?.reset();
//   //       } else {
//   //         _showConfetti();
//   //       }
//   //     });
//   //   }
//   // }
//
//   void _showConfetti() {
//     showDialog(
//       context: context,
//       builder:
//           (_) => AlertDialog(
//             title: const Text("🎉 Done!"),
//             content: const Text("Your transactions have been logged."),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.of(context).pop(),
//                 child: const Text("Okay"),
//               ),
//             ],
//           ),
//     );
//   }
//
//   Widget _buildCategorySelection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text("Select Categories You Spent Today"),
//         const SizedBox(height: 12),
//         Wrap(
//           spacing: 10,
//           children:
//               categories.map((c) {
//                 final selected = selectedCategories.contains(c);
//                 return ChoiceChip(
//                   label: Text(c),
//                   selected: selected,
//                   onSelected: (_) => _selectCategory(c),
//                 );
//               }).toList(),
//         ),
//         const SizedBox(height: 24),
//         ElevatedButton(
//           onPressed:
//               selectedCategories.isNotEmpty
//                   ? () {
//                     setState(() {
//                       step = 1;
//                     });
//                   }
//                   : null,
//           child: const Text("Next"),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildTransactionForm() {
//     final category = selectedCategories[currentStep];
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           "Log expense for $category",
//           style: Theme.of(context).textTheme.titleMedium,
//         ),
//         const SizedBox(height: 12),
//         Expanded(
//           child: FormBuilder(
//             key: _formKey,
//             child: Column(
//               children: [
//                 FormBuilderTextField(
//                   name: 'amount',
//                   decoration: const InputDecoration(labelText: 'Amount'),
//                   keyboardType: TextInputType.number,
//                 ),
//                 FormBuilderTextField(
//                   name: 'account',
//                   decoration: const InputDecoration(labelText: 'Account'),
//                 ),
//                 FormBuilderDropdown(
//                   name: 'paymentMode',
//                   decoration: const InputDecoration(labelText: 'Payment Mode'),
//                   items:
//                       ['Cash', 'UPI', 'Card']
//                           .map(
//                             (pm) =>
//                                 DropdownMenuItem(value: pm, child: Text(pm)),
//                           )
//                           .toList(),
//                 ),
//                 FormBuilderTextField(
//                   name: 'merchant',
//                   decoration: const InputDecoration(labelText: 'Merchant'),
//                 ),
//                 FormBuilderTextField(
//                   name: 'description',
//                   decoration: const InputDecoration(labelText: 'Description'),
//                 ),
//                 const SizedBox(height: 24),
//
//                 TextButton(
//                   onPressed: () {
//                     if (currentStep < selectedCategories.length - 1) {
//                       setState(() {
//                         currentStep++;
//                         _formKey.currentState?.reset();
//                       });
//                     } else {
//                       _showConfetti();
//                     }
//                   },
//                   child: const Text("Skip"),
//                 ),
//                 ElevatedButton(
//                   onPressed: (){},
//                   child: Text(
//                     currentStep == selectedCategories.length - 1
//                         ? "Finish"
//                         : "Next",
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Log Transactions")),
//       body: step == 0 ? _buildCategorySelection() : _buildTransactionForm(),
//     );
//   }
// }
