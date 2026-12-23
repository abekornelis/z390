package org.z390.test

import org.junit.jupiter.api.Test

import java.nio.charset.StandardCharsets
import java.nio.file.Files
import java.nio.file.Path
import java.nio.file.StandardCopyOption

// Exercise *Changed of the text-file checker in a temporary git checkout.
// Input is none. Output is the JUnit result of each case. A missing
// expected exit or report text fails that case. It creates and removes a
// temporary checkout, copies the checker and .gitattributes into that
// checkout, and runs git there. It does not change the real clone.
// os is the operating-system name used to choose the checker flavour.
class RunCheckTextFiles extends z390Test {

    // os is the host operating-system name.
    def os = System.getProperty('os.name')

    // Create a temporary checkout, commit one good text file, and require
    // *Changed to check nothing.
    // Input is none. Output is none. A wrong exit or a missing Checked 0
    // fails the test. It creates and removes a temporary checkout.
    // It builds the checkout, applies the case change, runs the checker,
    // and asserts the result.
    @Test
    void test_cleanChanged() {
        // work is the temporary checkout for this case.
        Path work = newCheckout(['keep.txt': 'keep\n'])
        try {
            // result is the checker exit and streams.
            def result = runChecker(work, '*Changed')
            assert result.code == 0, reportOf(result)
            assert result.out.contains('Checked 0'), reportOf(result)
        } finally {
            deleteTree(work)
        }
    }

    // Change one committed good text file and require *Changed to check it.
    // Input is none. Output is none. A missing Checked 1 fails the test.
    // It creates and removes a temporary checkout.
    // It builds the checkout, applies the case change, runs the checker,
    // and asserts the result.
    @Test
    void test_oneChangedGood() {
        // work is the temporary checkout for this case.
        Path work = newCheckout(['keep.txt': 'keep\n'])
        try {
            writeText(work.resolve('keep.txt'), 'changed\n')
            // result is the checker exit and streams.
            def result = runChecker(work, '*Changed')
            assert result.code == 0, reportOf(result)
            assert result.out.contains('Checked 1'), reportOf(result)
        } finally {
            deleteTree(work)
        }
    }

    // Change two committed good text files and require the checked count
    // to match.
    // Input is none. Output is none. A missing Checked 2 fails the test.
    // It creates and removes a temporary checkout.
    // It builds the checkout, applies the case change, runs the checker,
    // and asserts the result.
    @Test
    void test_moreThanOneChangedGood() {
        // work is the temporary checkout for this case.
        Path work = newCheckout(['one.txt': 'one\n', 'two.txt': 'two\n'])
        try {
            writeText(work.resolve('one.txt'), 'one-changed\n')
            writeText(work.resolve('two.txt'), 'two-changed\n')
            // result is the checker exit and streams.
            def result = runChecker(work, '*Changed')
            assert result.code == 0, reportOf(result)
            assert result.out.contains('Checked 2'), reportOf(result)
        } finally {
            deleteTree(work)
        }
    }

    // Leave a tracked file with no final line ending unchanged.
    // Input is none. Output is none. *Changed must exit 0 and omit that
    // path. *All must exit 1 and name that path. It creates and removes a
    // temporary checkout.
    // It builds the checkout, applies the case change, runs the checker,
    // and asserts the result.
    @Test
    void test_unchangedMissingEol() {
        // work is the temporary checkout for this case.
        Path work = newCheckout(['keep.txt': 'keep\n', 'noeol.txt': 'noeol'])
        try {
            // changed is the *Changed checker exit and streams.
            def changed = runChecker(work, '*Changed')
            assert changed.code == 0, reportOf(changed)
            assert !combined(changed).contains('noeol.txt'), reportOf(changed)
            // all is the *All checker exit and streams.
            def all = runChecker(work, '*All')
            assert all.code == 1, reportOf(all)
            assert combined(all).contains('noeol.txt'), reportOf(all)
        } finally {
            deleteTree(work)
        }
    }

