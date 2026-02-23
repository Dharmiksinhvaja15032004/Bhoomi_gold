import 'dart:convert';

import 'package:bhumigold/main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:phonepe_payment_sdk/phonepe_payment_sdk.dart';

class PhonePePayment extends StatefulWidget {
  final double amount;
  
  const PhonePePayment({
    Key? key,
    required this.amount,
  }) : super(key: key);

  @override
  State<PhonePePayment> createState() => _PhonePePaymentState();
}

class _PhonePePaymentState extends State<PhonePePayment> {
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
    
    // Update server with successful payment
    _updateServer();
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
  
  void _updateServer() async {
    try {
      await FirebaseFirestore.instance
          .collection('UserData')
          .doc(GlobalData.userEmail)
          .update({
        'balance': FieldValue.increment(widget.amount)
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment Successful! Balance updated.'),
          backgroundColor: Colors.green,
        ),
      );
      
      setState(() {
        result = "Payment Successful! Amount ₹${widget.amount} added to your account.";
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment successful but error updating balance: $e'),
          backgroundColor: Colors.orange,
        ),
      );
      setState(() {
        result = "Payment completed but balance update failed. Please contact support.";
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
        title: const Text('Payment'),
        backgroundColor: Colors.amber,
      ),
      body: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Amount to Pay: ₹${widget.amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: (_isLoading || _isProcessing) ? null : startTransaction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 50, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'Pay with PhonePe',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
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
                          ? 'Processing Payment...'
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
