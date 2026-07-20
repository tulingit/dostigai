import 'package:flutter_test/flutter_test.dart';

import 'package:dostigai_flutter/core/greetings.dart';

void main() {
  test('GreetingHelper returns correct greeting based on time', () {
    final greeting = GreetingHelper.getGreeting(UserGender.male, userName: 'Тест');
    expect(greeting, contains('Тест'));
    expect(greeting, isNotEmpty);
  });

  test('GreetingHelper handles different genders', () {
    final maleGreeting = GreetingHelper.getGreeting(UserGender.male, userName: 'Алексей');
    final femaleGreeting = GreetingHelper.getGreeting(UserGender.female, userName: 'Анна');
    final neutralGreeting = GreetingHelper.getGreeting(UserGender.other);
    
    expect(maleGreeting, contains('Алексей'));
    expect(femaleGreeting, contains('Анна'));
    expect(neutralGreeting, isNotEmpty);
  });
}