    // Change a tracked file so it has no final line ending.
    // Input is none. Output is none. *Changed must exit 1 and name that
    // path. It creates and removes a temporary checkout.
    // It builds the checkout, applies the case change, runs the checker,
    // and asserts the result.
    @Test
    void test_changedMissingEol() {
        // work is the temporary checkout for this case.
        Path work = newCheckout(['keep.txt': 'keep\n'])
        try {
            writeText(work.resolve('keep.txt'), 'keep')
            // result is the checker exit and streams.
            def result = runChecker(work, '*Changed')
            assert result.code == 1, reportOf(result)
            assert combined(result).contains('keep.txt'), reportOf(result)
        } finally {
            deleteTree(work)
        }
    }

    // Add an untracked file with no final line ending.
    // Input is none. Output is none. *Changed must exit 1 and name that
    // path. It creates and removes a temporary checkout.
    // It builds the checkout, applies the case change, runs the checker,
    // and asserts the result.
    @Test
    void test_untrackedMissingEol() {
        // work is the temporary checkout for this case.
        Path work = newCheckout(['keep.txt': 'keep\n'])
        try {
            writeText(work.resolve('fresh.txt'), 'fresh')
            // result is the checker exit and streams.
            def result = runChecker(work, '*Changed')
            assert result.code == 1, reportOf(result)
            assert combined(result).contains('fresh.txt'), reportOf(result)
        } finally {
            deleteTree(work)
        }
    }

    // Delete a tracked path and require *Changed to skip it.
    // Input is none. Output is none. The report must not name that path as
    // unreadable. It creates and removes a temporary checkout.
    // It builds the checkout, applies the case change, runs the checker,
    // and asserts the result.
    @Test
    void test_deletedPath() {
        // work is the temporary checkout for this case.
        Path work = newCheckout(['keep.txt': 'keep\n', 'gone.txt': 'gone\n'])
        try {
            Files.delete(work.resolve('gone.txt'))
            // result is the checker exit and streams.
            def result = runChecker(work, '*Changed')
            assert result.code == 0, reportOf(result)
            assert !combined(result).contains('Unreadable'), reportOf(result)
            assert !combined(result).contains('gone.txt'), reportOf(result)
        } finally {
            deleteTree(work)
        }
    }

    // Pass an argument other than *All or *Changed.
    // Input is none. Output is none. The checker must exit 8 and write the
    // usage line. It creates and removes a temporary checkout.
    // It builds the checkout, applies the case change, runs the checker,
    // and asserts the result.
    @Test
    void test_badArgument() {
        // work is the temporary checkout for this case.
        Path work = newCheckout(['keep.txt': 'keep\n'])
        try {
            // result is the checker exit and streams.
            def result = runChecker(work, 'NOPE')
            assert result.code == 8, reportOf(result)
            assert combined(result).contains('usage:'), reportOf(result)
        } finally {
            deleteTree(work)
        }
    }

    // Rename a committed file that has no final line ending. The source
    // name is xxxkeep.txt, whose unread porcelain slice is keep.txt.
    // Input is none. Output is none. *Changed must exit 1, name the new
    // path, and check one file. The old path must not be reported as
    // unreadable. It creates and removes a temporary checkout.
    // It builds the checkout, applies the case change, runs the checker,
    // and asserts the result.
    @Test
    void test_renamedMissingEol() {
        // work is the temporary checkout for this case.
        Path work = newCheckout(['keep.txt': 'keep\n'])
        try {
            writeText(work.resolve('xxxkeep.txt'), 'old')
            runGit(work, ['add', 'xxxkeep.txt'])
            runGit(work, ['commit', '-m', 'old'])
            runGit(work, ['mv', 'xxxkeep.txt', 'new.txt'])
            // result is the checker exit and streams.
            def result = runChecker(work, '*Changed')
            assert result.code == 1, reportOf(result)
            assert combined(result).contains('new.txt'), reportOf(result)
            assert combined(result).contains('Checked 1'), reportOf(result)
            assert !combined(result).contains('Unreadable'), reportOf(result)
        } finally {
            deleteTree(work)
        }
    }

