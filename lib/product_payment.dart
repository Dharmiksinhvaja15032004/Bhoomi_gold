import 'dart:convert';

import 'package:bhumigold/main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:phonepe_payment_sdk/phonepe_payment_sdk.dart';

class ProductPayment extends StatefulWidget {
  final double amount;
  final String productName;
  final String productDescription;
  final String productImageUrl;
  
  const ProductPayment({
    Key? key,
    required this.amount,
    required this.productName,
    required this.productDescription,
    required this.productImageUrl,
  }) : super(key: key);

  @override
  State<ProductPayment> createState() => _ProductPaymentState();
}

class _ProductPaymentState extends State<ProductPayment> {
  String environmentValue = "SANDBOX";
  String appId = "";
  String merchantId = "M22YF3TMHL5NKUAT";
  bool enableLogs = true;

  String saltKey = "7b33559b-571d-4eb5-9b2b-858cb1c0a86b";
  String saltIndex = "1";

  String body = "";
  String callback = "https://webhook.site/77e26269-ec6c-4ca4-b0c5-689e32ff085c";
  String checksum = "";
  String packageName = "com.bhumigold.app";

  String apiEndPoint = "/pg/v1/pay";

  Object? result;
  bool _isLoading = false;
  bool _isProcessing = false;
  
  @override
  void initState() {
    initPayment();
    body = getCheckSumData().toString();
    super.initState();
  }

  void initPayment() {
    PhonePePaymentSdk.init(environmentValue, appId, merchantId, enableLogs)
        .then((isInitialized) => {
              setState(() {
                result = 'PhonePe Initialized - $isInitialized';
              })
            })
        .catchError((error) {
      handleError(error);
      return <dynamic>{};
    });
  }

  void handleError(error) {
    result = error;
  }

  void startTransaction() {
    setState(() {
      _isLoading = true;
    });
    
    PhonePePaymentSdk.startTransaction(body, callback, checksum, packageName)
        .then((response) => {
              setState(() {
                if (response != null) {
                  String status = response['status'].toString();
                  String error = response['error'].toString();
                  if (status == 'SUCCESS') {
                    _handlePaymentSuccess();
                  } else {
                    _handlePaymentError("Payment Failed: Status: $status, Error: $error");
                  }
                } else {
                  _handlePaymentError("Payment Flow Incomplete");
                }
                _isLoading = false;
              })
            })
        .catchError((error) {
      _handlePaymentError("Transaction Error: $error");
      setState(() {
        _isLoading = false;
      });
      return <dynamic>{};
    });
  }
  
  void _handlePaymentSuccess() {
    setState(() {
      _isProcessing = true;
    });
    
    // Record the purchase
    _recordPurchase();
  }
  
  void _handlePaymentError(String errorMessage) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: Colors.red,
      ),
    );
    setState(() {
      result = errorMessage;
    });
  }
  
  void _recordPurchase() async {
    try {
      String transactionId = "TXN${DateTime.now().millisecondsSinceEpoch}";
      
      // Record purchase in user's purchase history
      await FirebaseFirestore.instance
          .collection('UserData')
          .doc(GlobalData.userEmail)
          .collection('Purchases')
          .doc(transactionId)
          .set({
        'productName': widget.productName,
        'productDescription': widget.productDescription,
        'productImageUrl': widget.productImageUrl,
        'amount': widget.amount,
        'transactionId': transactionId,
        'purchaseDate': FieldValue.serverTimestamp(),
        'status': 'completed',
        'paymentMethod': 'PhonePe',
      });
      
      // Also update user's total purchases
      await FirebaseFirestore.instance
          .collection('UserData')
          .doc(GlobalData.userEmail)
          .update({
        'totalPurchases': FieldValue.increment(1),
        'totalSpent': FieldValue.increment(widget.amount),
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Purchase Successful! Your order has been recorded.'),
          backgroundColor: Colors.green,
        ),
      );
      
      setState(() {
        result = "Purchase Successful! Your ${widget.productName} has been ordered.";
      });
      
      // Navigate back to previous screen after a delay
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      });
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment successful but error recording purchase: $e'),
          backgroundColor: Colors.orange,
        ),
      );
      setState(() {
        result = "Payment completed but purchase record failed. Please contact support.";
      });
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  getCheckSumData() {
    final reqData = {
      "merchantId": merchantId,
      "merchantTransactionId": "MT${DateTime.now().millisecondsSinceEpoch}",
      "merchantUserId": "MUID${DateTime.now().millisecondsSinceEpoch}",
      "amount": (widget.amount * 100).toInt(), // Convert to paise
      "callbackUrl": callback,
      "mobileNumber": "8511801066",
      "paymentInstrument": {"type": "PAY_PAGE"}
    };

    String base64body = base64Encode(utf8.encode(json.encode(reqData)));
    checksum =
        '${sha256.convert(utf8.encode(base64body + apiEndPoint + saltKey)).toString()}###$saltIndex';
    return base64body;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Purchase'),
        backgroundColor: Colors.amber[800],
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Summary Card
                Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order Summary',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber[800],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                widget.productImageUrl,
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  width: 80,
                                  height: 80,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.productName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    widget.productDescription,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Divider(color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Amount:',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '₹${widget.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.amber[800],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                
                // Payment Button
                Container(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: (_isLoading || _isProcessing) ? null : startTransaction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[800],
                      foregroundColor: Colors.white,
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.payment,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Pay with PhonePe',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                // Security Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.security,
                        color: Colors.green[700],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Your payment is secured with 256-bit SSL encryption',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                
                // Result Display
                if (result != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "$result",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
          if (_isLoading || _isProcessing)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(
                      color: Colors.amber,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _isProcessing
                          ? 'Processing Purchase...'
                          : 'Initializing Payment...',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}