{
  writeShellApplication,
  chafa,
  curl,
  fzf,
  gawk,
  yt-dlp,
}:
# mpv, setsid and xdg-open come from PATH so the home-manager mpv wrapper
# (scripts, yt-dlp hook) is the one that plays videos.
writeShellApplication {
  name = "yt-triage";
  runtimeInputs = [chafa curl fzf gawk yt-dlp];
  text = ''
    state=''${XDG_STATE_HOME:-$HOME/.local/state}/yt-triage
    thumbs=''${XDG_CACHE_HOME:-$HOME/.cache}/yt-triage
    list=$state/list.tsv
    cookies=''${YT_TRIAGE_COOKIES:-firefox:''${XDG_CONFIG_HOME:-$HOME/.config}/librewolf/librewolf}
    url='https://www.youtube.com/watch?v='

    mkdir -p "$state" "$thumbs"
    touch "$state/keep" "$state/drop"

    fetch() {
      yt-dlp --flat-playlist --cookies-from-browser "$cookies" \
        --print "%(id)s"$'\t'"%(channel,uploader|?)s"$'\t'"%(duration>%H:%M:%S|?)s"$'\t'"%(title)s" \
        :ytwatchlater >"$list.tmp"
      mv "$list.tmp" "$list"
    }

    rows() {
      gawk -F'\t' '
        ARGIND == 1 { done[$1]; next }
        ARGIND == 2 && !($1 in done) {
          sub(/^00:/, "", $3)
          printf "%s\t\033[36m%-24.24s\033[0m %8s  %s\n", $1, $2, $3, $4
        }
      ' <(cat "$state/keep" "$state/drop") "$list"
    }

    preview() {
      local img=$thumbs/$1.jpg
      [[ -s $img ]] || curl -sfLo "$img" "https://i.ytimg.com/vi/$1/mqdefault.jpg" || true
      gawk -F'\t' -v id="$1" '$1 == id { printf "\033[1m%s\033[0m\n%s · %s\n\n", $4, $2, $3; exit }' "$list"
      [[ -s $img ]] || return 0
      local fmt=()
      [[ -n ''${ZELLIJ-} || -n ''${KITTY_WINDOW_ID-} ]] && fmt=(-f kitty)
      chafa "''${fmt[@]}" -s "''${FZF_PREVIEW_COLUMNS}x$((FZF_PREVIEW_LINES - 5))" "$img"
    }

    case ''${1-} in
      "") ;;
      refresh) fetch ;;
      kept) sed "s|^|$url|" "$state/keep"; exit ;;
      _rows) rows; exit ;;
      _preview) preview "$2"; exit ;;
      _mark) shift; f=$1; shift; printf '%s\n' "$@" >>"$state/$f"; exit ;;
      *) echo "usage: yt-triage [refresh | kept]" >&2; exit 1 ;;
    esac

    [[ -s $list ]] || fetch

    rows | fzf --ansi --multi --with-shell 'bash -c' \
      --delimiter '\t' --with-nth 2.. \
      --header 'tab mark · enter play · ctrl-k keep · ctrl-d drop · ctrl-o browser' \
      --preview "$0 _preview {1}" --preview-window right,50%,wrap \
      --bind "enter:execute-silent(setsid -f mpv $url{1} >/dev/null 2>&1)" \
      --bind "ctrl-o:execute-silent(setsid -f xdg-open $url{1} >/dev/null 2>&1)" \
      --bind "ctrl-k:execute-silent($0 _mark keep {+1})+deselect-all+reload($0 _rows)" \
      --bind "ctrl-d:execute-silent($0 _mark drop {+1})+deselect-all+reload($0 _rows)" ||
      true

    printf 'kept %d · dropped %d · left %d\n' \
      "$(wc -l <"$state/keep")" "$(wc -l <"$state/drop")" "$(rows | wc -l)"
  '';
}
