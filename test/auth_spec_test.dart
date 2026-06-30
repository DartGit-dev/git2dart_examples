import 'package:flutter_test/flutter_test.dart';
import 'package:git2dart/git2dart.dart';
import 'package:git2dart_example/src/demo_models.dart';

void main() {
  test('maps HTTPS credentials and redacts secrets', () {
    const spec = AuthSpec(
      mode: AuthMode.httpsUserPass,
      username: 'octocat',
      password: 'ghp_secret_token',
    );

    final callbacks = spec.toCallbacks();

    expect(spec.isReady, true);
    expect(callbacks.credentials, isA<UserPass>());
    expect(spec.toDisplayString(), contains('octocat'));
    expect(spec.toDisplayString(), isNot(contains('ghp_secret_token')));
    expect(spec.toDisplayString(), contains('<set>'));
  });

  test('maps SSH memory credentials and redacts key material', () {
    const spec = AuthSpec(
      mode: AuthMode.sshKeyMemory,
      username: 'git',
      publicKey: 'ssh-rsa public',
      privateKey: '-----BEGIN PRIVATE KEY-----',
      passphrase: 'secret',
    );

    final callbacks = spec.toCallbacks();

    expect(spec.isReady, true);
    expect(callbacks.credentials, isA<KeypairFromMemory>());
    expect(spec.toDisplayString(), isNot(contains('PRIVATE KEY')));
    expect(spec.toDisplayString(), isNot(contains('secret')));
  });

  test('reports missing required auth fields', () {
    const spec = AuthSpec(mode: AuthMode.sshAgent);

    expect(spec.isReady, false);
    expect(spec.toCallbacks().credentials, isA<KeypairFromAgent>());
  });
}
