import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/worker.dart';

class BuilderManagerScreen extends StatefulWidget {
  const BuilderManagerScreen({super.key});

  @override
  State<BuilderManagerScreen> createState() => _BuilderManagerScreenState();
}

class _BuilderManagerScreenState extends State<BuilderManagerScreen> {
  int _currentIndex = 0;
  final List<Worker> _workers = [
    Worker(
      name: 'Said Bro',
      role: 'Labour',
      dailyRate: 150,
      daysWorked: 1,
      daysAbsent: 0,
      phone: '+212600000000',
      movements: [
        MoneyMovement(amount: 0, note: 'Initial balance'),
      ],
    ),
    Worker(
      name: 'Ali',
      role: 'Labour',
      dailyRate: 120,
      daysWorked: 0,
      daysAbsent: 1,
      phone: '+212611111111',
      movements: [],
    ),
  ];

  void _addWorkedDay(Worker worker) {
    setState(() => worker.daysWorked += 1);
  }

  void _addAbsentDay(Worker worker) {
    setState(() => worker.daysAbsent += 1);
  }

  void _addPayment(Worker worker, double amount, String note) {
    if (amount == 0) return;
    setState(() => worker.movements.add(MoneyMovement(amount: amount, note: note)));
  }

  Future<void> _shareStatus(Worker worker) async {
    final balanceText = worker.balance >= 0
        ? 'I owe you \$${worker.balance.toStringAsFixed(0)}'
        : 'You were overpaid by \$${worker.balance.abs().toStringAsFixed(0)}';
    final settleText = worker.balance < 0
        ? '\nYou need ${worker.daysToSettle} day(s) to balance.'
        : '';

    final message = '''
Hi ${worker.name},
Here is your latest status:
- Daily rate: \$${worker.dailyRate.toStringAsFixed(0)}
- Days worked: ${worker.daysWorked}
- Days absent: ${worker.daysAbsent}
- Earned: \$${worker.totalEarned.toStringAsFixed(0)}
- Paid: \$${worker.totalPaid.toStringAsFixed(0)}
$balanceText$settleText
''';

    final phone = worker.phone?.replaceAll(RegExp(r'[^0-9+]'), '') ?? '';
    final link = Uri.parse('https://wa.me/${phone.isNotEmpty ? phone : ''}?text=${Uri.encodeComponent(message)}');

    final launched = await launchUrl(link, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open WhatsApp')),
      );
    }
  }

  void _openTimeSheet(Worker worker) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.work_outline),
              title: const Text('Add worked day'),
              onTap: () {
                _addWorkedDay(worker);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.event_busy),
              title: const Text('Add absent day'),
              onTap: () {
                _addAbsentDay(worker);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openPaymentSheet(Worker worker) {
    final controller =
        TextEditingController(text: worker.dailyRate.toStringAsFixed(0));
    String note = 'Advance/Payment';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pay or advance money to ${worker.name}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '\$',
                helperText:
                    'Positive = you give money. Negative = worker returns money.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (value) => note = value,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final parsed = double.tryParse(controller.text) ?? 0;
                  _addPayment(worker, parsed, note.isEmpty ? 'Payment' : note);
                  Navigator.pop(context);
                },
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('Builder Manager', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Track workers, days & salary', style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
      body: _currentIndex == 0 ? _workersTab() : _summaryTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.group_outlined),
            label: 'Workers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Summary',
          ),
        ],
      ),
    );
  }

  Widget _workersTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _workers.length,
      itemBuilder: (context, index) {
        final worker = _workers[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: _workerCard(worker),
        );
      },
    );
  }

  Widget _workerCard(Worker worker) {
    final balance = worker.balance;
    final owesColor = balance >= 0 ? Colors.green : Colors.red;
    final balanceLabel = balance >= 0 ? 'Balance Owed' : 'Overpaid';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  child: Icon(Icons.person),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(worker.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600)),
                      Text(worker.role,
                          style:
                              TextStyle(color: Colors.grey[600], fontSize: 13)),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Share on WhatsApp',
                  icon: const Icon(Icons.share_outlined, color: Colors.green),
                  onPressed: () => _shareStatus(worker),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _infoRow(Icons.attach_money, 'Daily Rate',
                '\$${worker.dailyRate.toStringAsFixed(0)}'),
            _infoRow(Icons.calendar_month, 'Days Worked', '${worker.daysWorked}'),
            _infoRow(Icons.event_busy_outlined, 'Absent Days',
                '${worker.daysAbsent}'),
            const Divider(height: 20),
            _infoRow(Icons.trending_up_outlined, 'Total Earned',
                '\$${worker.totalEarned.toStringAsFixed(0)}'),
            _infoRow(Icons.payments_outlined, 'Total Paid',
                '\$${worker.totalPaid.toStringAsFixed(0)}'),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              decoration: BoxDecoration(
                color: owesColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    balanceLabel,
                    style: TextStyle(color: owesColor, fontWeight: FontWeight.w600),
                  ),
                  Text('\$${balance.toStringAsFixed(0)}',
                      style: TextStyle(
                          color: owesColor, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            if (worker.daysToSettle > 0) ...[
              const SizedBox(height: 6),
              Text(
                'Needs ${worker.daysToSettle} day(s) to compensate overpayment.',
                style: const TextStyle(fontSize: 13, color: Colors.redAccent),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _openTimeSheet(worker),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1D63F0),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Track Time'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _openPaymentSheet(worker),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF06C167),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Add Payment'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryTab() {
    final totalWorkers = _workers.length;
    final totalWorked =
        _workers.fold<int>(0, (sum, worker) => sum + worker.daysWorked);
    final totalAbsent =
        _workers.fold<int>(0, (sum, worker) => sum + worker.daysAbsent);
    final totalEarned =
        _workers.fold<double>(0, (sum, worker) => sum + worker.totalEarned);
    final totalPaid =
        _workers.fold<double>(0, (sum, worker) => sum + worker.totalPaid);
    final outstanding = totalEarned - totalPaid;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _summaryCard(
              icon: Icons.group,
              color: Colors.blue,
              title: 'Total Workers',
              value: '$totalWorkers',
            ),
            _summaryCard(
              icon: Icons.calendar_month,
              color: Colors.green,
              title: 'Days Worked',
              value: '$totalWorked',
            ),
            _summaryCard(
              icon: Icons.event_busy,
              color: Colors.red,
              title: 'Days Absent',
              value: '$totalAbsent',
            ),
            _summaryCard(
              icon: Icons.attach_money,
              color: Colors.purple,
              title: 'Total Payroll',
              value: '\$${totalEarned.toStringAsFixed(0)}',
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('Worker Details',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._workers.map((worker) {
          final color = worker.balance >= 0 ? Colors.green : Colors.red;
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: ListTile(
              title: Text(worker.name),
              subtitle: Text(worker.role),
              trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '\$${worker.balance.toStringAsFixed(0)}',
                    style: TextStyle(
                        color: color, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text('${worker.daysWorked} day(s)',
                      style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: outstanding >= 0
                ? Colors.green.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Net balance (all workers)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                '\$${outstanding.toStringAsFixed(0)}',
                style: TextStyle(
                    color: outstanding >= 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
  }) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 48) / 2,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 14),
              Text(value,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(title, style: TextStyle(color: Colors.grey[600])),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.grey[700]),
              const SizedBox(width: 6),
              Text(label),
            ],
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
