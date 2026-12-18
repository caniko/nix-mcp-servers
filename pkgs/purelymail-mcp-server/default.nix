{pkgs}:
pkgs.buildNpmPackage (finalAttrs: {
  pname = "purelymail-mcp-server";
  version = "3.0.2";

  src = pkgs.fetchFromGitHub {
    owner = "gui-wf";
    repo = "purelymail-mcp-server";
    rev = "e1a436bfc667f7473203ac68ed9f66ca545bfa3f";
    hash = "sha256-PnAkpSyqbHtYdAGdNxXiEv49DblqQJDuPHM4wnP9998=";
  };

  nodejs = pkgs.nodejs_22;
  npmDepsHash = "sha256-4sBMoTFaIMBHPc1CuQiq+FzRqIv2W9GiehyzWM1dyRM=";

  preBuild = ''
    if [ -f purelymail-api-spec.json ]; then
      npm run generate:types
    fi
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [pkgs.jq];
  installCheckPhase = ''
    runHook preInstallCheck
    test -x "$out/bin/purelymail-mcp-server"
    unset PURELYMAIL_API_KEY
    MOCK_MODE=true timeout 10 "$out/bin/purelymail-mcp-server" > mcp-smoke.jsonl <<'EOF'
    {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"mcp-smoke","version":"1"}}}
    {"jsonrpc":"2.0","method":"notifications/initialized"}
    {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    EOF
    jq -es '
      any(.[]; .id == 1 and .result.serverInfo == {name: "purelymail-server", version: "${finalAttrs.version}"})
      and any(.[]; .id == 2 and (.result.tools | length) > 0)
    ' mcp-smoke.jsonl
    runHook postInstallCheck
  '';

  meta = {
    description = "Purelymail email service Model Context Protocol server";
    homepage = "https://github.com/gui-wf/purelymail-mcp-server";
    license = pkgs.lib.licenses.mit;
    mainProgram = "purelymail-mcp-server";
  };
})
