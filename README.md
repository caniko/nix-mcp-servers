# nix-mcp-servers

Standalone Nix packages for four MCP servers. The flake targets `x86_64-linux`
and `aarch64-linux`; it does not configure MCP clients or desktop launchers.

| Package | Contents |
| --- | --- |
| `blender-mcp` | Blender MCP stdio server. It discovers Blender sessions through the extension's instance registry. |
| `blender-mcp-extension` | Matching extension directory and installable ZIP under `share/blender-mcp-extension/`. Install and enable the ZIP in Blender before starting a session. |
| `blender-mcp-skill` | Upstream agent skill and its references and scripts, under `share/skills/blender-mcp/`. |
| `blender-mcp-test-env` | Python environment with MCP and Pillow for client-side tests. |
| `freecad-mcp` | FreeCAD MCP stdio server. Install and enable the matching addon in FreeCAD. |
| `freecad-mcp-addon` | Matching addon under `share/freecad/Mod/FreeCADMCP/`. |
| `hetzner-mcp-dns` | Hetzner Cloud DNS stdio server. The package exposes only the DNS entry point. |
| `purelymail-mcp-server` | Purelymail email service stdio server. |

Build a package with `nix build .#blender-mcp-extension` from this checkout, or
run a server over stdio with `nix run .#freecad-mcp`. Use `overlays.default` to
add the same packages to an existing Nixpkgs import.

## Blender patches

- `disable-telemetry`: disables telemetry at the source.
- `registry-only`: requires a registered Blender session instead of falling back to a fixed endpoint.
- `discovery-timeouts`: bounds connections and handshakes during discovery.
- `serialization-vectors`: serializes Blender values that expose `to_tuple()`.
- `screenshot-guard`: rejects a viewport with no drawable area before native capture.
- `skill-policy`: limits layout changes to requested work and makes motion-blur changes conditional.

`nix flake check --max-jobs 2 --cores 4` runs formatting, the Blender Python
suite and extension/registry smoke checks, the FreeCAD import and addon checks,
and the Hetzner DNS and Purelymail stdio handshake and tool-list checks without credentials.
The copied Blender startup and launcher fixtures require the Canix launchers;
they are not standalone checks.

## Hetzner DNS license

Hetzner MCP DNS 4.1.0 is **FSL-1.1-MIT**, which Nixpkgs classifies as unfree
redistributable. The flake opts in to `hetzner-mcp-dns` only for its own package
set. When using the overlay, add this package to your Nixpkgs configuration:

```nix
config.allowUnfreePredicate = pkg:
  builtins.elem (nixpkgs.lib.getName pkg) ["hetzner-mcp-dns"];
```

If you already use a predicate, extend it rather than replacing it. No blanket
unfree opt-in is needed. The repository's packaging is MIT; upstream software
keeps its own license.
