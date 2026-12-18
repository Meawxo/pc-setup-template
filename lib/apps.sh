# shellcheck shell=bash
# ./setup apps [name...] — install apps described in apps/*.sh

cmd_apps() {
  local -a files=() done_ok=() failed=()
  local f name

  if (($#)); then
    for name in "$@"; do
      f="$SETUP_ROOT/apps/$name.sh"
      [[ -f $f ]] || die "No such app: apps/$name.sh"
      files+=("$f")
    done
  else
    for f in "$SETUP_ROOT"/apps/*.sh; do
      [[ -e $f ]] || continue
      [[ $(basename "$f") == _* ]] && continue   # _template.sh etc. are disabled
      files+=("$f")
    done
  fi

  if ((${#files[@]} == 0)); then
    warn "No apps defined in apps/ (copy apps/_template.sh to get started)"
    return 0
  fi

  # Each app runs in its own process: one failing build doesn't stop the rest.
  for f in "${files[@]}"; do
    name=$(basename "$f" .sh)
    if bash "$SETUP_ROOT/lib/install-app.sh" "$f"; then
      done_ok+=("$name")
    else
      failed+=("$name")
    fi
  done

  log "Apps: ${#done_ok[@]} ok, ${#failed[@]} failed"
  if ((${#failed[@]})); then
    warn "Failed: ${failed[*]} — details in output/setup.log"
    return 1
  fi
}
