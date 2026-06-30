import 'package:git2dart/git2dart.dart';

enum AuthMode { none, httpsUserPass, sshKeyFiles, sshKeyMemory, sshAgent }

class AuthSpec {
  const AuthSpec({
    required this.mode,
    this.username = '',
    this.password = '',
    this.publicKeyPath = '',
    this.privateKeyPath = '',
    this.publicKey = '',
    this.privateKey = '',
    this.passphrase = '',
  });

  const AuthSpec.none() : this(mode: AuthMode.none);

  final AuthMode mode;
  final String username;
  final String password;
  final String publicKeyPath;
  final String privateKeyPath;
  final String publicKey;
  final String privateKey;
  final String passphrase;

  bool get isReady {
    return switch (mode) {
      AuthMode.none => true,
      AuthMode.httpsUserPass => username.isNotEmpty && password.isNotEmpty,
      AuthMode.sshKeyFiles =>
        username.isNotEmpty &&
            publicKeyPath.isNotEmpty &&
            privateKeyPath.isNotEmpty,
      AuthMode.sshKeyMemory =>
        username.isNotEmpty && publicKey.isNotEmpty && privateKey.isNotEmpty,
      AuthMode.sshAgent => username.isNotEmpty,
    };
  }

  Callbacks toCallbacks({
    void Function(TransferProgress progress)? transferProgress,
    void Function(String message, int length, void payload)? sidebandProgress,
    void Function(String refname, Oid oldOid, Oid newOid)? updateTips,
    void Function(String refname, String message)? pushUpdateReference,
  }) {
    return Callbacks(
      credentials: _credentials(),
      transferProgress: transferProgress,
      sidebandProgress: sidebandProgress,
      updateTips: updateTips,
      pushUpdateReference: pushUpdateReference,
    );
  }

  Credentials? _credentials() {
    return switch (mode) {
      AuthMode.none => null,
      AuthMode.httpsUserPass => UserPass(
        username: username,
        password: password,
      ),
      AuthMode.sshKeyFiles => Keypair(
        username: username,
        pubKey: publicKeyPath,
        privateKey: privateKeyPath,
        passPhrase: passphrase,
      ),
      AuthMode.sshKeyMemory => KeypairFromMemory(
        username: username,
        pubKey: publicKey,
        privateKey: privateKey,
        passPhrase: passphrase,
      ),
      AuthMode.sshAgent => KeypairFromAgent(username),
    };
  }

  String toDisplayString() {
    return switch (mode) {
      AuthMode.none => 'No credentials',
      AuthMode.httpsUserPass =>
        'HTTPS user/password: user=$username, password=${_redacted(password)}',
      AuthMode.sshKeyFiles =>
        'SSH key files: user=$username, public=$publicKeyPath, private=${_basename(privateKeyPath)}, passphrase=${_redacted(passphrase)}',
      AuthMode.sshKeyMemory =>
        'SSH key memory: user=$username, public=${_redacted(publicKey)}, private=${_redacted(privateKey)}, passphrase=${_redacted(passphrase)}',
      AuthMode.sshAgent => 'SSH agent: user=$username',
    };
  }

  static String _redacted(String value) => value.isEmpty ? '<empty>' : '<set>';

  static String _basename(String path) {
    final normalized = path.replaceAll(r'\', '/');
    final index = normalized.lastIndexOf('/');
    return index == -1 ? normalized : normalized.substring(index + 1);
  }
}

class GitOperationEvent {
  const GitOperationEvent({
    required this.kind,
    required this.message,
    required this.timestamp,
    this.details = '',
  });

  factory GitOperationEvent.info(String message, [String details = '']) {
    return GitOperationEvent(
      kind: GitOperationEventKind.info,
      message: message,
      timestamp: DateTime.now(),
      details: details,
    );
  }

  factory GitOperationEvent.progress(String message, [String details = '']) {
    return GitOperationEvent(
      kind: GitOperationEventKind.progress,
      message: message,
      timestamp: DateTime.now(),
      details: details,
    );
  }

  factory GitOperationEvent.error(String message, [String details = '']) {
    return GitOperationEvent(
      kind: GitOperationEventKind.error,
      message: message,
      timestamp: DateTime.now(),
      details: details,
    );
  }

  final GitOperationEventKind kind;
  final String message;
  final String details;
  final DateTime timestamp;
}

enum GitOperationEventKind { info, progress, error }

class GitScenarioResult<T> {
  const GitScenarioResult({required this.value, required this.events});

  final T value;
  final List<GitOperationEvent> events;
}

class GitWorkspaceSnapshot {
  const GitWorkspaceSnapshot({
    required this.workspacePath,
    required this.repoPath,
    required this.bareRemotePath,
    required this.headName,
    required this.headSha,
    required this.isClean,
    required this.branches,
    required this.remotes,
    required this.statusEntries,
    required this.commits,
    required this.files,
  });

  final String workspacePath;
  final String repoPath;
  final String bareRemotePath;
  final String headName;
  final String headSha;
  final bool isClean;
  final List<String> branches;
  final List<String> remotes;
  final List<StatusEntry> statusEntries;
  final List<CommitSummary> commits;
  final List<String> files;

  static const empty = GitWorkspaceSnapshot(
    workspacePath: '',
    repoPath: '',
    bareRemotePath: '',
    headName: '',
    headSha: '',
    isClean: true,
    branches: [],
    remotes: [],
    statusEntries: [],
    commits: [],
    files: [],
  );
}

class StatusEntry {
  const StatusEntry({required this.path, required this.statuses});

  final String path;
  final List<String> statuses;
}

class CommitSummary {
  const CommitSummary({
    required this.sha,
    required this.summary,
    required this.author,
    required this.email,
    required this.time,
    required this.parentCount,
  });

  final String sha;
  final String summary;
  final String author;
  final String email;
  final DateTime time;
  final int parentCount;
}

class ObjectInspection {
  const ObjectInspection({
    required this.fileHash,
    required this.blobSha,
    required this.blobContent,
    required this.headTreeSha,
    required this.diffPatch,
  });

  final String fileHash;
  final String blobSha;
  final String blobContent;
  final String headTreeSha;
  final String diffPatch;
}

class RemoteRefsResult {
  const RemoteRefsResult({required this.refs});

  final List<RemoteRefSummary> refs;
}

class RemoteRefSummary {
  const RemoteRefSummary({
    required this.name,
    required this.oid,
    required this.symRef,
  });

  final String name;
  final String oid;
  final String symRef;
}

class PlatformDiagnostics {
  const PlatformDiagnostics({
    required this.platformLabel,
    required this.libgit2Version,
    required this.storagePath,
    required this.platformReady,
    required this.notes,
  });

  final String platformLabel;
  final String libgit2Version;
  final String storagePath;
  final bool platformReady;
  final List<String> notes;
}
