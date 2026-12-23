/// Every text the MCP page shows, filled by the app from its own strings.
class McpConnectionTextsEntity {
  const McpConnectionTextsEntity({
    required this.title,
    required this.refresh,
    required this.tryAgain,
    required this.couldNotLoadTheAgentConnection,
    required this.status,
    required this.whatAgentsRead,
    required this.tools,
    required this.activity,
    required this.program,
    required this.built,
    required this.notBuilt,
    required this.path,
    required this.buildItWith,
    required this.buildItAgainAfterChangesWith,
    required this.build,
    required this.claudeCode,
    required this.registeredForEveryProject,
    required this.notRegistered,
    required this.xStarts,
    required this.registerItWith,
    required this.register,
    required this.unregister,
    required this.connection,
    required this.sessionsRunningNowX,
    required this.standardInputAndOutputNoPort,
    required this.eachAgentSessionStartsItsOwnCopyMessage,
    required this.files,
    required this.activityLog,
    required this.editedTextsFolder,
    required this.copy,
    required this.commandOutput,
    required this.theCommandFailed,
    required this.programNotBuiltSoCannotAskItMessage,
    required this.theProgramDidNotAnswerX,
    required this.xVersionYProtocolZ,
    required this.shownWhenAnAgentConnects,
    required this.whatGetGuideAnswers,
    required this.save,
    required this.resetToDefault,
    required this.edited,
    required this.agentsReadTheNewTextWhenTheyNextConnect,
    required this.offeredToAgents,
    required this.hiddenFromAgents,
    required this.description,
    required this.arguments,
    required this.answer,
    required this.refused,
    required this.noAgentHasConnectedYet,
    required this.chooseAToolCallMessage,
    required this.unknownClient,
    required this.runningNow,
    required this.ended,
    required this.xToolCalls,
  });

  final String title;
  final String refresh;
  final String tryAgain;
  final String couldNotLoadTheAgentConnection;
  final String status;
  final String whatAgentsRead;
  final String tools;
  final String activity;
  final String program;
  final String built;
  final String notBuilt;
  final String path;
  final String buildItWith;
  final String buildItAgainAfterChangesWith;
  final String build;
  final String claudeCode;
  final String registeredForEveryProject;
  final String notRegistered;
  final String Function(String serverName) xStarts;
  final String registerItWith;
  final String register;
  final String unregister;
  final String connection;
  final String Function(int count) sessionsRunningNowX;
  final String standardInputAndOutputNoPort;
  final String eachAgentSessionStartsItsOwnCopyMessage;
  final String files;
  final String activityLog;
  final String editedTextsFolder;
  final String copy;
  final String commandOutput;
  final String theCommandFailed;
  final String programNotBuiltSoCannotAskItMessage;
  final String Function(String reason) theProgramDidNotAnswerX;
  final String Function(String name, String version, String protocol)
  xVersionYProtocolZ;
  final String shownWhenAnAgentConnects;
  final String whatGetGuideAnswers;
  final String save;
  final String resetToDefault;
  final String edited;
  final String agentsReadTheNewTextWhenTheyNextConnect;
  final String offeredToAgents;
  final String hiddenFromAgents;
  final String description;
  final String arguments;
  final String answer;
  final String refused;
  final String noAgentHasConnectedYet;
  final String chooseAToolCallMessage;
  final String unknownClient;
  final String runningNow;
  final String ended;
  final String Function(int count) xToolCalls;
}
