/// Created by Balaji Malathi on 4/24/2025 at 11:08.
library;
//
// class Account {
//   String id;
//   String name;
//   String type;
//   String number;
//   int balance;
//
//   Account({
//     required this.id,
//     required this.name,
//     required this.type,
//     required this.number,
//     required this.balance,
//   });
// }
//
// List<Account> accounts = [
//   Account(
//     id: "1",
//     name: "Cash on Hand",
//     type: "cash",
//     number: "",
//     balance: 15000,
//   ),
//   Account(
//     id: "2",
//     name: "HDFC Bank",
//     type: "bank",
//     number: "XXXX4532",
//     balance: 45000,
//   ),
//   Account(
//     id: "3",
//     name: "ICICI Credit Card",
//     type: "credit",
//     number: "XXXX7890",
//     balance: 25000,
//   ),
// ];


class AccountTypeList {
  int id;
  String name;
  String icon;

  AccountTypeList({
    required this.id,
    required this.name,
    required this.icon
  });
}

List<AccountTypeList> accountList = [
  AccountTypeList(
    id: 1,
    name: "General",
    icon: "📁",
  ),
  AccountTypeList(
    id: 2,
    name: "Cash",
    icon: "💵",
  ),
  AccountTypeList(
    id: 3,
    name: "Credit Card",
    icon: "💳",
  ),
  AccountTypeList(
    id: 4,
    name: "Savings Account",
    icon: "🏦",
  ),
  AccountTypeList(
    id: 5,
    name: "Insurance",
    icon: "🛡️",
  ),
  AccountTypeList(
    id: 6,
    name: "Investment",
    icon: "📈",
  ),
  AccountTypeList(
    id: 7,
    name: "Loan",
    icon: "🧾",
  ),
  AccountTypeList(
    id: 8,
    name: "Mortgage",
    icon: "🏠",
  ),
  AccountTypeList(
    id: 9,
    name: "Wallet",
    icon: "👛",
  ),
];
