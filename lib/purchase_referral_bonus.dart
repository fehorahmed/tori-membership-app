import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dialogs.dart';
import 'services/send_money_service.dart';
import 'state.dart';

Future<void> showPurchaseReferralBonus(
    BuildContext context, ToriState state) async {
  await openPage<void>(
    context,
    state,
    state.tr('Purchase Referral Bonus', 'কেনাকাটার রেফারেল বোনাস'),
    (_) => _PurchaseReferralBonusPage(state: state),
    accent: const Color(0xFFDB2777),
  );
  await state.loadDashboardData();
}

class _PurchaseReferralBonusPage extends StatefulWidget {
  final ToriState state;
  const _PurchaseReferralBonusPage({required this.state});

  @override
  State<_PurchaseReferralBonusPage> createState() =>
      _PurchaseReferralBonusPageState();
}

class _PurchaseReferralBonusPageState
    extends State<_PurchaseReferralBonusPage> {
  final _service = SendMoneyService();
  final _dateFormattingReady = initializeDateFormatting();
  Map<String, dynamic>? _summary, _pending;
  List<Map<String, dynamic>> _history = [];
  int _page = 1, _lastPage = 1;
  bool _loading = false, _paying = false;
  String? _message;

  ToriState get s => widget.state;
  String get _language => s.bengali ? 'bn' : 'en';
  String _storageKey(int customerId) => 'purchase_bonus_pending_$customerId';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _service.close();
    super.dispose();
  }

  Future<void> _load({bool more = false, bool keepMessage = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      if (!keepMessage) _message = null;
    });
    await _dateFormattingReady;
    if (!mounted) return;
    final result = await _service.send(
        'referrals/purchases?page=${more ? _page + 1 : 1}', _language);
    if (!mounted) return;
    if (result['success'] != true) {
      setState(() {
        _loading = false;
        _message = result['message'] as String?;
      });
      return;
    }

    final summary = Map<String, dynamic>.from(result['data'] as Map);
    final page = summary['history'] as Map;
    final history = (page['data'] as List)
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList();
    final prefs = await SharedPreferences.getInstance();
    final key = _storageKey(summary['customer_id'] as int);
    final raw = prefs.getString(key);
    var pending = raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    if (pending != null &&
        history.any((row) => row['request_key'] == pending!['request_key'])) {
      await prefs.remove(key);
      pending = null;
    }
    if (!mounted) return;
    setState(() {
      _summary = summary;
      _pending = pending;
      _history = more ? [..._history, ...history] : history;
      _page = page['current_page'] as int;
      _lastPage = page['last_page'] as int;
      _loading = false;
    });
  }

  Future<void> _payout() async {
    if (_paying || _loading || _summary == null) return;
    final amount = (_pending?['amount'] ?? _summary!['available']) as String;
    if ((double.tryParse(amount) ?? 0) <= 0) return;
    var pin = '';
    final confirmedPin = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.tr('Transfer to Savings', 'সঞ্চয়ে নিন')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.tr('Deposit ৳$amount into your Savings Account?',
                'আপনার সঞ্চয় হিসাবে ৳$amount জমা করবেন?')),
            TextField(
              autofocus: true,
              obscureText: true,
              maxLength: 6,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                  labelText: s.tr('6-digit PIN', '৬ সংখ্যার পিন')),
              onChanged: (value) => pin = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.tr('Cancel', 'বাতিল')),
          ),
          FilledButton(
            onPressed: () {
              if (pin.length == 6) Navigator.pop(context, pin);
            },
            child: Text(s.tr('Confirm', 'নিশ্চিত করুন')),
          ),
        ],
      ),
    );
    if (confirmedPin == null || !mounted) return;

    setState(() {
      _paying = true;
      _message = null;
    });
    final key = _storageKey(_summary!['customer_id'] as int);
    final request = _pending ??
        {'amount': amount, 'request_key': SendMoneyService.newKey()};
    final prefs = await SharedPreferences.getInstance();
    // Retry the same payout after an uncertain result without storing the PIN.
    await prefs.setString(key, jsonEncode(request));
    final result = await _service.send('referrals/purchases/payout', _language,
        body: {...request, 'pin': confirmedPin});
    final success = result['success'] == true;
    if (success || result['uncertain'] != true) await prefs.remove(key);
    if (!mounted) return;
    setState(() {
      _message = success
          ? s.tr('৳$amount deposited to Savings.', 'সঞ্চয়ে ৳$amount জমা হয়েছে।')
          : result['message'] as String?;
    });
    await _load(keepMessage: true);
    if (mounted) setState(() => _paying = false);
  }

  String _date(Object? value) {
    final time = DateTime.tryParse(value?.toString() ?? '');
    return time == null
        ? ''
        : DateFormat('dd MMM yyyy, HH:mm', _language).format(time.toLocal());
  }

  Widget _entry(Map<String, dynamic> row) {
    final openAt = DateTime.tryParse(row['available_at']?.toString() ?? '');
    final label = switch (row['event']) {
      'return' => s.tr('Product return deduction', 'পণ্য ফেরতের সমন্বয়'),
      'undo' => s.tr('Return deduction reversed', 'ফেরতের কর্তন বাতিল'),
      'payout' => s.tr('Paid to Savings', 'সঞ্চয়ে জমা হয়েছে'),
      _ => switch (row['status']) {
          'cancelled' => s.tr('Cancelled bonus', 'বোনাস বাতিল'),
          'pending' =>
            s.tr('Pending order settlement', 'অর্ডার নিষ্পত্তির অপেক্ষায়'),
          _ when openAt != null && openAt.isAfter(DateTime.now()) => s.tr(
              'Eligible on ${_date(row['available_at'])}',
              'নেওয়া যাবে ${_date(row['available_at'])} থেকে'),
          _ => s.tr('Earned bonus', 'অর্জিত বোনাস'),
        },
    };
    final description = [
      if (row['product'] != null) row['product'],
      if (row['quantity'] != null)
        s.tr('Qty ${row['quantity']}', 'পরিমাণ ${row['quantity']}'),
      if (row['reference'] != null) row['reference'],
      _date(row['event_at']),
    ].join(' · ');
    final amount = row['amount'] as String;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(description),
      trailing: Text(
          amount.startsWith('-') ? '−৳${amount.substring(1)}' : '৳$amount'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = _summary;
    final available = summary?['available'] as String? ?? '0.00';
    final canPayout = _pending != null || (double.tryParse(available) ?? 0) > 0;
    return RefreshIndicator(
      onRefresh: () => _load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (summary != null) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(s.tr('Available for Savings', 'সঞ্চয়ে নেওয়া যাবে')),
              trailing: Text('৳$available'),
            ),
            Text(s.tr(
                'Waiting: ৳${summary['pending']} · Paid: ৳${summary['paid']}',
                'অপেক্ষায়: ৳${summary['pending']} · সঞ্চয়ে জমা: ৳${summary['paid']}')),
            if ((double.tryParse('${summary['recovery_due']}') ?? 0) > 0)
              Text(s.tr(
                  'Return adjustment against future bonuses: ৳${summary['recovery_due']}',
                  'পরবর্তী বোনাস থেকে সমন্বয় হবে: ৳${summary['recovery_due']}')),
            const SizedBox(height: 12),
            Text(s.tr(
                'Bonuses can be transferred ${summary['hold_days']} days after order completion and full payment.',
                'অর্ডার সম্পন্ন ও পুরো মূল্য পরিশোধের ${summary['hold_days']} দিন পর বোনাস সঞ্চয়ে নেওয়া যাবে।')),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: canPayout && !_paying && !_loading ? _payout : null,
              child: Text(_pending == null
                  ? s.tr('Transfer to Savings', 'সঞ্চয়ে নিন')
                  : s.tr(
                      'Retry previous payout', 'আগের পেআউট আবার চেষ্টা করুন')),
            ),
            const Divider(),
            ..._history.map(_entry),
            if (_history.isEmpty && !_loading)
              Text(s.tr(
                  'No purchase bonuses yet.', 'এখনো কেনাকাটার বোনাস নেই।')),
            if (_page < _lastPage && !_loading)
              TextButton(
                onPressed: () => _load(more: true),
                child: Text(s.tr('Load more', 'আরও দেখুন')),
              ),
          ],
          if (_loading || _paying) const LinearProgressIndicator(),
          if (_message != null) Text(_message!),
          if (summary == null && !_loading)
            TextButton(
              onPressed: () => _load(),
              child: Text(s.tr('Try again', 'আবার চেষ্টা করুন')),
            ),
        ],
      ),
    );
  }
}
