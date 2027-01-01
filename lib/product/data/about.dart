import 'package:flutter/material.dart';

/// Created by Balaji Malathi on 5/3/2025 at 21:19.
class AppInfo {
  final String releaseDate;
  final String developer;
  final String website;

  AppInfo({
    required this.releaseDate,
    required this.developer,
    required this.website,
  });
}

class SocialLink {
  final String name;
  final String url;
  final IconData icon;

  SocialLink({
    required this.name,
    required this.url,
    required this.icon,
  });
}

final appInfo = AppInfo(
  releaseDate: 'May 1, 2025',
  developer: 'Kuber Labs',
  website: 'https://kuber.money',
);

final socialLinks = [
  // SocialLink(
  //   name: 'Twitter',
  //   url: 'https://twitter.com/kuberfinance',
  //   icon: Icons.message,
  // ),
  // SocialLink(
  //   name: 'LinkedIn',
  //   url: 'https://linkedin.com/company/kuberfinance',
  //   icon: Icons.business,
  // ),
];
