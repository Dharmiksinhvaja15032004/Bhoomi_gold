import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class WalletTopupDetailPage extends StatefulWidget {
  final String topupId;
  final Map<String, dynamic> topupData;

  const WalletTopupDetailPage({
    Key? key,
    required this.topupId,
    required this.topupData,
  }) : super(key: key);

  @override
  State<WalletTopupDetailPage> createState() => _WalletTopupDetailPageState();
}

class _WalletTopupDetailPageState extends State<WalletTopupDetailPage> {
  final Color primaryColor = const Color(0xFF1F2937);
  final Color accentColor = const Color(0xFFD4AF37);
  final Color cardColor = Colors.white;
  final Color textColor = Colors.black87;
  
  bool _isEditingAmount = false;
  late TextEditingController _amountController;
  
  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.topupData['amount']?.toString() ?? '0'
    );
  }
  
  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = widget.topupData['amount']?.toString() ?? '0';
    final status = widget.topupData['status'] ?? 'pending';
    final timestamp = widget.topupData['timestamp'] as Timestamp?;
    final userEmail =
        widget.topupData['email'] ?? widget.topupData['userId'] ?? 'Unknown';
    final paymentScreenshot = widget.topupData['paymentScreenshotUrl'] ?? '';

    final formattedDate = timestamp != null
        ? DateFormat('dd MMM yyyy, hh:mm a').format(timestamp.toDate())
        : 'Unknown date';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Icon(Icons.receipt_long, color: accentColor),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                "Transaction Details",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Transaction Summary Card
            Card(
              color: cardColor,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Transaction Summary',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildStatusChip(status),
                    const SizedBox(height: 16),
                    _buildAmountRow(amount),
                    _buildDetailRow(
                        'Transaction ID', widget.topupId, Icons.tag),
                    _buildDetailRow(
                        'Date & Time', formattedDate, Icons.access_time),
                    _buildDetailRow('User Email', userEmail, Icons.email),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Payment Screenshot Card
            if (paymentScreenshot.isNotEmpty) ...[
              Card(
                color: cardColor,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payment Screenshot',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        height: 300,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            paymentScreenshot,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  color: accentColor,
                                  value: loadingProgress.expectedTotalBytes !=
                                          null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.error,
                                        size: 50, color: Colors.red),
                                    SizedBox(height: 8),
                                    Text('Failed to load image'),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _showFullScreenImage(context, paymentScreenshot);
                          },
                          icon: const Icon(Icons.fullscreen, size: 20),
                          label: const Text('View Full Screen'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Action Buttons
            if (status == 'pending') ...[
              Card(
                color: cardColor,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Actions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              _confirmPayment();
                            },
                            icon: const Icon(Icons.check_circle, size: 20),
                            label: const Text('Confirm Payment'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12,horizontal: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              _showRejectDialog();
                            },
                            icon: const Icon(Icons.cancel, size: 20),
                            label: const Text('Reject'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12,horizontal: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAmountRow(String amount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.currency_rupee, size: 20, color: accentColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Amount',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!_isEditingAmount)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isEditingAmount = true;
                          });
                        },
                        child: Icon(
                          Icons.edit,
                          size: 16,
                          color: accentColor,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                if (_isEditingAmount)
                  Row(
                    children: [
                      const Text('₹', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      Expanded(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(
                            fontSize: 14,
                            color: textColor,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: const InputDecoration(
                            border: UnderlineInputBorder(),
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(vertical: 4),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _isEditingAmount = false;
                          });
                        },
                        child: Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _amountController.text = widget.topupData['amount']?.toString() ?? '0';
                            _isEditingAmount = false;
                          });
                        },
                        child: Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    '₹${_amountController.text}',
                    style: TextStyle(
                      fontSize: 14,
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: accentColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color chipColor;
    Color textColor;
    IconData icon;

    switch (status.toLowerCase()) {
      case 'approved':
        chipColor = Colors.green;
        textColor = Colors.white;
        icon = Icons.check_circle;
        break;
      case 'confirmed':
        chipColor = Colors.blue;
        textColor = Colors.white;
        icon = Icons.verified;
        break;
      case 'rejected':
        chipColor = Colors.red;
        textColor = Colors.white;
        icon = Icons.cancel;
        break;
      case 'pending':
      default:
        chipColor = Colors.orange;
        textColor = Colors.white;
        icon = Icons.pending;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: chipColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 4),
          Text(
            status.toUpperCase(),
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog.fullscreen(
          child: Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              title: const Text('Payment Screenshot'),
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              actions: [
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            body: Center(
              child: InteractiveViewer(
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        color: accentColor,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error, size: 50, color: Colors.red),
                          SizedBox(height: 8),
                          Text(
                            'Failed to load image',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmPayment() async {
    try {
      // Use the edited amount from the controller
      final amount = double.parse(_amountController.text);
      final userEmail =
          widget.topupData['email'] ?? widget.topupData['userId'];

      if (userEmail == null || userEmail.isEmpty) {
        throw Exception('User email not found');
      }
      

      // Start a batch write
      final batch = FirebaseFirestore.instance.batch();

      // Update topup status to confirmed and update amount if it was edited
      final topupRef = FirebaseFirestore.instance
          .collection('wallet_topups')
          .doc(widget.topupId);
      batch.update(topupRef, {
        'status': 'confirmed',
        'amount': amount, // Update with the edited amount
      });

      // Get current user balance
      final userBalanceRef = FirebaseFirestore.instance
          .collection('UserData')
          .doc(userEmail);
      final userBalanceDoc = await userBalanceRef.get();
      
      double currentBalance = 0.0;
      if (userBalanceDoc.exists) {
        currentBalance =
            double.parse(userBalanceDoc.data()?['balance']?.toString() ?? '0');
      }

      // Update user balance
      final newBalance = currentBalance + amount;
      batch.set(
          userBalanceRef,
          {
            'balance': newBalance,
            'lastBalanceUpdated': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true));

      // Commit the batch
      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Payment confirmed and ₹$amount credited to user account'),
          backgroundColor: Colors.green,
        ),
      );

      // Go back to previous screen
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error confirming payment: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showRejectDialog() {
    final List<String> rejectionReasons = [
      'Amount mismatch',
      'Payment not received',
      'Invalid screenshot',
      'Duplicate transaction',
      'Insufficient proof',
      'Other'
    ];

    String? selectedReason;
    final TextEditingController customReasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red),
                  const SizedBox(width: 8),
                  const Text('Reject Payment'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Please select a reason for rejection:',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 16),
                  ...rejectionReasons.map((reason) {
                    return RadioListTile<String>(
                      title: Text(reason),
                      value: reason,
                      groupValue: selectedReason,
                      onChanged: (value) {
                        setState(() {
                          selectedReason = value;
                        });
                      },
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    );
                  }).toList(),
                  if (selectedReason == 'Other') ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: customReasonController,
                      decoration: const InputDecoration(
                        labelText: 'Custom reason',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      maxLines: 2,
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: selectedReason != null
                      ? () {
                          Navigator.of(context).pop();
                          final finalReason = selectedReason == 'Other'
                              ? customReasonController.text.trim()
                              : selectedReason!;
                          _rejectPayment(finalReason);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Reject'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _rejectPayment(String reason) async {
    try {
      await FirebaseFirestore.instance
          .collection('wallet_topups')
          .doc(widget.topupId)
          .update({
        'status': 'rejected',
        'rejectionReason': reason,
        'rejectedAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment rejected: $reason'),
          backgroundColor: Colors.red,
        ),
      );

      // Go back to previous screen
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error rejecting payment: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
