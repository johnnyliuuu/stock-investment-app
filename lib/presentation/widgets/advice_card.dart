import 'package:flutter/material.dart';
import '../../domain/entities/advice.dart';

class AdviceCard extends StatelessWidget {
  final InvestmentAdvice advice;

  const AdviceCard({super.key, required this.advice});

  @override
  Widget build(BuildContext context) {
    final actionColor = _getActionColor(advice.action);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 頭部：建議動作
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: actionColor.withOpacity(0.1),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: actionColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    advice.actionText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '信心度 ${advice.confidence}%',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: advice.confidence / 100,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation(actionColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 目標價與止損價
                if (advice.targetPrice != null || advice.stopLoss != null)
                  Row(
                    children: [
                      if (advice.targetPrice != null)
                        Expanded(
                          child: _buildPriceInfo(
                            context,
                            '目標價',
                            '\$${advice.targetPrice!.toStringAsFixed(2)}',
                            advice.potentialGainPercent != null
                                ? '+${advice.potentialGainPercent!.toStringAsFixed(1)}%'
                                : null,
                            Colors.green,
                          ),
                        ),
                      if (advice.targetPrice != null && advice.stopLoss != null)
                        const SizedBox(width: 16),
                      if (advice.stopLoss != null)
                        Expanded(
                          child: _buildPriceInfo(
                            context,
                            '止損價',
                            '\$${advice.stopLoss!.toStringAsFixed(2)}',
                            advice.potentialLossPercent != null
                                ? '${advice.potentialLossPercent!.toStringAsFixed(1)}%'
                                : null,
                            Colors.red,
                          ),
                        ),
                    ],
                  ),

                if (advice.targetPrice != null || advice.stopLoss != null)
                  const SizedBox(height: 16),

                // 風險等級
                Row(
                  children: [
                    const Icon(Icons.warning_amber, size: 20),
                    const SizedBox(width: 8),
                    Text('風險等級：${advice.riskLevelText}'),
                  ],
                ),

                const SizedBox(height: 16),

                // 建議理由
                Text(
                  '分析依據',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...advice.reasons.map((reason) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(reason.typeIcon, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              reason.typeText,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              reason.description,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        _getImpactIcon(reason.impact),
                        size: 16,
                        color: _getImpactColor(reason.impact),
                      ),
                    ],
                  ),
                )),

                // 有效期限
                const Divider(),
                Text(
                  '建議有效至 ${_formatDate(advice.validUntil)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceInfo(
    BuildContext context,
    String label,
    String price,
    String? percentage,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            price,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (percentage != null)
            Text(
              percentage,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
        ],
      ),
    );
  }

  Color _getActionColor(AdviceAction action) {
    switch (action) {
      case AdviceAction.buy:
        return Colors.green;
      case AdviceAction.sell:
        return Colors.red;
      case AdviceAction.hold:
        return Colors.orange;
    }
  }

  IconData _getImpactIcon(ReasonImpact impact) {
    switch (impact) {
      case ReasonImpact.positive:
        return Icons.thumb_up;
      case ReasonImpact.negative:
        return Icons.thumb_down;
      case ReasonImpact.neutral:
        return Icons.remove;
    }
  }

  Color _getImpactColor(ReasonImpact impact) {
    switch (impact) {
      case ReasonImpact.positive:
        return Colors.green;
      case ReasonImpact.negative:
        return Colors.red;
      case ReasonImpact.neutral:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month}/${date.day}';
  }
}
