import 'dart:convert';
import 'dart:io';

/// This program's standard input and output, one message per line: how an MCP client talks to it.
class StdioDatasource {
  const StdioDatasource();

  Stream<String> get inputLines {
    return stdin.transform(utf8.decoder).transform(const LineSplitter());
  }

  void writeLine(String line) {
    stdout.writeln(line);
  }

  /// For what is not a message: standard output carries only messages.
  void writeLog(String line) {
    stderr.writeln(line);
  }
}
