{
  lib,
  writeShellApplication,
  coreutils,
  util-linux,
  persistRoot ? "/persist",
  keep ? [],
}:
writeShellApplication {
  name = "persist-prune";
  runtimeInputs = [coreutils util-linux];
  text = ''
    default_root=${lib.escapeShellArg persistRoot}
    default_keep=(${lib.escapeShellArgs keep})

    usage() {
      cat <<EOF
    Usage: persist-prune [options]

    List paths under the persistence root that no active bind mount uses.
    Without --delete or --move nothing is changed.

    Options:
      -r, --root DIR    persistence root (default: $default_root)
      -k, --keep PATH   treat PATH (relative to root) as in use; repeatable
      -m, --move DIR    move orphans into DIR, keeping their relative paths
      -d, --delete      delete orphans
      -y, --yes         do not ask for confirmation
      -h, --help        show this help
    EOF
    }

    root=$default_root
    keep_args=("''${default_keep[@]}")
    action=list
    dest=
    yes=false

    while (($#)); do
      case $1 in
        -r | --root) root=''${2:?}; shift ;;
        -k | --keep) keep_args+=("''${2:?}"); shift ;;
        -m | --move) action=move; dest=''${2:?}; shift ;;
        -d | --delete) action=delete ;;
        -y | --yes) yes=true ;;
        -h | --help) usage; exit 0 ;;
        *) usage >&2; exit 1 ;;
      esac
      shift
    done

    root=''${root%/}

    if ((EUID != 0)); then
      [[ $action == list ]] || { echo "error: --$action requires root" >&2; exit 1; }
      echo "warning: not root, unreadable paths may be missed or undersized" >&2
    fi

    read -r root_dev root_fsroot < <(findmnt -rn -o MAJ:MIN,FSROOT --mountpoint "$root") ||
      { echo "error: $root is not a mount point" >&2; exit 1; }
    root_fsroot=$(printf '%b' "$root_fsroot")
    root_fsroot=''${root_fsroot%/}

    declare -A keep=() parent=()

    add_keep() {
      local p=$1
      keep[$p]=1
      while [[ $p == "$root"/* ]]; do
        p=''${p%/*}
        parent[$p]=1
      done
    }

    while read -r dev fsroot; do
      fsroot=$(printf '%b' "$fsroot")
      [[ $dev == "$root_dev" && $fsroot == "$root_fsroot"/* ]] || continue
      add_keep "$root''${fsroot#"$root_fsroot"}"
    done < <(findmnt -rn -o MAJ:MIN,FSROOT)

    for p in "''${keep_args[@]}"; do
      add_keep "$root/''${p#/}"
    done

    orphans=()

    walk() {
      local entry
      for entry in "$1"/*; do
        [[ -n ''${keep[$entry]:-} ]] && continue
        if [[ -n ''${parent[$entry]:-} && -d $entry && ! -L $entry ]]; then
          walk "$entry"
        else
          orphans+=("$entry")
        fi
      done
    }

    shopt -s dotglob nullglob
    walk "$root"

    if ((''${#orphans[@]} == 0)); then
      echo "No orphaned paths under $root"
      exit 0
    fi

    mapfile -t sizes < <(du -s -B1 -c -- "''${orphans[@]}" 2>/dev/null)
    total=$(numfmt --to=iec-i --suffix=B "''${sizes[-1]%%$'\t'*}")
    unset 'sizes[-1]'
    printf '%s\n' "''${sizes[@]}" | sort -n | numfmt -d $'\t' --to=iec-i --suffix=B --padding=8
    printf '%8s\t%s\n' "$total" "total (''${#orphans[@]} paths)"

    if [[ $action == list ]]; then
      echo "Dry run, nothing changed. Use --move DIR or --delete to apply."
      exit 0
    fi

    if ! $yes; then
      read -rp "''${action^} ''${#orphans[@]} paths ($total)? [y/N] " answer
      [[ $answer == [yY] ]] || exit 1
    fi

    for entry in "''${orphans[@]}"; do
      if [[ $action == delete ]]; then
        rm -rf -- "$entry"
      else
        target=$dest/''${entry#"$root"/}
        mkdir -p -- "''${target%/*}"
        mv -- "$entry" "$target"
      fi
    done

    if [[ $action == delete ]]; then
      echo "Freed $total"
    else
      echo "Moved $total to $dest"
    fi
  '';
  meta.description = "List and prune orphaned paths in an impermanence root";
}
