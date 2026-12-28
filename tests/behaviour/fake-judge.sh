# For setup.sh: replace the worker stub with an orca that accepts every call and keeps the spec the judge was started with
# in $W/spec-at-start. A later start with a spec file replaces that copy; $W/specs holds the spec of every start. A later prompt then gives the judge's report as the user's message.
cat > "$W/bin/orca" <<S
#!/bin/sh
echo "\$*" >> "$ORCA_LOG"
prev=; f=
for a in "\$@"; do
  case "\$a" in --spec-file=*) f="\${a#--spec-file=}" ;; esac
  [ "\$prev" = --spec-file ] && f="\$a"
  prev="\$a"
done
[ -z "\$f" ] || { cp "\$f" "$W/spec-at-start"; cat "\$f" >> "$W/specs"; } 2>/dev/null
echo '{"ok":true,"result":{"handle":"term_test","terminal":{"handle":"term_test"}}}'
S
chmod +x "$W/bin/orca"
