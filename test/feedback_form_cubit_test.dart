import 'package:flutter_test/flutter_test.dart';
import 'package:hold_short/features/settings/logic/feedback_form_cubit.dart';
import 'package:hold_short/l10n/app_strings.dart';

void main() {
  late FeedbackFormCubit cubit;

  setUp(() => cubit = FeedbackFormCubit(latency: Duration.zero));
  tearDown(() => cubit.close());

  test('a short message is rejected', () async {
    cubit.messageChanged('too short');
    await cubit.submit();

    expect(cubit.state.messageError, AppStrings.messageTooShort);
    expect(cubit.state.status, FeedbackStatus.editing);
  });

  test('an invalid email is rejected but an empty one is allowed', () async {
    cubit.emailChanged('not-an-email');
    cubit.messageChanged('This message is long enough.');
    await cubit.submit();
    expect(cubit.state.emailError, AppStrings.emailInvalid);

    cubit.emailChanged('');
    await cubit.submit();
    expect(cubit.state.status, FeedbackStatus.success);
  });

  test('typing clears the matching error', () async {
    await cubit.submit();
    expect(cubit.state.messageError, isNotNull);

    cubit.messageChanged('Now I am typing a proper message');
    expect(cubit.state.messageError, isNull);
  });
}