    // Copy a committed file to a new path that has no final line ending.
    // The source text is long enough for git copy detection. The source is
    // modified, left without a final line ending, and that change is staged
    // with the copy. Input is none. Output is none. Git status must report
    // a copy. *Changed must exit 1 and name both source.txt and copied.txt.
    // It creates and removes a temporary checkout.
    // It builds the checkout, applies the case change, runs the checker,
    // and asserts the result.
    @Test
    void test_copiedMissingEol() {
        // work is the temporary checkout for this case.
        Path work = newCheckout(['keep.txt': 'keep\n'])
        try {
            runGit(work, ['config', 'status.renames', 'copies'])
            // copyText is the source text, long enough for git copy detection.
            String copyText = 'abcdefghijklmnopqrstuvwxyz' * 20
            writeText(work.resolve('source.txt'), copyText + '\n')
            runGit(work, ['add', 'source.txt'])
            runGit(work, ['commit', '-m', 'source'])
            writeText(work.resolve('source.txt'), copyText + 'changed')
            writeText(work.resolve('copied.txt'), copyText + 'changed')
            runGit(work, ['add', 'source.txt', 'copied.txt'])
            // status is the porcelain status of the temporary checkout.
            def status = runCommand(work, ['git', 'status', '--porcelain'])
            assert status.code == 0, reportOf(status)
            // it is one porcelain status line.
            assert status.out.readLines().any { it.startsWith('C') }, reportOf(status)
            // result is the checker exit and streams.
            def result = runChecker(work, '*Changed')
            assert result.code == 1, reportOf(result)
            assert combined(result).contains('copied.txt'), reportOf(result)
            assert combined(result).contains('source.txt'), reportOf(result)
        } finally {
            deleteTree(work)
        }
    }

    // Build a temporary git checkout with the checker copies.
    // Input is files, a map of path to text. Output is the checkout path.
    // It creates the directory, copies .gitattributes and the checkers,
    // writes the files, and commits them. Git identity is set only there.
    Path newCheckout(Map files) {
        // work is the temporary checkout directory.
        Path work = Files.createTempDirectory('z390-checktext-')
        Files.createDirectories(work.resolve('bash'))
        Files.createDirectories(work.resolve('bat'))
        Files.copy(new File(basePath('.gitattributes')).toPath(), work.resolve('.gitattributes'), StandardCopyOption.REPLACE_EXISTING)
        Files.copy(new File(basePath('bash', 'checktextfiles')).toPath(), work.resolve('bash').resolve('checktextfiles'), StandardCopyOption.REPLACE_EXISTING)
        Files.copy(new File(basePath('bat', 'CheckTextFiles.PS1')).toPath(), work.resolve('bat').resolve('CheckTextFiles.PS1'), StandardCopyOption.REPLACE_EXISTING)
        // name is one file path in files. text is that file's text.
        files.each { name, text -> writeText(work.resolve(name.toString()), text.toString()) }
        runGit(work, ['init'])
        runGit(work, ['config', 'user.email', 'checktext@example.com'])
        runGit(work, ['config', 'user.name', 'checktext'])
        runGit(work, ['add', '-A'])
        runGit(work, ['commit', '-m', 'baseline'])
        return work
    }

    // Write text as UTF-8 bytes.
    // Input is path, the file to write, and text, the characters to store.
    // Output is none. It replaces that file. It has no other side effects.
    // It writes the UTF-8 bytes of text to path.
    void writeText(Path path, String text) {
        Files.write(path, text.getBytes(StandardCharsets.UTF_8))
    }

    // Run one git command in the temporary checkout.
    // Input is work, the temporary checkout, and args, the git arguments.
    // Output is none. A nonzero git exit fails the test. It starts git in
    // work and reads that result. GIT_DIR and GIT_WORK_TREE are removed
    // from the child so git uses that checkout. Commands such as init,
    // add, commit, and mv write that checkout. It has no other side
    // effects.
    // It builds the git command, runs it, and asserts exit 0.
    void runGit(Path work, List args) {
        // cmd is git followed by the arguments.
        List cmd = ['git'] + args
        // result is git's exit and streams.
        def result = runCommand(work, cmd)
        assert result.code == 0, "RunCheckTextFiles.groovy: git ${args.join(' ')} failed: ${reportOf(result)}"
    }

