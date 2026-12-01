# lint.awk -- SKILL.md frontmatter validator (pure awk, tested on mawk 1.3.4)
BEGIN {
  allowed["name"]; allowed["description"]; allowed["license"]; allowed["allowed-tools"]
  allowed["version"]; allowed["metadata"]
  state = 0; lineno = 0; errs = 0; nkeys = 0
}
{
  lineno++
  if (state == 2 || state == 3) next
  line = $0
  if (state == 0) {
    if (line ~ /^---[ \t]*$/) { state = 1; open_at = lineno; next }
    printf "%s:%d: E000 file must start with a '---' frontmatter fence\n", file, lineno
    errs++; state = 3; next
  }
  if (line ~ /^---[ \t]*$/) { state = 2; next }
  if (line ~ /^[ \t]*$/) next
  if (line ~ /^[ \t]*#/) next
  if (line !~ /^[A-Za-z0-9_.-]+[ \t]*:/) {
    printf "%s:%d: E010 frontmatter line is not 'key: value'\n", file, lineno
    errs++; next
  }
  idx = index(line, ":")
  key = substr(line, 1, idx - 1)
  val = substr(line, idx + 1)
  gsub(/^[ \t]+/, "", key); gsub(/[ \t]+$/, "", key)
  gsub(/^[ \t]+/, "", val); gsub(/[ \t]+$/, "", val)
  if (val ~ /^".*"$/ || val ~ /^'.*'$/) val = substr(val, 2, length(val) - 2)
  if (key in seen) {
    printf "%s:%d: E012 duplicate key '%s'\n", file, lineno, key
    errs++; next
  }
  seen[key] = 1; keys[++nkeys] = key; vals[key] = val; lines[key] = lineno
}
END {
  if (state == 0) { printf "%s: E001 empty file, no frontmatter\n", file; exit 1 }
  if (state == 1) { printf "%s:%d: E002 unterminated frontmatter (opened at line %d)\n", file, open_at, open_at; exit 1 }
  if (state == 3) exit 1
  if (!("name" in vals)) { printf "%s: E003 missing required key 'name'\n", file; errs++ }
  else if (vals["name"] == "") { printf "%s:%d: E005 empty value for 'name'\n", file, lines["name"]; errs++ }
  else {
    if (vals["name"] !~ /^[a-z0-9]+(-[a-z0-9]+)*$/) {
      printf "%s:%d: E007 invalid name '%s' (lowercase kebab-case required)\n", file, lines["name"], vals["name"]; errs++
    }
    if (length(vals["name"]) > 64) { printf "%s:%d: E008 name longer than 64 chars\n", file, lines["name"]; errs++ }
  }
  if (!("description" in vals)) { printf "%s: E004 missing required key 'description'\n", file; errs++ }
  else if (vals["description"] == "") { printf "%s:%d: E006 empty value for 'description'\n", file, lines["description"]; errs++ }
  else if (length(vals["description"]) > 1024) { printf "%s:%d: E011 description longer than 1024 chars\n", file, lines["description"]; errs++ }
  for (i = 1; i <= nkeys; i++) {
    k = keys[i]
    if (!(k in allowed)) { printf "%s:%d: E009 unknown key '%s'\n", file, lines[k], k; errs++ }
  }
  exit (errs > 0 ? 1 : 0)
}
