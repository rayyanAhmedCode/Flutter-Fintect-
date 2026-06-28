import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../theme.dart';
import '../../models/transaction.dart';
import '../../viewmodels/transaction_viewmodel.dart';
import '../../widgets/glass_card.dart';

class TransactionDetailView extends ConsumerWidget {
  final Transaction transaction;

  const TransactionDetailView({Key? key, required this.transaction}) : super(key: key);

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: LuminousTheme.surfaceMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Delete Transaction?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        content: Text(
          'This action will permanently delete this financial record and revert any monthly spending boundaries linked to it.',
          style: GoogleFonts.plusJakartaSans(color: LuminousTheme.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.plusJakartaSans(color: LuminousTheme.secondaryText),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LuminousTheme.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              Navigator.of(context).pop(); // Close confirm dialog
              final success = await ref
                  .read(transactionProvider.notifier)
                  .deleteTransaction(transaction.id);

              if (success && context.mounted) {
                Navigator.of(context).pop(); // Close detail sheet
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Transaction successfully deleted.'),
                    backgroundColor: LuminousTheme.error,
                  ),
                );
              }
            },
            child: Text(
              'Delete',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateFormat = DateFormat('EEEE, MMMM dd, yyyy - hh:mm a');

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        decoration: BoxDecoration(
          color: LuminousTheme.surfaceBase.withOpacity(0.9),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(32),
          ),
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.1), width: 1.5),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pull handle visual
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Large transaction amount view
            Text(
              transaction.isIncome ? 'INCOME SOURCE' : 'EXPENSE OUTFLOW',
              style: GoogleFonts.plusJakartaSans(
                color: transaction.isIncome ? LuminousTheme.success : LuminousTheme.primary,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${transaction.isIncome ? '+' : '-'}${currencyFormat.format(transaction.amount)}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: transaction.isIncome ? LuminousTheme.success : Colors.white,
              ),
            ),
            const SizedBox(height: 32),

            // Metadata card
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildDetailRow(context, 'Category', transaction.category, Icons.category_outlined),
                  const Divider(color: Colors.white10, height: 24),
                  _buildDetailRow(context, 'Source', transaction.paymentMethod, Icons.payment_outlined),
                  const Divider(color: Colors.white10, height: 24),
                  _buildDetailRow(context, 'Timestamp', dateFormat.format(transaction.date), Icons.calendar_today_outlined),
                  if (transaction.notes.isNotEmpty) ...[
                    const Divider(color: Colors.white10, height: 24),
                    _buildDetailRow(context, 'Memo/Note', transaction.notes, Icons.note_alt_outlined),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Translucent simulated receipt mockup
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.02),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.04)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.document_scanner_outlined, color: LuminousTheme.secondaryText, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verified Digital Invoice',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Match ID: tx_hash_${transaction.id * 8329}',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: LuminousTheme.secondaryText.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.verified, color: LuminousTheme.primary, size: 20),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Action row (Delete & Close)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LuminousTheme.error.withOpacity(0.1),
                      foregroundColor: LuminousTheme.error,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                    ).copyWith(
                      side: ButtonStyleButton.allOrNull(
                        const BorderSide(color: LuminousTheme.error, width: 1.0),
                      ),
                    ),
                    onPressed: () => _confirmDelete(context, ref),
                    icon: const Icon(Icons.delete_outline, size: 20),
                    label: Text(
                      'Delete Record',
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LuminousTheme.surfaceHigh,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Close Details',
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String title, String value, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: LuminousTheme.secondaryText),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: LuminousTheme.secondaryText.withOpacity(0.6),
              ),
            ),
          ],
        ),
        Flexible(
          child: Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
