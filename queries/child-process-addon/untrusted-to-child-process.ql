/**
 * @name Untrusted data to Node.js child processes
 * @description Tracks untrusted input to child process command sinks.
 * @kind path-problem
 * @problem.severity error
 * @id js/untrustide/untrusted-to-child-process
 */

import javascript
import DataFlow::PathGraph
import childProcess

predicate untrustedSource(DataFlow::Node source, string kind) {

  // File system reads
  (
    exists(FileSystemReadAccess r |
      source = r.getADataNode()
    )

    or

    exists(API::Node fsPromises |
      (
        fsPromises =
          API::moduleImport(["fs", "node:fs"])
            .getMember("promises")

        or

        fsPromises =
          API::moduleImport(["fs/promises", "node:fs/promises"])
      ) and

      source = fsPromises
        .getMember("readFile")
        .getReturn()
        .getPromised()
        .asSource()
    )
  ) and kind = "file read"

  or

  // Network responses
  exists(ClientRequest r |
    source = r.getAResponseDataNode()
  ) and kind = "network response"

  or

  // Web server requests
  exists(Http::RouteHandler rh |
    source = rh.getARequestNode()
  ) and kind = "web server request"

  or

  // VS Code workspace configuration
  source =
    API::moduleImport("vscode")
      .getMember("workspace")
      .getMember("getConfiguration")
      .getReturn()
      .getMember("get")
      .getReturn()
      .asSource()
  and kind = "workspace setting"

  or

  // VS Code workspace file reads
  source =
    API::moduleImport("vscode")
      .getMember("workspace")
      .getMember("fs")
      .getMember("readFile")
      .getReturn()
      .getPromised()
      .asSource()
  and kind = "workspace file read"

  or

  // Opened document contents
  source =
    API::moduleImport("vscode")
      .getMember("workspace")
      .getMember("openTextDocument")
      .getReturn()
      .getPromised()
      .getMember("getText")
      .getReturn()
      .asSource()
  and kind = "opened document text"

  or

  // Active editor contents
  source =
    API::moduleImport("vscode")
      .getMember("window")
      .getMember("activeTextEditor")
      .getMember("document")
      .getMember("getText")
      .getReturn()
      .asSource()
  and kind = "active editor text"

  or

  // Document event listeners
  exists(string ev |
    ev in [
      "onDidOpenTextDocument",
      "onDidSaveTextDocument",
      "onDidCloseTextDocument"
    ] and

    source =
      API::moduleImport("vscode")
        .getMember("workspace")
        .getMember(ev)
        .getParameter(0)
        .getParameter(0)
        .getMember("getText")
        .getReturn()
        .asSource()
  ) and kind = "document event listener"

  or

  // Document change events
  source =
    API::moduleImport("vscode")
      .getMember("workspace")
      .getMember("onDidChangeTextDocument")
      .getParameter(0)
      .getParameter(0)
      .getMember("document")
      .getMember("getText")
      .getReturn()
      .asSource()
  and kind = "document change event"

  or

  // URI handler input
  source =
    API::moduleImport("vscode")
      .getMember("window")
      .getMember("registerUriHandler")
      .getParameter(0)
      .getMember("handleUri")
      .getParameter(0)
      .getMember("query")
      .asSource()
  and kind = "URI handler query"

  or

  // Clipboard contents
  source =
    API::moduleImport("vscode")
      .getMember("env")
      .getMember("clipboard")
      .getMember("readText")
      .getReturn()
      .getPromised()
      .asSource()
  and kind = "clipboard"
}


// Taint tracking configuration

class UntrustedToChildProcess
  extends TaintTracking::Configuration {

  UntrustedToChildProcess() {
    this = "UntrustedToChildProcess"
  }

  override predicate isSource(DataFlow::Node source) {
    untrustedSource(source, _)
  }

  override predicate isSink(DataFlow::Node sink) {
    sink instanceof ChildProcess::ChildProcessSink
  }
}


// Find paths from untrusted sources to child process sinks

from
  UntrustedToChildProcess cfg,
  DataFlow::PathNode source,
  DataFlow::PathNode sink,
  string kind,
  string api

where
  cfg.hasFlowPath(source, sink) and
  untrustedSource(source.getNode(), kind) and
  api = ChildProcess::sinkType(sink.getNode())

select
  sink.getNode(),
  source,
  sink,
  "Command passed to " + api + " depends on $@.",
  source.getNode(),
  kind