# GitHub token comes from gh's keychain login (run `gh auth login` to change it).
# Full path because .zshenv runs before PATH is set up.
for _gh in /opt/homebrew/bin/gh "$HOME/.local/share/mise/shims/gh"; do
  if [[ -x "$_gh" ]]; then
    export GITHUB_TOKEN="$(env -u GITHUB_TOKEN -u GH_TOKEN "$_gh" auth token 2>/dev/null)"
    break
  fi
done
unset _gh
