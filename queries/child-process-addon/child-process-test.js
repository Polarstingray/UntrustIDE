const {
    exec,
    execSync,
    spawn,
    spawnSync,
    execFile,
    execFileSync
} = require('child_process');

const fs = require('fs');
const vscode = require('vscode');
const cp = require('node:child_process');

function readCommand() {
    return fs.readFileSync('cmd.txt', 'utf8');
}


// ========================================
// Positive Test Cases
// ========================================

// Test 1
function testExec() {
    exec(readCommand());
}

// Test 2
function testExecSync() {
    execSync(readCommand());
}

// Test 3
function testSpawn() {
    spawn("bash", ["-c", readCommand()]);
}

// Test 4
function testSpawnSync() {
    spawnSync("bash", ["-c", readCommand()]);
}

// Test 5
function testExecFile() {
    execFile("bash", ["-c", readCommand()]);
}

// Test 6
function testExecFileSync() {
    execFileSync("bash", ["-c", readCommand()]);
}

// Test 7
function testDynamicExecutable() {
    spawn(readCommand(), []);
}

// Test 8
function testWorkspaceConfig() {
    const command = vscode.workspace
        .getConfiguration("extension")
        .get("command");

    cp.exec(command);
}

// Test 9
async function testClipboard() {
    const command = await vscode.env.clipboard.readText();
    exec(command);
}

// Test 10
async function testAsyncFile() {
    const command = await fs.promises.readFile(
        "cmd.txt",
        "utf8"
    );

    exec(command);
}


// ========================================
// Negative Test Cases
// ========================================

// Test 11
function testFixedExec() {
    exec("echo hello");
}

// Test 12
function testFixedExecSync() {
    execSync("echo hello");
}

// Test 13
function testFixedSpawn() {
    spawn("echo", ["hello"]);
}

// Test 14
function testFixedSpawnSync() {
    spawnSync("echo", ["hello"]);
}

// Test 15
function testFixedExecFile() {
    execFile("node", ["--version"]);
}

// Test 16
function testFixedExecFileSync() {
    execFileSync("node", ["--version"]);
}

// Test 17
function testSafeSpawn() {
    spawn("echo", [readCommand()], {
        shell: false
    });
}

// Test 18
function testSafeExecFile() {
    execFile("echo", [readCommand()]);
}

// Test 19
function testUnusedInput() {
    const command = readCommand();
}

// Test 20
function testUnrelatedObject() {
    const obj = {
        exec(x) {}
    };

    obj.exec(readCommand());
}