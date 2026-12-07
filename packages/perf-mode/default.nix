{
  writeShellApplication,
  jq,
  libnotify,
}:
writeShellApplication {
  name = "perf-mode";
  runtimeInputs = [jq libnotify];
  text = ''
    niri_file="''${XDG_CONFIG_HOME:-$HOME/.config}/niri/perf-mode.kdl"
    umbriel_keys=(appearance.blur.enabled appearance.shadow.enabled)

    usage() {
      echo "usage: perf-mode [on|off|toggle|status]" >&2
      exit 2
    }

    if [[ -n ''${NIRI_SOCKET:-} ]]; then
      compositor=niri
    elif [[ -n ''${UMBRIEL_SOCKET:-} ]]; then
      compositor=umbriel
    else
      echo "perf-mode: no running niri or Umbriel session detected" >&2
      exit 1
    fi

    is_on() {
      case $compositor in
        niri) [[ -e $niri_file ]] ;;
        umbriel)
          umbriel config get appearance.blur.enabled --json \
            | jq -e '(.ok // .).override' >/dev/null
          ;;
      esac
    }

    enable() {
      case $compositor in
        niri) printf 'blur {\n    off\n}\n' >"$niri_file" ;;
        umbriel)
          for key in "''${umbriel_keys[@]}"; do
            umbriel config set "$key" false >/dev/null
          done
          ;;
      esac
    }

    disable() {
      case $compositor in
        niri) rm -f "$niri_file" ;;
        umbriel)
          for key in "''${umbriel_keys[@]}"; do
            umbriel config unset "$key" >/dev/null
          done
          ;;
      esac
    }

    report() {
      local state=off
      is_on && state=on
      echo "$state"
      if [[ ''${1:-} == notify ]]; then
        notify-send -a perf-mode -t 2000 "Performance mode $state" \
          "$([[ $state == on ]] && echo "Blur and shadows disabled" || echo "Visual effects restored")"
      fi
    }

    case ''${1:-toggle} in
      on) enable; report notify ;;
      off) disable; report notify ;;
      toggle)
        if is_on; then disable; else enable; fi
        report notify
        ;;
      status) report ;;
      *) usage ;;
    esac
  '';
}