    // Run the checker that this operating system uses.
    // Input is work, the temporary checkout, and arg, the checker argument.
    // Output is the checker exit and streams. It reads os. On Windows it
    // reads PATH, and it may read the Windows PowerShell path, through
    // commandPath. It starts the checker in work through runCommand, which
    // removes GIT_DIR and GIT_WORK_TREE from the child and reads the
    // child's streams and exit. It has no other side effects.
    // On Windows it starts powershell, then pwsh, with -NoProfile -File.
    // On any other system it starts bash/checktextfiles.
    def runChecker(Path work, String arg) {
        if (os.startsWith('Windows')) {
            // host is powershell.exe, or pwsh when powershell is absent.
            String host = commandPath('powershell.exe')
            if (host == null) {
                host = commandPath('pwsh')
            }
            assert host != null, 'RunCheckTextFiles.groovy: powershell.exe and pwsh are missing'
            return runCommand(work, [host, '-NoProfile', '-File', work.resolve('bat').resolve('CheckTextFiles.PS1').toString(), arg])
        }
        return runCommand(work, ['bash', work.resolve('bash').resolve('checktextfiles').toString(), arg])
    }

    // Find an executable on PATH.
    // Input is name, the executable file name. Output is the absolute path,
    // or null when it is absent. It reads PATH, and for powershell.exe it
    // may read the Windows PowerShell path. It has no other side effects.
    // It tests each PATH directory, then that system path, and returns the
    // first existing file.
    String commandPath(String name) {
        // path is the PATH value. part is one PATH directory.
        String path = System.getenv('PATH')
        if (path == null) {
            return null
        }
        for (String part : path.split(File.pathSeparator)) {
            // candidate is the executable path in this PATH directory.
            File candidate = new File(part, name)
            if (candidate.isFile()) {
                return candidate.getAbsolutePath()
            }
        }
        if (name == 'powershell.exe') {
            // system is the Windows PowerShell path used when PATH has none.
            File system = new File('C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe')
            if (system.isFile()) {
                return system.getAbsolutePath()
            }
        }
        return null
    }

    // Start one command and capture its streams.
    // Input is work, the temporary checkout, and cmd, the command words.
    // Output is a map with code, out, and err. It starts the command in
    // work, removes GIT_DIR and GIT_WORK_TREE from the child, and reads
    // the child's streams and exit. It has no other side effects.
    // It starts the process, captures both streams, waits, and returns the
    // map.
    def runCommand(Path work, List cmd) {
        // builder starts the command in the temporary checkout.
        // it is one command word.
        ProcessBuilder builder = new ProcessBuilder(cmd.collect { it.toString() })
        builder.directory(work.toFile())
        builder.environment().remove('GIT_DIR')
        builder.environment().remove('GIT_WORK_TREE')
        // proc is the started process.
        Process proc = builder.start()
        // out and err are the captured streams.
        String out = proc.inputStream.getText('UTF-8')
        String err = proc.errorStream.getText('UTF-8')
        // code is the process exit.
        int code = proc.waitFor()
        return [code: code, out: out, err: err]
    }

    // Join stdout and stderr for a report assertion.
    // Input is result, the map with out and err. Output is the combined
    // text. It has no side effects.
    // It concatenates result.out and result.err.
    String combined(def result) {
        return "${result.out}${result.err}"
    }

    // Format a checker or git result for an assertion message.
    // Input is result, the map with code, out, and err. Output is
    // RunCheckTextFiles.groovy: and the exit and both streams. It has no
    // side effects.
    // It writes the script name, the exit, stdout, and stderr into one string.
    String reportOf(def result) {
        return "RunCheckTextFiles.groovy: exit ${result.code}\nstdout:\n${result.out}\nstderr:\n${result.err}"
    }

    // Remove a temporary checkout.
    // Input is work, the temporary checkout path. Output is none. A missing
    // path is ignored. It reads whether work exists and removes that tree.
    // It has no other side effects.
    // It returns when work is absent, otherwise it deletes the directory.
    void deleteTree(Path work) {
        if (work == null || !Files.exists(work)) {
            return
        }
        work.toFile().deleteDir()
    }
}
