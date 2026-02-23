import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:bhumigold/wallet_topup_detail_page.dart';

class WalletTopupsPage extends StatefulWidget {
  const WalletTopupsPage({Key? key}) : super(key: key);

  @override
  State<WalletTopupsPage> createState() => _WalletTopupsPageState();
}

class _WalletTopupsPageState extends State<WalletTopupsPage> {
  final Color primaryColor = const Color(0xFF1F2937);
  final Color accentColor = const Color(0xFFD4AF37);
  final Color cardColor = Colors.white;
  final Color textColor = Colors.black87;
  
  // Filter state variables
  String _selectedStatus = 'all';
  String _selectedDuration = 'all';
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Icon(Icons.account_balance_wallet, color: accentColor),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                "Wallet Transactions",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 20
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips display
          if (_selectedStatus != 'all' || _selectedDuration != 'all' || _startDate != null)
            Container(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                children: [
                  if (_selectedStatus != 'all')
                    Chip(
                      label: Text('Status: ${_selectedStatus.toUpperCase()}'),
                      onDeleted: () => setState(() => _selectedStatus = 'all'),
                      backgroundColor: accentColor.withOpacity(0.2),
                    ),
                  if (_selectedDuration != 'all')
                    Chip(
                      label: Text('Duration: ${_selectedDuration.replaceAll('_', ' ').toUpperCase()}'),
                      onDeleted: () => setState(() => _selectedDuration = 'all'),
                      backgroundColor: accentColor.withOpacity(0.2),
                    ),
                  if (_startDate != null)
                    Chip(
                      label: Text('Custom: ${DateFormat('dd MMM yyyy').format(_startDate!)} - ${_endDate != null ? DateFormat('dd MMM yyyy').format(_endDate!) : 'Now'}'),
                      onDeleted: () => setState(() {
                        _startDate = null;
                        _endDate = null;
                      }),
                      backgroundColor: accentColor.withOpacity(0.2),
                    ),
                ],
              ),
            ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _buildFilteredStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Something went wrong',
                      style: TextStyle(color: textColor),
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: accentColor),
                  );
                }

                final allTopups = snapshot.data!.docs;
                final filteredTopups = _applyFilters(allTopups);

                if (filteredTopups.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No wallet top-ups found',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredTopups.length,
                  itemBuilder: (context, index) {
                    final topup = filteredTopups[index];
                    final data = topup.data() as Map<String, dynamic>;
                    
                    final amount = data['amount']?.toString() ?? '0';
                    final status = data['status'] ?? 'pending';
                    final timestamp = data['timestamp'] as Timestamp?;
                    final paymentScreenshot = data['paymentScreenshotUrl'] ?? '';
                    final email = data['email'];
                    final formattedDate = timestamp != null
                        ? DateFormat('dd MMM yyyy, hh:mm a').format(timestamp.toDate())
                        : 'Unknown date';

                    return Card(
                      color: cardColor,
                      elevation: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Amount: ₹$amount',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Email: $email',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _buildStatusChip(status),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  formattedDate,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            if (paymentScreenshot.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => WalletTopupDetailPage(
                                              topupId: topup.id,
                                              topupData: data,
                                            ),
                                          ),
                                        );
                                      },
                                      icon: const Icon(Icons.visibility, size: 16),
                                      label: const Text('View Details'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: accentColor,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    if (status == 'pending') ...[
                                      ElevatedButton(
                                        onPressed: () {
                                          _confirmPayment(topup.id, data);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: const Text('Confirm Payment'),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: () {
                                          _showRejectDialog(topup.id);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: const Text('Reject'),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Stream<QuerySnapshot> _buildFilteredStream() {
    // Fetch all wallet topups without any Firestore filtering
    return FirebaseFirestore.instance
        .collection('wallet_topups')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  List<QueryDocumentSnapshot> _applyFilters(List<QueryDocumentSnapshot> topups) {
    return topups.where((topup) {
      final data = topup.data() as Map<String, dynamic>;
      final timestamp = data['timestamp'] as Timestamp?;
      final status = data['status'] as String?;
      
      // Apply status filter on frontend
      if (_selectedStatus != 'all' && status != _selectedStatus) {
        return false;
      }
      
      // Apply duration filter
      if (_selectedDuration != 'all' && timestamp != null) {
        final now = DateTime.now();
        final topupDate = timestamp.toDate();
        
        switch (_selectedDuration) {
          case 'today':
            if (!_isSameDay(topupDate, now)) return false;
            break;
          case 'this_week':
            final weekStart = now.subtract(Duration(days: now.weekday - 1));
            if (topupDate.isBefore(weekStart)) return false;
            break;
          case 'this_month':
            if (topupDate.month != now.month || topupDate.year != now.year) return false;
            break;
          case 'last_30_days':
            final thirtyDaysAgo = now.subtract(const Duration(days: 30));
            if (topupDate.isBefore(thirtyDaysAgo)) return false;
            break;
        }
      }
      
      // Apply custom date range filter
      if (_startDate != null && timestamp != null) {
        final topupDate = timestamp.toDate();
        if (topupDate.isBefore(_startDate!)) return false;
        if (_endDate != null && topupDate.isAfter(_endDate!.add(const Duration(days: 1)))) return false;
      }
      
      return true;
    }).toList();
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }

  void _showFilterDialog() {
    // Create temporary variables for dialog state
    String tempSelectedStatus = _selectedStatus;
    String tempSelectedDuration = _selectedDuration;
    DateTime? tempStartDate = _startDate;
    DateTime? tempEndDate = _endDate;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Filter Transactions'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        _buildFilterChip('All', 'all', tempSelectedStatus, (value) {
                          setDialogState(() => tempSelectedStatus = value);
                        }),
                        _buildFilterChip('Pending', 'pending', tempSelectedStatus, (value) {
                          setDialogState(() => tempSelectedStatus = value);
                        }),
                        _buildFilterChip('Confirmed', 'confirmed', tempSelectedStatus, (value) {
                          setDialogState(() => tempSelectedStatus = value);
                        }),
                        _buildFilterChip('Rejected', 'rejected', tempSelectedStatus, (value) {
                          setDialogState(() => tempSelectedStatus = value);
                        }),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Duration:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        _buildFilterChip('All', 'all', tempSelectedDuration, (value) {
                          setDialogState(() => tempSelectedDuration = value);
                        }),
                        _buildFilterChip('Today', 'today', tempSelectedDuration, (value) {
                          setDialogState(() => tempSelectedDuration = value);
                        }),
                        _buildFilterChip('This Week', 'this_week', tempSelectedDuration, (value) {
                          setDialogState(() => tempSelectedDuration = value);
                        }),
                        _buildFilterChip('This Month', 'this_month', tempSelectedDuration, (value) {
                          setDialogState(() => tempSelectedDuration = value);
                        }),
                        _buildFilterChip('Last 30 Days', 'last_30_days', tempSelectedDuration, (value) {
                          setDialogState(() => tempSelectedDuration = value);
                        }),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Custom Date Range:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: tempStartDate ?? DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                setDialogState(() => tempStartDate = date);
                              }
                            },
                            child: Text(tempStartDate != null 
                                ? DateFormat('dd MMM yyyy').format(tempStartDate!) 
                                : 'Start Date'),
                          ),
                        ),
                        const Text(' - '),
                        Expanded(
                          child: TextButton(
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: tempEndDate ?? DateTime.now(),
                                firstDate: tempStartDate ?? DateTime(2020),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                setDialogState(() => tempEndDate = date);
                              }
                            },
                            child: Text(tempEndDate != null 
                                ? DateFormat('dd MMM yyyy').format(tempEndDate!) 
                                : 'End Date'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      tempSelectedStatus = 'all';
                      tempSelectedDuration = 'all';
                      tempStartDate = null;
                      tempEndDate = null;
                    });
                  },
                  child: const Text('Clear All'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedStatus = tempSelectedStatus;
                      _selectedDuration = tempSelectedDuration;
                      _startDate = tempStartDate;
                      _endDate = tempEndDate;
                    });
                    Navigator.of(context).pop();
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildFilterChip(String label, String value, String selectedValue, Function(String) onSelected) {
    final isSelected = selectedValue == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) => onSelected(value),
      selectedColor: accentColor.withOpacity(0.3),
      checkmarkColor: primaryColor,
    );
  }

  void _showRejectDialog(String topupId) {
    String selectedReason = '';
    final reasons = [
      'Amount mismatch',
      'Payment not received',
      'Invalid payment screenshot',
      'Duplicate transaction',
      'Insufficient payment proof',
      'Other'
    ];
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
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
                  const Text('Please select a reason for rejection:'),
                  const SizedBox(height: 16),
                  ...reasons.map((reason) => RadioListTile<String>(
                    title: Text(reason),
                    value: reason,
                    groupValue: selectedReason,
                    onChanged: (value) {
                      setDialogState(() => selectedReason = value!);
                    },
                  )).toList(),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: selectedReason.isNotEmpty ? () {
                    _rejectPayment(topupId, selectedReason);
                    Navigator.of(context).pop();
                  } : null,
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

  Future<void> _confirmPayment(String topupId, Map<String, dynamic> topupData) async {
    try {
      final amount = double.parse(topupData['amount'].toString());
      final userEmail = topupData['email'] ?? topupData['userId'];
      
      if (userEmail == null || userEmail.isEmpty) {
        throw Exception('User email not found');
      }

      // Start a batch write
      final batch = FirebaseFirestore.instance.batch();
      
      // Update topup status to confirmed
      final topupRef = FirebaseFirestore.instance.collection('wallet_topups').doc(topupId);
      batch.update(topupRef, {'status': 'confirmed'});
      
      // Get current user balance
      final userBalanceRef = FirebaseFirestore.instance.collection('userData').doc(userEmail).collection('balance').doc('current');
      final userBalanceDoc = await userBalanceRef.get();
      
      double currentBalance = 0.0;
      if (userBalanceDoc.exists) {
        currentBalance = double.parse(userBalanceDoc.data()?['amount']?.toString() ?? '0');
      }
      
      // Update user balance
      final newBalance = currentBalance + amount;
      batch.set(userBalanceRef, {
        'amount': newBalance,
        'lastUpdated': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      // Commit the batch
      await batch.commit();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment confirmed and ₹$amount credited to user account'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error confirming payment: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _rejectPayment(String topupId, String reason) async {
    try {
      await FirebaseFirestore.instance
          .collection('wallet_topups')
          .doc(topupId)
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
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error rejecting payment: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> updateTopupStatus(String topupId, String newStatus) async {
    try {
      await FirebaseFirestore.instance
          .collection('wallet_topups')
          .doc(topupId)
          .update({'status': newStatus});
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Top-up $newStatus successfully'),
          backgroundColor: newStatus == 'approved' ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}