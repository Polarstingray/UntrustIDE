import javascript

module ChildProcess {

  predicate childCall(DataFlow::CallNode call, string api) {
    api in [
      "exec",
      "execSync",
      "spawn",
      "spawnSync",
      "execFile",
      "execFileSync"
    ]
    and
    call = API::moduleImport([
      "child_process",
      "node:child_process"
    ]).getMember(api).getACall()
  }

  class ChildProcessSink extends DataFlow::Node {
    ChildProcessSink() {

      // Direct command or executable argument
      exists(DataFlow::CallNode call, string api |
        childCall(call, api) and
        this = call.getArgument(0)
      )

      or

      // Commands passed through bash -c or sh -c
      exists(DataFlow::CallNode call, string api, ArrayExpr args |
        childCall(call, api) and

        api in [
          "spawn",
          "spawnSync",
          "execFile",
          "execFileSync"
        ] and

        call.getArgument(0).getStringValue() in [
          "bash",
          "sh",
          "/bin/bash",
          "/bin/sh"
        ] and

        args = call.getArgument(1).asExpr() and

        args.getElement(0).(StringLiteral).getValue() = "-c" and

        this.asExpr() = args.getElement(1)
      )
    }
  }

  string sinkType(DataFlow::Node sink) {
    exists(DataFlow::CallNode call, string api |
      childCall(call, api) and
      (
        sink = call.getArgument(0)
        or
        exists(ArrayExpr args |
          args = call.getArgument(1).asExpr() and
          sink.asExpr() = args.getElement(1)
        )
      ) and
      sink instanceof ChildProcessSink and
      result = api
    )
  }
}