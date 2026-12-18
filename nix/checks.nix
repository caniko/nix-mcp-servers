{pkgs}: {
  # Building these runs the Python suites/import checks and the stdio smoke tests.
  inherit (pkgs) blender-mcp freecad-mcp hetzner-mcp-dns purelymail-mcp-server;

  blender-mcp-artifacts = let
    extension = "${pkgs.blender-mcp-extension}/share/blender-mcp-extension";
    skill = "${pkgs.blender-mcp-skill}/share/skills/blender-mcp";
  in
    pkgs.runCommand "blender-mcp-artifacts" {nativeBuildInputs = [pkgs.jq pkgs.unzip];} ''
      test -f ${extension}/blender_mcp/blender_manifest.toml
      test -f ${extension}/blender_mcp/schemas/node-tree-patch-v1.json
      unzip -t ${extension}/blender_mcp-${pkgs.blender-mcp-extension.version}.zip
      test -f ${skill}/SKILL.md
      test -f ${skill}/references/node-workflows.md
      test -f ${skill}/references/recovery.md
      test -f ${skill}/scripts/audit_node_frames.py
      ${pkgs.blender-mcp-test-env}/bin/python -B -c 'import mcp, PIL'

      export XDG_RUNTIME_DIR="$TMPDIR/run"
      mkdir -m 700 "$XDG_RUNTIME_DIR"
      ${pkgs.python3}/bin/python -B ${../pkgs/blender-mcp/registry_writer.py} \
        ${extension}/blender_mcp \
        --server ${pkgs.blender-mcp}/${pkgs.python3.sitePackages}/blender_mcp \
        > registry.json
      jq -e --arg dir "$XDG_RUNTIME_DIR/blender-mcp/instances" '
        .registry == $dir and .server_registry == $dir
        and .modes.registry == "700" and .modes.record == "600"
        and .contents.schema == "blender-mcp-instance/1"
        and .contents.blend_file == "second.blend"
        and .temporaries == []
      ' registry.json
      touch "$out"
    '';

  freecad-mcp-addon = pkgs.runCommand "freecad-mcp-addon-smoke" {} ''
    test -x ${pkgs.freecad-mcp}/bin/freecad-mcp
    test -f ${pkgs.freecad-mcp-addon}/share/freecad/Mod/FreeCADMCP/InitGui.py
    touch "$out"
  '';
}
