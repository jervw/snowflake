{
  writeShellApplication,
  lib,
  jq,
}:
# zellij, niri and umbriel come from PATH on purpose: the zellij client must
# match the running server's version, and the compositor CLI must match the
# running compositor. jq is not in runtimeInputs because the PATH export would
# leak into every shell of the long-lived zellij desktop app started from here.
writeShellApplication {
  name = "zellij-main";
  text = ''
    session="''${1:-main}"
    app_id="dev.zellij.Zellij"

    # The window title is "<session> | <pane title>", or "zellij: <session>"
    # right after reattaching.
    select_window() {
      ${lib.getExe jq} -r --arg app "$app_id" --arg s "$session" '
        first(.[]
          | select(.app_id == $app and (.title == "zellij: \($s)" or (.title | startswith("\($s) | "))))
          | .id) // empty'
    }

    window=""
    if [[ -n ''${NIRI_SOCKET:-} ]]; then
      window=$(niri msg -j windows | select_window)
      focus() { niri msg action focus-window --id "$1"; }
    elif [[ -n ''${UMBRIEL_SOCKET:-} ]]; then
      window=$(umbriel windows --json | select_window)
      focus() { umbriel msg window-focus "$1" >/dev/null; }
    fi

    if [[ -z $window ]]; then
      # Resurrecting can restore a layout with no terminal panes, which exits
      # immediately. Without --force this only removes an exited session.
      zellij delete-session "$session" >/dev/null 2>&1 || true
      exec zellij terminal -c "$session"
    fi

    # `zellij terminal <session>` would only mark the window urgent: the
    # running desktop app gets no activation token from the handoff.
    focus "$window"
  '';
}
