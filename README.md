# RadCmdPlus
Enhancements for cmd setup and use.

## Install

To install, clone the repository:
```
git clone https://github.com/RadAd/RadCmdPlus.git "%LOCALAPPDATA%\Programs\RadSoft\RadCmdPlus"
```

Add the following lines to your cmd startup script:
```
@call "%LOCALAPPDATA%\Programs\RadSoft\RadCmdPlus\CmdStartup.bat"
```

## [CmdStartup](CmdStartup.bat)
Initializes the cmd environment.

For user customisation it executes all batch files in `%LOCALAPPDATA%\RadCmdPlus\Startup`.
Use [RadModule](bin/RadModule.bat) to add the [Startup Modules](#startup-modules) there,
eg the Macros module loads the aliases from `%LOCALAPPDATA%\RadCmdPlus\macros\macros.dat`.

## Utilities

### [RadAlias](bin/RadAlias.bat)
Manage aliases for the command line.

**alias:** alias

### [RadChDir](bin/RadChDir.bat)
Enhancement over standard `chdir`:
- Will always change drive when necessary
- `-` will change to last directory
- Network drives will use pushd instead
- `~` will expand to the home directory

**alias:** cd, chdir

### [RadColorEcho](bin/RadColorEcho.bat)
Like echo with color.

### [RadDirBookmark](bin/RadDirBookmark.bat)
Directory bookmarks.

Save directory bookmarks to quickly change to later.

**alias:** bm

### [RadDirHistory](bin/RadDirHistory.bat)
Directory history.

Save directory changes in history to quickly change to later.

**alias:** scd

### [RadModule](bin/RadModule.bat)
Startup module management.

List, install or uninstall the [Startup Modules](#startup-modules) for the current user.

### [RadPostCd](bin/RadPostCd.bat)
All batch files in `%LOCALAPPDATA%\RadCmdPlus\PostCd` will be executed after current directory is changed.

### [RadPath](bin/RadPath.bat)
Manage the path.

Add, remove or list the directories in the path.

**alias:** path

### [RadPrintPath](bin/RadPrintPath.bat)
Print out path line by line.

Highlights duplicate entries and non-existant directories.

### [RadPrompt](bin/RadPrompt.bat)
Enhancement for the prompt.

A simple way to create a nice looking prompt.

### [RadShim](bin/RadShim.bat)
Shim management.

Use shims instead of extending the path.

Shims are created for the current user in `%LOCALAPPDATA%\RadCmdPlus\Shims`.
From an elevated prompt, use `RadShim create /all <target>` to create a shim for all users in `%ProgramFiles%\RadCmdPlus\Shims`.
Only do this for targets that other users cannot modify, such as programs in `%ProgramFiles%`.

## Startup Modules
The batch files in the repository's [Startup](Startup) folder are optional example modules.
CmdStartup does not run them from there: it only runs the batch files in `%LOCALAPPDATA%\RadCmdPlus\Startup`.

To use a module, install it for the current user with [RadModule](bin/RadModule.bat):
```
RadModule list
RadModule install Macros
RadModule install *
```
Installing writes a one-line batch file to `%LOCALAPPDATA%\RadCmdPlus\Startup` that calls the module in the repository,
so it picks up repository updates. It takes effect in new cmd windows.
To change a module, copy it to `%LOCALAPPDATA%\RadCmdPlus\Startup` and edit the copy instead:
RadModule never replaces or removes a file it did not write.

### [Computer](Startup/Computer.bat)
Execute computer specific startup batch files from `%LOCALAPPDATA%\RadCmdPlus\Startup\%COMPUTERNAME%`.

### [Macros](Startup/Macros.bat)
Load macros files using [doskey](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/doskey).

### [Shims](Startup/Shims.bat)
Initialisation for RadShim.bat.

