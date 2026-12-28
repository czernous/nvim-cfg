-- C#: csharp-ls is a .NET program built for one .NET version. On a machine that
-- has only a newer runtime it refuses to start ("You must install or update
-- .NET"), and the editor is left with no C# support until that old runtime is
-- installed. DOTNET_ROLL_FORWARD=Major lets it run on the newest runtime present
-- when its own is missing; with its own runtime installed nothing changes.
return {
  cmd_env = { DOTNET_ROLL_FORWARD = 'Major' },
}
