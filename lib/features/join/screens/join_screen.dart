import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/join_service.dart';
import '../widgets/invite_code_input.dart';
import '../widgets/bet_preview_card.dart';
import '../models/invite_data.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({Key? key}) : super(key: key);

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final _joinService = JoinService(FirebaseFirestore.instance, FirebaseAuth.instance);
  final _codeController = TextEditingController();
  
  bool _isLoading = false;
  String? _errorText;
  InviteData? _betPreview;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _validateCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorText = null;
      _betPreview = null;
    });

    try {
      final bet = await _joinService.getBetByInviteCode(code);
      setState(() {
        _betPreview = bet;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorText = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _handleJoin() async {
    if (_betPreview == null) return;

    setState(() => _isLoading = true);

    try {
      await _joinService.joinBet(_betPreview!.inviteCode);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully joined the bet!')),
        );
        Navigator.pop(context, true); // Return success
      }
    } catch (e) {
      setState(() {
        _errorText = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Bet'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InviteCodeInput(
              controller: _codeController,
              onSubmitted: _validateCode,
              isLoading: _isLoading,
              errorText: _errorText,
            ),
            if (_betPreview != null) ...[
              SizedBox(height: 24.h),
              BetPreviewCard(
                bet: _betPreview!,
                onJoin: _handleJoin,
                isLoading: _isLoading,
              ),
            ],
          ],
        ),
      ),
    );
  }
} 