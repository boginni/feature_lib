import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../domain/contracts/mcp_connection_repository.dart';
import '../domain/entities/mcp_agent_texts_entity.dart';
import '../domain/entities/mcp_command_enum.dart';
import '../domain/entities/mcp_connection_entity.dart';
import '../domain/entities/mcp_description_entity.dart';
import '../domain/entities/mcp_server_settings_entity.dart';
import '../domain/entities/mcp_session_entity.dart';
import '../domain/failures/mcp_command_failed_failure.dart';
import 'mcp_activity_datasource.dart';
import 'mcp_agent_texts_datasource.dart';
import 'mcp_program_datasource.dart';
import 'models/mcp_activity_model.dart';
import 'models/mcp_description_model.dart';

class McpConnectionRepositoryImpl implements McpConnectionRepository {
  const McpConnectionRepositoryImpl(
    this.program,
    this.texts,
    this.activity, {
    required this.settings,
    this.previewClientName = 'mcp-settings-page',
  });

  final McpProgramDatasource program;

  final McpAgentTextsDatasource texts;

  final McpActivityDatasource activity;

  final McpServerSettingsEntity settings;

  /// How the app names itself when it asks the program.
  final String previewClientName;

  @override
  Future<Result<McpConnectionEntity>> loadConnection() async {
    try {
      final registeredCommand = await program.registeredCommandOf(
        settings.serverName,
      );
      final programPath = registeredCommand.isNotEmpty
          ? registeredCommand.split(' ').first
          : settings.programPath;

      return Result.success(
        McpConnectionEntity(
          serverName: settings.serverName,
          programPath: programPath,
          isProgramBuilt: program.exists(programPath),
          registeredCommand: registeredCommand,
          registerCommand: settings.registerCommand,
          unregisterCommand: settings.unregisterCommand,
          buildCommand: settings.buildCommand,
          activityFilePath: settings.activityFilePath,
          dataFolder: settings.dataFolder,
        ),
      );
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<McpDescriptionEntity>> loadDescription(
    McpConnectionEntity connection,
  ) async {
    try {
      final answers = await program.ask(
        connection.programPath,
        settings.programArguments,
        McpDescriptionModel.requests(
          clientName: previewClientName,
          protocolVersion: settings.protocolVersion,
        ),
        environment: {settings.previewVariableName: '1'},
      );

      return Result.success(McpDescriptionModel.fromAnswers(answers).entity);
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<List<McpSessionEntity>>> loadSessions() async {
    try {
      final activityModel = McpActivityModel(await activity.readEvents());
      final runningPids = <int>{
        for (final pid in activityModel.pids)
          if (await program.isServerRunning(pid, settings.programName)) pid,
      };

      return Result.success(activityModel.sessions(runningPids: runningPids));
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<McpAgentTextsEntity>> loadAgentTexts() async {
    try {
      final instructions = await texts.readInstructions();
      final guide = await texts.readGuide();

      return Result.success(
        McpAgentTextsEntity(
          instructions: instructions ?? settings.defaultInstructions,
          guide: guide ?? settings.defaultGuide,
          isInstructionsEdited: instructions != null,
          isGuideEdited: guide != null,
          hiddenToolNames: await texts.readHiddenToolNames(),
        ),
      );
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> saveInstructions(String text) async {
    try {
      final isDefault =
          text.trim().isEmpty || text == settings.defaultInstructions;

      return Result.success(
        await texts.writeInstructions(isDefault ? null : text),
      );
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> saveGuide(String text) async {
    try {
      final isDefault = text.trim().isEmpty || text == settings.defaultGuide;

      return Result.success(await texts.writeGuide(isDefault ? null : text));
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> saveHiddenToolNames(Set<String> toolNames) async {
    try {
      return Result.success(await texts.writeHiddenToolNames(toolNames));
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }

  @override
  Future<Result<String>> runCommand(McpCommandEnum command) async {
    try {
      final commandText = switch (command) {
        McpCommandEnum.build => settings.buildCommand,
        McpCommandEnum.register => settings.registerCommand,
        McpCommandEnum.unregister => settings.unregisterCommand,
      };
      final processResult = await program.runShellCommand(commandText);
      final output = [
        processResult.stdout,
        processResult.stderr,
      ].where((text) => text.trim().isNotEmpty).join('\n').trim();

      if (processResult.exitCode != 0) {
        return Result.failure(McpCommandFailedFailure(output));
      }

      return Result.success(output);
    } catch (error, stackTrace) {
      return Result.failureFromCatch(error, stackTrace);
    }
  }
}
