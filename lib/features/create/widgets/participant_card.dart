import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// A card widget for selecting the bet participant in the bet creation flow
class ParticipantCard extends StatefulWidget {
  /// Callback when participant selection is updated
  final Function({
    required bool isSelf,
    String? invitedUserId,
    required bool isValid,
  }) onParticipantUpdated;

  /// Optional initial values for copying an existing bet
  final bool? initialIsSelf;
  final String? initialInvitedUserId;

  const ParticipantCard({
    super.key,
    required this.onParticipantUpdated,
    this.initialIsSelf,
    this.initialInvitedUserId,
  });

  @override
  State<ParticipantCard> createState() => _ParticipantCardState();
}

class _ParticipantCardState extends State<ParticipantCard> {
  late bool _isSelf;
  String? _invitedUserId;
  final _inviteCodeController = TextEditingController();
  String? _errorMessage;
  bool _isValidating = false;

  @override
  void initState() {
    super.initState();
    _isSelf = widget.initialIsSelf ?? true;
    _invitedUserId = widget.initialInvitedUserId;
    _validateAndNotify();
  }

  @override
  void dispose() {
    _inviteCodeController.dispose();
    super.dispose();
  }

  void _validateAndNotify() {
    String? error;

    if (!_isSelf && _invitedUserId == null) {
      error = 'Please enter and validate an invite code';
    }

    setState(() => _errorMessage = error);

    widget.onParticipantUpdated(
      isSelf: _isSelf,
      invitedUserId: _invitedUserId,
      isValid: error == null,
    );
  }

  Future<void> _handleInviteCode() async {
    final code = _inviteCodeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an invite code')),
      );
      return;
    }

    setState(() {
      _isValidating = true;
      _errorMessage = null;
    });

    try {
      // Query Firestore for the invite code
      final inviteSnapshot = await FirebaseFirestore.instance
          .collection('invites')
          .where('code', isEqualTo: code)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (inviteSnapshot.docs.isEmpty) {
        setState(() {
          _errorMessage = 'Invalid or expired invite code';
          _invitedUserId = null;
        });
        return;
      }

      final inviteData = inviteSnapshot.docs.first.data();
      final userId = inviteData['userId'] as String;

      // Verify the user still exists
      final userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (!userSnapshot.exists) {
        setState(() {
          _errorMessage = 'User no longer exists';
          _invitedUserId = null;
        });
        return;
      }

      setState(() {
        _invitedUserId = userId;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error validating invite code';
        _invitedUserId = null;
      });
    } finally {
      setState(() => _isValidating = false);
      _validateAndNotify();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Participant',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (_errorMessage != null)
                    Text(
                      _errorMessage!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 16.h),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment<bool>(
                    value: true,
                    label: Text('Bet on Myself'),
                    icon: Icon(Icons.person),
                  ),
                  ButtonSegment<bool>(
                    value: false,
                    label: Text('Invite Friend'),
                    icon: Icon(Icons.person_add),
                  ),
                ],
                selected: {_isSelf},
                onSelectionChanged: (Set<bool> selection) {
                  setState(() {
                    _isSelf = selection.first;
                    if (_isSelf) {
                      _invitedUserId = null;
                      _inviteCodeController.clear();
                      _errorMessage = null;
                    }
                    _validateAndNotify();
                  });
                },
              ),
              if (!_isSelf) ...[
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inviteCodeController,
                        decoration: InputDecoration(
                          labelText: 'Friend\'s Invite Code',
                          hintText: 'Enter code to invite',
                          border: OutlineInputBorder(),
                          errorText: _errorMessage,
                          suffixIcon: _isValidating
                              ? SizedBox(
                                  width: 20.w,
                                  height: 20.w,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : null,
                        ),
                        enabled: !_isValidating,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    ElevatedButton(
                      onPressed: _isValidating ? null : _handleInviteCode,
                      child: const Text('Validate'),
                    ),
                  ],
                ),
                if (_invitedUserId != null) ...[
                  SizedBox(height: 16.h),
                  Card(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Padding(
                      padding: EdgeInsets.all(8.w),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              'Friend invited successfully!',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                            ),
                            onPressed: () {
                              setState(() {
                                _invitedUserId = null;
                                _inviteCodeController.clear();
                                _validateAndNotify();
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
} 