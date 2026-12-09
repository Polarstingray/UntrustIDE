/**
 * @name untrusted data to VS Code commands executeCommand
 * @description data form workspace file, network res, 
 *              web request, or workspace settings reaching the vscode.commands.executeCommand() 
 *              and running as command
 * @kind path-problem
 * @problem.severity error
 * @id js/untrustide/untrusted-to-execute-command
 */

import javascript
import DataFlow::PathGraph
import commandsExecuteCommand

// source is untrusted input, and kind is where its from
predicate untrustedSource(DataFlow::Node source, string kind) {
  // untrusted sources
  (
    exists(FileSystemReadAccess r | source = r.getADataNode())
    or
    // The bundled filesystem model identifies readFile calls but does not expose their resolved promise values.
    exists(API::Node fsPromises |
      (
        fsPromises = API::moduleImport(["fs", "node:fs"]).getMember("promises")
        or
        fsPromises = API::moduleImport(["fs/promises", "node:fs/promises"])
      ) and
      source = fsPromises.getMember("readFile").getReturn().getPromised().asSource()
    )
  ) and kind = "file read" or
  exists(ClientRequest r | source = r.getAResponseDataNode()) and kind = "network response" or
  exists(Http::RouteHandler rh | source = rh.getARequestNode()) and kind = "web server request" or
  // workspace file .vscode/settings.json is controlled by the extension
  source =
    API::moduleImport("vscode")
        .getMember("workspace")
        .getMember("getConfiguration")
        .getReturn()
        .getMember("get")
        .getReturn()
        .asSource() and
  kind = "workspace setting"
  or 
  // workspace file read
  source = 
    API::moduleImport("vscode")
        .getMember("workspace")
        .getMember("fs")
        .getMember("readFile")
        .getReturn()
        .getPromised()
        .asSource() and
  kind = "workspace file read (vscode.workspace.fs)"
  or 
  // text of a document opened from the workspace
  (
    source =
      API::moduleImport("vscode")
          .getMember("workspace")
          .getMember("openTextDocument")
          .getReturn()
          .getPromised()
          .getMember("getText")
          .getReturn()
          .asSource() and
    kind = "opened document text"
  )
  or
  // text of whatever is open in the active editor
  (
    source =
      API::moduleImport("vscode")
          .getMember("window")
          .getMember("activeTextEditor")
          .getMember("document")
          .getMember("getText")
          .getReturn()
          .asSource() and
    kind = "active editor text"
  )
  or
  //document event listeners (onDidSaveTextDocument or onDidChangeTextDocument or onDidOpenTextDocument)
  (
    exists(string ev |
      ev in ["onDidOpenTextDocument", "onDidSaveTextDocument", "onDidCloseTextDocument"] and
      source =
        API::moduleImport("vscode")
            .getMember("workspace")
            .getMember(ev)
            .getParameter(0)
            .getParameter(0)
            .getMember("getText")
            .getReturn()
            .asSource()
    ) and
    kind = "text document listener (open, save or close)"
  )
  or
  //document state change (onDicChangeTe)
  (
    source =
      API::moduleImport("vscode")
          .getMember("workspace")
          .getMember("onDidChangeTextDocument")
          .getParameter(0)
          .getParameter(0)
          .getMember("document")
          .getMember("getText")
          .getReturn()
          .asSource() and
    kind = "text document change event"
  )
  or
  // Query component of a URI delivered to a registered handler.
  (
    source =
      API::moduleImport("vscode")
          .getMember("window")
          .getMember("registerUriHandler")
          .getParameter(0)
          .getMember("handleUri")
          .getParameter(0)
          .getMember("query")
          .asSource() and
    kind = "URI handler query"
  )
  or
  // clipboard contents
  (
    source =
      API::moduleImport("vscode")
          .getMember("env")
          .getMember("clipboard")
          .getMember("readText")
          .getReturn()
          .getPromised()
          .asSource() and
    kind = "clipboard"
  )
}

// configuration
class UntrustedToExecuteCommand extends TaintTracking::Configuration {
  UntrustedToExecuteCommand() {
    this = "UntrustedToExecuteCommand"
  }

  override predicate isSource(DataFlow::Node source) { 
    untrustedSource(source, _) 
  }
  
  override predicate isSink(DataFlow::Node sink) { 
    sink instanceof ExecuteCommand::ExecuteCommandSink 
  }
}

// query
from UntrustedToExecuteCommand cfg, DataFlow::PathNode source, DataFlow::PathNode sink, string kind, string type
where
  cfg.hasFlowPath(source, sink) and
  untrustedSource(source.getNode(), kind) and
  type = ExecuteCommand::sinkType(sink.getNode())
select sink.getNode(), source, sink, "Command " + type + " depends on a $@.", source.getNode(), kind
