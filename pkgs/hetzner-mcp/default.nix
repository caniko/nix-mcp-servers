{pkgs}:
pkgs.buildNpmPackage (finalAttrs: {
  pname = "hetzner-mcp-dns";
  version = "4.1.0";

  src = pkgs.fetchFromGitHub {
    owner = "lazyants";
    repo = "hetzner-mcp-server";
    # v4.1.0
    rev = "b48df2d4a802e5321248d3823bfcddc03d58528f";
    hash = "sha256-nu7HqauOZaLUzOVKNa/x+y3Z5sCISzDmAURlSxwS2gQ=";
  };
  nodejs = pkgs.nodejs_24;
  npmDepsHash = "sha256-fE26RHdZehbDBQICMC8emb9YNHImh4OzWmv4xiYLmlo=";

  preInstall = ''
    npm pkg delete bin
    npm pkg set bin.hetzner-mcp-dns=dist/entry-dns.js
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [pkgs.jq];
  installCheckPhase = ''
    runHook preInstallCheck
    test "$(ls "$out/bin")" = hetzner-mcp-dns
    unset HETZNER_API_TOKEN HETZNER_STORAGE_API_TOKEN
    timeout 10 "$out/bin/hetzner-mcp-dns" > mcp-smoke.jsonl <<'EOF'
    {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"canix-smoke","version":"1"}}}
    {"jsonrpc":"2.0","method":"notifications/initialized"}
    {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    EOF
    jq -es '
      any(.[]; .id == 1 and .result.serverInfo == {name: "hetzner-mcp-dns", version: "${finalAttrs.version}"})
      and any(.[]; .id == 2 and any(.result.tools[]; .name == "hetzner_list_zones"))
    ' mcp-smoke.jsonl
    runHook postInstallCheck
  '';

  meta = {
    description = "Hetzner Cloud DNS Model Context Protocol server";
    homepage = "https://github.com/lazyants/hetzner-mcp-server";
    license = pkgs.lib.licenses.fsl11Mit;
    mainProgram = "hetzner-mcp-dns";
  };
})
