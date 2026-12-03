@echo off
rem bdb as a command: set, get, list by prefix, delete; values keep special characters.
setlocal
set "B=%LIB%\bdb\bdb.cmd"
set "F=%TEMP%\banix-bdb-test.db"
del "%F%" >NUL 2>&1
call "%B%" "%F%" set app.name banix
call "%B%" "%F%" set app.note "1 & 2 | <3>"
call "%B%" "%F%" set other.x 7
echo --- get
call "%B%" "%F%" get app.name
call "%B%" "%F%" get app.note
echo --- list app.
call "%B%" "%F%" list app.
echo --- missing key
call "%B%" "%F%" get app.none
echo exit %errorlevel%
echo --- delete
call "%B%" "%F%" del app.name
call "%B%" "%F%" list
del "%F%" >NUL 2>&1
