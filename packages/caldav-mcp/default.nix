{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_24,
}:
buildNpmPackage (finalAttrs: {
  pname = "caldav-mcp";
  version = "0.2.2";

  src = fetchFromGitHub {
    owner = "ni-c";
    repo = "caldav-mcp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nd3u49LJ+MAtHajZXcLg+YZeWVI2XCQ3mz7TUUIyVkc=";
  };

  npmDepsHash = "sha256-A3vqk8Nzkie4JloWj6j5fDw2fTzKQ/ruXAVlGaogBVk=";

  nodejs = nodejs_24;

  meta = {
    description = "MCP server for CalDAV calendars";
    homepage = "https://github.com/ni-c/caldav-mcp";
    license = lib.licenses.mit;
    mainProgram = "caldav-mcp";
  };
})
