@rem bdb: library; public: .bdb.load .bdb.save .bdb.list .bdb.get .bdb.put
@for %%L in (:.bdb.load :.bdb.save :.bdb.list :.bdb.get :.bdb.put) do @if "%~1" == "%%L" (@shift /1&@goto %%L)
@goto bdb

@rem bdb(file, list|get|set|del, [key], [value]): N in env:ERRORLEVEL
@rem   manageKeyValueFile(databaseFile, action, key, value)
:bdb
@set ".bdb.rc=0"
  @if "%~2" == "" (@echo usage: %~n0 file list [prefix] ^| get key ^| set key value ^| del key&@set "ERRORLEVEL=2"&@goto .std.err.out)
  @if /i "%~2" == "list" (@call :.bdb.list "%~1" "%~3"&@goto bdb.end)
  @if "%~3" == "" (@echo [%~n0] %~2 needs a key>&2&@set "ERRORLEVEL=2"&@goto .std.err.out)
  @if /i "%~2" == "get" (@call :.bdb.get "%~1" "%~3"&@goto bdb.end)
  @if /i "%~2" == "set" (@set ".bdb.cli.v=%~4"&@call :.bdb.put "%~1" "%~3"&@goto bdb.end)
  @if /i "%~2" == "del" (@set ".bdb.cli.v="&@call :.bdb.put "%~1" "%~3"&@goto bdb.end)
@echo [%~n0] unknown action %~2>&2&@set "ERRORLEVEL=2"&@goto .std.err.out
  :bdb.end
@set ".bdb.cli.v="&@set "ERRORLEVEL=%.bdb.rc%"&@set ".bdb.rc="&@goto .std.err.out

@rem bdb.load(file, keyPrefix, varPrefix): void in env:<varPrefix>*
@rem   loadKeysWithPrefixIntoVariables(databaseFile, keyPrefix, variablePrefix)
:.bdb
  :.bdb.load
@set ".bdb.f=%~1"&@set ".bdb.kp=%~2"&@set ".bdb.vp=%~3"
  @if NOT exist "%.bdb.f%" (@goto .bdb.end)
@for /f "usebackq tokens=1* delims==" %%A in ("%.bdb.f%") do @set ".bdb.k=%%A"&@set ".bdb.v=%%B"&@call :.bdb.load.one
  :.bdb.end
@for %%V in (.bdb.f .bdb.kp .bdb.vp .bdb.k .bdb.v .bdb.t .bdb.ok .bdb.e .bdb.o) do @set "%%V="
@goto :eof
  :.bdb.load.one
@call :.bdb.match
  @if NOT defined .bdb.ok (@goto :eof)
@call :.bdb.esc
@set %.bdb.vp%%.bdb.t%=%.bdb.e%
@goto :eof

@rem bdb.save(file, keyPrefix, varPrefix): N in env:.bdb.rc
@rem   replaceKeysWithPrefixFromVariables(databaseFile, keyPrefix, variablePrefix)
:.bdb.save
@set ".bdb.f=%~1"&@set ".bdb.kp=%~2"&@set ".bdb.vp=%~3"&@set ".bdb.rc=0"
@for %%D in ("%.bdb.f%") do @if NOT exist "%%~dpD" @md "%%~dpD" >NUL 2>NUL
@set ".bdb.o=%.bdb.f%.%random%.tmp"
@>"%.bdb.o%" (
  @if exist "%.bdb.f%" @for /f "usebackq tokens=1* delims==" %%A in ("%.bdb.f%") do @set ".bdb.k=%%A"&@call :.bdb.match&@if NOT defined .bdb.ok @echo(%%A=%%B
  @for /f "tokens=1* delims==" %%A in ('@set "%.bdb.vp%" 2^>NUL') do @set ".bdb.k=%%A"&@set ".bdb.v=%%B"&@call :.bdb.save.one
)
@move /y "%.bdb.o%" "%.bdb.f%" >NUL 2>NUL
  @if errorlevel 1 (@set ".bdb.rc=1"&@del "%.bdb.o%" >NUL 2>NUL)
@goto .bdb.end
  :.bdb.save.one
@call set ".bdb.t=%%.bdb.k:*%.bdb.vp%=%%"
  @if NOT "%.bdb.vp%%.bdb.t%" == "%.bdb.k%" (@goto :eof)
@call :.bdb.esc
@echo(%.bdb.kp%%.bdb.t%=%.bdb.e%
@goto :eof

@rem bdb.list(file, keyPrefix): void
@rem   printKeysWithPrefix(databaseFile, keyPrefix)
:.bdb.list
@set ".bdb.f=%~1"&@set ".bdb.kp=%~2"
  @if NOT exist "%.bdb.f%" (@goto .bdb.end)
@for /f "usebackq tokens=1* delims==" %%A in ("%.bdb.f%") do @set ".bdb.k=%%A"&@call :.bdb.match&@if defined .bdb.ok @echo(%%A=%%B
@goto .bdb.end

@rem bdb.get(file, key): N in env:.bdb.rc
@rem   printValueOfKey(databaseFile, key)
:.bdb.get
@set ".bdb.f=%~1"&@set ".bdb.rc=1"
  @if NOT exist "%.bdb.f%" (@goto .bdb.end)
@for /f "usebackq tokens=1* delims==" %%A in ("%.bdb.f%") do @if /i "%%A" == "%~2" @set ".bdb.rc=0"&@echo(%%B
@goto .bdb.end

@rem bdb.put(file, key): N in env:.bdb.rc
@rem   setOrDeleteKey(databaseFile, key, valueIn.bdb.cli.v)
:.bdb.put
@for /f "delims==" %%V in ('@set ".bdb.p." 2^>NUL') do @set "%%V="
@call :.bdb.load "%~1" "%~2" ".bdb.p."
  @if defined .bdb.cli.v (@set ".bdb.p.=%.bdb.cli.v%") else (@set ".bdb.p.=")
@call :.bdb.save "%~1" "%~2" ".bdb.p."
@set ".bdb.p.="
@goto :eof

@rem bdb.match(): B in env:.bdb.ok
@rem   keyStartsWithPrefix(keyIn.bdb.k, prefixIn.bdb.kp)
:.bdb.match
@set ".bdb.ok="&@set ".bdb.t="
  @if NOT defined .bdb.kp (@set ".bdb.ok=1"&@set ".bdb.t=%.bdb.k%"&@goto :eof)
@call set ".bdb.t=%%.bdb.k:*%.bdb.kp%=%%"
  @if /i "%.bdb.kp%%.bdb.t%" == "%.bdb.k%" (@set ".bdb.ok=1")
@goto :eof

@rem bdb.esc(): S in env:.bdb.e
@rem   escapeValueForOneUnquotedParse(valueIn.bdb.v)
:.bdb.esc
@set ".bdb.e="
  @if NOT defined .bdb.v (@goto :eof)
@set ".bdb.e=%.bdb.v:"={q}%"
@set ".bdb.e=%.bdb.e:^=^^^^%"
@set ".bdb.e=%.bdb.e:&=^^^&%"
@set ".bdb.e=%.bdb.e:|=^^^|%"
@set ".bdb.e=%.bdb.e:<=^^^<%"
@set ".bdb.e=%.bdb.e:>=^^^>%"
@set .bdb.e=%.bdb.e:{q}=^^^"%
@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
