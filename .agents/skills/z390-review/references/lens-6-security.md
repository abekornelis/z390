# Lens 6: Security

Running a z390 program is trusted. These inputs are untrusted: assembly source, macros, copy members, command-line options, option files, object decks, linker input, environment variables, `.BAT` and bash arguments, a GUAM or terminal session, an `.RT` script, and a TCPIO connection that arrives from the network.

A check applies to code the change adds or alters. An existing behavior the change does not touch is left as it stands. A change that does not add or alter that kind of path meets the check.

## Accepted risks

These behaviors are accepted. A change that leaves one of them as it stands meets this lens. A change that widens one of them fails this lens.

- SVC 34 (`svc_cmd`) starts a host command for a program that is running.
- A DCB or LOAD name may be any path. SVC 40 (`svc_extract`) returns an environment variable.
- A path on `DSNAME` or `DSN` for `PUNCH` and `AREAD` is the case `doc/user_guide/z390/z390_options.md` describes for `SYSPCH` and `SYSDAT`. A `DDNAME` is an environment variable. `get_file_name` and `find_file_name` take a name that contains a separator, or a drive letter, as the path.
- `z390.OPT` is read from `user.dir`. That is the default install directory named in the options page.
- The TCPIO server socket is opened with `new ServerSocket(port)` and listens on every interface.

## Invariants

A change that breaks one of these fails this lens.

- A relocation applied while loading a module stays inside the execution engine.
- `PROTECT` covers the stores that test `tz390.opt_protect`. A new store of guest memory uses that same test.

## Commands

A host command started for a program that is running is the accepted SVC 34 case. Any other command the change builds from untrusted input is passed as an argument array. A file name, an option, or source text placed in one shell string fails this lens. `perl/z390.pl` is that shape: it passes the Java command, the file name, and the options to the shell as one string. The same shape in `Runtime.getRuntime().exec` fails this lens when the change adds or alters that call.

## Paths

A file path the change builds from untrusted input stays inside the directory that input is allowed to name. In a linker script, `NAME` is stored in `tz390.pgm_name` and concatenated into the output path. `ALIAS` is passed to `get_file_name`. A change that lets `NAME`, `ALIAS`, or a new name of that kind write outside the output directory fails this lens. The accepted DCB, LOAD, and `DSNAME` cases stay as they are.

## Bounds

A length, a count, or a size the change takes from untrusted input is checked before the code allocates or reads. A missing upper bound fails this lens.

## Parsers

A quoted macro operand is matched by `parm_pattern` with `([^']|(['][']))*`. `az390.get_bal_line` waits until `bal_line_full` is set. A change that leaves a quoted operand able to end the mz390 thread while az390 stays in that wait fails this lens.

## Availability

A limit the change places on connections, memory, or files taken from untrusted input has a fixed ceiling. The TCPIO accept loop claims a connection slot before `accept` and leaves the loop when no slot is free. A connection thread calls `Thread.yield` while `tcp_conn_msg_ready` stays true, and `tcp_alloc_conn` does not clear that flag. A change that keeps the early claim, the exit from the accept loop, or the yield loop fails this lens.

## Clients

An index or a port the change uses to answer a client is the index or the port of that client. A reusable slot carries a generation, and a reply carries the generation it was issued for. A TCPIO server send names the client by slot index and checks that the slot's port matches. The slot can be freed and given to a later client with no generation. A change that lets a reply for one client be written to a later client in that slot fails this lens.

`tcpio_find_client_port` declares a local `cur_tcp_client_index` and does not update the field. Server receive returns a connection that has a message ready without requiring that connection's port to be the requested port. A change that keeps the local index, or that returns another port's data, fails this lens.

A new listening socket names the local address it binds. Copying the accepted TCPIO bind of every interface onto that new socket fails this lens.

## Supply chain

Every workflow under `.github/workflows` sets `permissions: {}` at workflow level and grants each job only the permissions that job uses. A write-capable token on a job that does not push fails this lens.

An action is pinned to a full commit SHA, or the workflow uses a dependency lockfile that pins every action, including transitive actions. A reusable workflow call is pinned to a full commit SHA. A tag pin fails this lens.

A `run` step receives untrusted event text through an environment variable. Placing `github.event` text inside the script fails this lens. A `pull_request_target` workflow runs the workflow file from the default branch. Checking out the pull-request head and running that tree fails this lens.

A tool or jar the change downloads is checked against a published checksum before it runs. `bash/getcheckstyle` downloads the Checkstyle jar with no checksum, and `bash/bldjar` runs that jar. A download the change adds or alters with no checksum fails this lens.

## Secrets

A token, a password, or a credential used by the build or the tool is kept out of source, trace, a dump of the tool, an `.ERR` or `.LOG` line, and the workflow log. A change that writes one there fails this lens. A dump of a running program remains part of execution.
