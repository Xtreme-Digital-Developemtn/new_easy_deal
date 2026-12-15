import 'package:easy_localization/easy_localization.dart';

import '../../../../../main_imports.dart';
import '../../view_model/request_details_cubit.dart';

/// تقييم الوسيط بعد "تم التعامل" (rating.component في الويب): أربع بنود من
/// 1 لـ 5 نجوم، والإرسال متاح بس لما كلهم يتقيموا. التقييم اللي بيتبعت هو
/// المتوسط (RequestDetailsCubit.averageRating).
class RateBrokerDialog extends StatefulWidget {
  const RateBrokerDialog({super.key, required this.brokerId});

  final int brokerId;

  static Future<void> show(BuildContext context, {required int brokerId}) {
    final cubit = context.read<RequestDetailsCubit>();
    return showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: RateBrokerDialog(brokerId: brokerId),
      ),
    );
  }

  @override
  State<RateBrokerDialog> createState() => _RateBrokerDialogState();
}

class _RateBrokerDialogState extends State<RateBrokerDialog> {
  static const _categories = [
    LangKeys.ratingResponseSpeed,
    LangKeys.ratingCommunicationStyle,
    LangKeys.ratingRequestUnderstanding,
    LangKeys.ratingProjectExecution,
  ];

  final List<int> _ratings = List.filled(_categories.length, 0);
  bool _sending = false;

  bool get _valid => _ratings.every((r) => r > 0);

  Future<void> _submit() async {
    setState(() => _sending = true);
    await context.read<RequestDetailsCubit>().rateBroker(
      brokerId: widget.brokerId,
      ratings: _ratings,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(LangKeys.rateBrokerTitle.tr()),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < _categories.length; i++) ...[
            Text(
              _categories[i].tr(),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Row(
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      star <= _ratings[i] ? Icons.star : Icons.star_border,
                      color: const Color(0xffF6C000),
                    ),
                    onPressed: _sending
                        ? null
                        : () => setState(() => _ratings[i] = star),
                  ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: Text(LangKeys.cancel.tr()),
        ),
        ElevatedButton(
          onPressed: _valid && !_sending ? _submit : null,
          child: _sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(LangKeys.submitRating.tr()),
        ),
      ],
    );
  }
}
