# in ~/
# install identities (if identity exists then add to apple keychain)
if [ -f ~/.ssh/starlosgalaxy ]; then
    ssh-add --apple-use-keychain ~/.ssh/starlosgalaxy
fi

if [ -f ~/.ssh/carlos.salazar@fastgrid ]; then
    ssh-add --apple-use-keychain ~/.ssh/carlos.salazar@fastgrid
fi

if [ -f ~/.ssh/carlos.salazar@slalom ]; then
    ssh-add --apple-use-keychain ~/.ssh/carlos.salazar@slalom
fi

# install homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# install GNU Stow
brew install stow

# install jq (used below to edit ~/.claude/settings.json)
brew install jq

# install fzf
brew install fzf
brew install zoxide

# install pipx
brew install pipx
pipx ensurepath

# install spec-kitty cli
pipx install spec-kitty-cli

# install zinit
bash -c "$(curl --fail --show-error --silent --location https://raw.githubusercontent.com/zdharma-continuum/zinit/HEAD/scripts/install.sh)"

# install fonts
mkdir -p ~/Library/Fonts/Operator-Mono && find ./fonts/Operator-Mono -maxdepth 1 -name "*.otf" -print0 | xargs -0 -I {} cp {} ~/Library/Fonts/Operator-Mono/

mkdir -p ~/Library/Fonts/Operator-Mono-Nerd-Font && find ./fonts/Operator-Mono-Nerd-Font -maxdepth 1 -name "*.otf" -print0 | xargs -0 -I {} cp {} ~/Library/Fonts/Operator-Mono-Nerd-Font/

# python deps for scripts in ~/zsh/.config/scripts
python3 -m pip install pypdf # duplex-shift

# some useful mac tools
brew install --cask notunes # stops apple music from launching when play is pressed
brew install --cask obsidian
brew install --cask iterm2
brew install --cask alt-tab

# load the iTerm settings snapshot (profiles, Claude Code workgroup triggers, key bindings).
# iTerm overwrites its prefs on quit, so only import while it is not running;
# if you are running this from iTerm, quit it and run the import from Terminal.app.
if pgrep -xq iTerm2; then
    echo "iTerm is running; skipped settings import. From Terminal.app run:"
    echo "  defaults import com.googlecode.iterm2 ~/dotfiles/iterm2/com.googlecode.iterm2.plist"
else
    defaults import com.googlecode.iterm2 ./iterm2/com.googlecode.iterm2.plist
fi

# Vertex ai bits
brew install --cask gcloud-cli

# Claude Code (native) install
curl -fsSL https://claude.ai/install.sh | bash

# have Claude Code follow the terminal background (/iterm-light, /iterm-dark)
# copilot's default "github" theme already does this, so it needs no config
mkdir -p ~/.claude && [ -f ~/.claude/settings.json ] || echo '{}' > ~/.claude/settings.json
jq '.theme = "auto"' ~/.claude/settings.json > ~/.claude/settings.json.tmp && mv ~/.claude/settings.json.tmp ~/.claude/settings.json

# iTerm Claude Code integration: Claude reports its status to iTerm through
# iTerm's bundled cc-status script. These are the same hooks iTerm installs when
# you enable the integration; adding them here is safe to re-run (no duplicates).
mkdir -p ~/.config/iterm2
ln -sfn /Applications/iTerm.app/Contents/Resources/utilities/cc-status ~/.config/iterm2/cc-status
jq --arg cmd "$HOME/.config/iterm2/cc-status" '
  reduce ("Notification","PermissionRequest","PreToolUse","PostToolUse","SessionStart","SessionEnd","Stop","StopFailure","SubagentStop","UserPromptSubmit") as $e (.;
    if any(.hooks[$e][]?.hooks[]?; .command == $cmd) then .
    else .hooks[$e] += [{"hooks": [{"type": "command", "command": $cmd}]}] end)
' ~/.claude/settings.json > ~/.claude/settings.json.tmp && mv ~/.claude/settings.json.tmp ~/.claude/settings.json
