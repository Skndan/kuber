/// Created by Balaji Malathi on 4/24/2025 at 11:08.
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
  String id;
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
    id: "1",
    name: "Cash",
    icon: "💵"
  ),
  AccountTypeList(
    id: "2",
    name: "Bank Account",
    icon: "🏦"
  ),
  AccountTypeList(
    id: "3",
    name: "Card",
    icon: "💳"
  ),
];
