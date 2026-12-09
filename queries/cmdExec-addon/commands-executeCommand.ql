/**
 * @name vs code commands executeCommand
 * @description lists all commands executed by vscode.commands.executeCommand in a vs Code extension
 * @kind problem
 * @problem.severity recommendation
 * @id js/untrustide/commands-executecommand
 */

import javascript
import commandsExecuteCommand

from ExecuteCommand::ExecuteCommandSink sink, string kind
where kind = ExecuteCommand::sinkType(sink)
select sink, "Command type: " + kind + " executed by vscode.commands.executeCommand"



