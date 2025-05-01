import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:kuber/core/extensions/context_extension.dart';
import 'package:kuber/core/extensions/string_extension.dart';
import 'package:kuber/core/extensions/widget_extension.dart';
import 'package:kuber/product/db/db.dart';

import '../../../product/db/schema/account.schema.dart';

/// Created by Balaji Malathi on 4/24/2025 at 11:06.
class AccountCard extends StatefulWidget {
  final Account account;
  final VoidCallback onTap;

  const AccountCard({super.key, required this.account, required this.onTap});

  @override
  State<AccountCard> createState() => _AccountCardState();
}

class _AccountCardState extends State<AccountCard> {
  @override
  Widget build(BuildContext context) {
    return buildCard(widget.account, key: UniqueKey());
  }

  Widget buildCard(Account account, {required Key key}) {
    return AspectRatio(
      aspectRatio: 1.586,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          key: key,
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: GradientBoxBorder(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [context.colors.outline, context.colors.outlineVariant],
              ),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Balance",
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: context.colors.onSurface,
                        ),
                      ),
                      Text(
                        account.balance?.toAmount ?? '0',
                        style: TextStyle(
                          fontSize: 28,
                          color: context.colors.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    widget.account.icon ?? '',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ],
              ).pa(16),
              const Spacer(),
              widget.account.accountNumber != null
                  ? Text(
                    "•••• ${widget.account.accountNumber}",
                    style: TextStyle(
                      fontSize: 20,
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ).phv(16, 3)
                  : SizedBox.shrink(),
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: context.colors.outline, width: 1.0),
                  ),
                  color: context.colors.secondaryContainer,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(19),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Name",
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: context.colors.onSecondaryContainer,
                            ),
                          ),
                          Text(
                            account.name ?? '',
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: context.textTheme.bodyLarge?.copyWith(
                              color: context.colors.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Last updated",
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.colors.onSecondaryContainer,
                          ),
                        ),
                        Text(
                          (widget.account.updatedAt?.timeAgo() ??
                              widget.account.createdAt.timeAgo()),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: context.textTheme.bodyLarge?.copyWith(
                            color: context.colors.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ).pa(16),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 300.ms).moveY(begin: 30),
      ),
    );
  }
}
