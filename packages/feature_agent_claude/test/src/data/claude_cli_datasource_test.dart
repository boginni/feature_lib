import 'package:test/test.dart';
import 'package:feature_agent/feature_agent.dart';
import 'package:feature_agent_claude/src/data/claude_cli_datasource.dart';
import 'package:feature_agent_claude/src/domain/claude_agent_settings_entity.dart';

void main() {
  const settings = ClaudeAgentSettingsEntity(
    promptVariable: 'PROJECT_TRACKER_AGENT_PROMPT',
  );
  const datasource = ClaudeCliDatasource(settings);

  test(
    'given no prompt and no session when building the command then claude opens its session picker on opus 5.5',
    () {
      expect(
        datasource.terminalCommand(
          const StartAgentTerminalParamsEntity(name: 'music_lib · Claude'),
        ),
        "claude --model claude-opus-5-5 -r --name 'music_lib · Claude'",
      );
    },
  );

  test(
    'given auto mode saved when opening Claude without a prompt then it starts in auto mode',
    () {
      expect(
        datasource.terminalCommand(
          const StartAgentTerminalParamsEntity(
            name: 'app',
            permissionMode: ChatPermissionModeEnum.auto,
          ),
        ),
        "claude --model claude-opus-5-5 -r --name 'app' --permission-mode auto",
      );
    },
  );

  test(
    'given a session to resume when building the command then it resumes that session',
    () {
      expect(
        datasource.terminalCommand(
          const StartAgentTerminalParamsEntity(
            name: 'app',
            resumeSessionId: 's1',
          ),
        ),
        "claude --model claude-opus-5-5 -r 's1' --name 'app'",
      );
    },
  );

  test(
    'given a prompt, extra folders and a session id when building the command then each is passed and quoted, the prompt is read from the environment after the folder list, and the agent runs in auto mode',
    () {
      expect(
        datasource.terminalCommand(
          const StartAgentTerminalParamsEntity(
            name: "Bob's task",
            addDirectories: ['/p/a'],
            sessionId: 'id-1',
            prompt: 'fix\n  the   tests',
          ),
        ),
        'CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1 '
        r"claude --model claude-opus-5-5 --name '[agent] Bob'\''s task' "
        '--permission-mode auto '
        "--session-id 'id-1' --add-dir '/p/a' "
        r'-- "$PROJECT_TRACKER_AGENT_PROMPT"',
      );
    },
  );

  test(
    'given a prompt longer than the terminal line buffer when building the command then the prompt goes in the environment, whole, and the typed command stays short',
    () {
      final prompt = 'check principle\n${'x' * 20000}\n';
      final params = StartAgentTerminalParamsEntity(name: 'a', prompt: prompt);

      expect(datasource.terminalCommand(params).length, lessThan(200));
      expect(datasource.terminalEnvironment(params), {
        settings.promptVariable: prompt.trim(),
      });
    },
  );

  test(
    'given no prompt when building the environment then it is empty',
    () {
      expect(
        datasource.terminalEnvironment(
          const StartAgentTerminalParamsEntity(name: 'a'),
        ),
        isEmpty,
      );
    },
  );

  test(
    'given a session to restore with new instructions when building the command then it resumes it without a new session id',
    () {
      final command = datasource.terminalCommand(
        const StartAgentTerminalParamsEntity(
          name: 'lab · PO',
          prompt: 'Go on',
          sessionId: 'new',
          resumeSessionId: 'old',
        ),
      );

      expect(command, contains("-r 'old'"));
      expect(command, isNot(contains('--session-id')));
    },
  );
}
