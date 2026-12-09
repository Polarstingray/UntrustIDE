const vscode = require("vscode");
const fs = require("fs");
const path = require("path");
const { commands } = require("vscode");

// Each function has one case. In executeCommand.expected, "alert" means the
// path query should report a result inside that function, and "none" means
// the path query should report no result.

function testRead() {
  return fs.readFileSync(
    path.join(vscode.workspace.workspaceFolders[0].uri.fsPath, "cmd.txt"),
    "utf8",
  );
}

// Testing id vs argument sources. Sink should differentiate in report
function tp_id() {
  vscode.commands.executeCommand(testRead());
} // EXPECT: alert (ID)
function tp_arg() {
  vscode.commands.executeCommand("workbench.action.files.save", testRead());
} // EXPECT: alert (argument)
function tp_second_arg() {
  vscode.commands.executeCommand("x.y", "a", testRead());
} // EXPECT: alert (argument)

//  unknown sources 
async function tp_async_fs() {
  const c = await fs.promises.readFile("x", "utf8");
  vscode.commands.executeCommand(c);
} // EXPECT: alert

function tp_config() {
  const c = vscode.workspace.getConfiguration("ext").get("cmd");
  vscode.commands.executeCommand(c);
} // EXPECT: alert

async function tp_workspace_fs() {
  const b = await vscode.workspace.fs.readFile(vscode.Uri.file("x"));
  vscode.commands.executeCommand(b.toString());
} // EXPECT: alert
async function tp_open_doc() {
  const d = await vscode.workspace.openTextDocument("x");
  vscode.commands.executeCommand(d.getText());
} // EXPECT: alert
function tp_active_editor() {
  vscode.commands.executeCommand(
    vscode.window.activeTextEditor.document.getText(),
  );
} // EXPECT: alert
function tp_open_event() {
  vscode.workspace.onDidOpenTextDocument((doc) =>
    vscode.commands.executeCommand(doc.getText()),
  );
} // EXPECT: alert
function tp_change_event() {
  vscode.workspace.onDidChangeTextDocument((e) =>
    vscode.commands.executeCommand(e.document.getText()),
  );
} // EXPECT: alert
function tp_save_event() {
  vscode.workspace.onDidSaveTextDocument((doc) =>
    vscode.commands.executeCommand(doc.getText()),
  );
} // EXPECT: alert
function tp_close_event() {
  vscode.workspace.onDidCloseTextDocument((doc) =>
    vscode.commands.executeCommand(doc.getText()),
  );
} // EXPECT: alert
function tp_uri_handler() {
  vscode.window.registerUriHandler({
    handleUri(uri) {
      vscode.commands.executeCommand(uri.query);
    },
  });
} // EXPECT: alert
async function tp_clipboard() {
  const t = await vscode.env.clipboard.readText();
  vscode.commands.executeCommand(t);
} // EXPECT: alert

//  should NOT alert. Hardcoded known commands, literal strings, or anything that isnt 
//  vscode.commands.exucuteCommand shouldnt flag

function tn_literal() {
  vscode.commands.executeCommand("workbench.action.files.save");
} // EXPECT: none

function tn_literal_args() {
  vscode.commands.executeCommand("vscode.open", "file:///x");
} // EXPECT: none

function tn_other_object() {
  const o = { commands: { executeCommand(x) {} } };
  o.commands.executeCommand(testRead());
} // EXPECT: none

function tn_unused() {
  const c = testRead();
  const f = vscode.commands.executeCommand;
} // EXPECT: none

