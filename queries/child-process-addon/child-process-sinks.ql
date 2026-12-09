/**
 * @name Node.js child process command sinks
 * @description Lists modeled child process command arguments.
 * @kind problem
 * @problem.severity recommendation
 * @id js/untrustide/child-process-sinks
 */

import javascript
import childProcess

from ChildProcess::ChildProcessSink sink, string api

where api = ChildProcess::sinkType(sink)

select sink, "Command execution through " + api + "."