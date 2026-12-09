import javascript

// commands sent to a VS code executeCommand
// vscode.commands.executeCommand(x) runs x as command

module ExecuteCommand {
  class CommandSink extends DataFlow::Node {
    CommandSink() {
      this = API::moduleImport("vscode")
          .getMember("commands")
          .getMember("executeCommand")
          .getParameter(0)
          .asSink()
    }
  }

  class CommandArgSink extends DataFlow::Node {
    CommandArgSink() {
      exists(int i | i >= 1 |
          this = API::moduleImport("vscode")
          .getMember("commands")
          .getMember("executeCommand")
          .getParameter(i)
          .asSink()
      )
    }
  }

  class ExecuteCommandSink extends DataFlow::Node{
    ExecuteCommandSink() {
      this instanceof CommandSink or this instanceof CommandArgSink
    }
  }

  // returns the type of the sink, either "ID" or "argument"
  string sinkType(DataFlow::Node sink) {
    sink instanceof CommandSink and result = "ID"
    or
    sink instanceof CommandArgSink and result = "argument"
  }
}