# standalone scripts live in ~/zsh/.config/scripts
export PATH="$HOME/zsh/.config/scripts:$PATH"

_duplex-shift() {
	_arguments -s \
		'(- *)'{-h,--help}'[show help]' \
		'--x=[X offset in mm, back to the RIGHT of front = +]:offset in mm' \
		'--y=[Y offset in mm, back ABOVE front = +]:offset in mm' \
		'--pages=[pages that are card backs]:pages (or a range like 2-10,14):((even\:"pages 2, 4, 6... (default)" odd\:"pages 1, 3, 5..." all\:"every page"))' \
		'--flip=[edge the sheet is flipped on]:edge:((long\:"long edge (default)" short\:"short edge"))' \
		'(-o --out)'{-o,--out}'[output file (default <name>-shifted.pdf)]:output PDF:_files -g "*.pdf"' \
		'1:proxy PDF:_files -g "*.pdf"'
}
compdef _duplex-shift duplex-shift

_pdf2pages() {
	_arguments '(- *)'{-h,--help}'[show help]' '1:PDF to render as 720 dpi PNGs:_files -g "*.pdf"'
}
compdef _pdf2pages pdf2pages

_trimCricutPage() {
	_arguments '(- *)'{-h,--help}'[show help]' '1:Cricut page to trim:_files -g "*.pdf *.png *.jpg *.jpeg"'
}
compdef _trimCricutPage trimCricutPage

itab() {
	local branch
	if [[ "$(git rev-parse --is-inside-work-tree 2>/dev/null)" != true ]]; then
		printf 'not in a git repo\n'
		return 1
	fi
	branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) || branch=$(git rev-parse --short HEAD) || return
	printf '\033]1;%s\007' "$branch"
}

# switch every open iTerm session (all windows/tabs/panes) to the given profile
iterm-profile() {
	local profile=${1:?usage: iterm-profile <profile name>} tty
	for tty in ${(s:, :)"$(osascript -e 'tell application "iTerm2" to get tty of every session of every tab of every window')"}; do
		[[ -w $tty ]] && printf '\033]1337;SetProfile=%s\007' "$profile" > "$tty"
	done
}

# local scripts
if [ -f ~/zsh/.config/scripts.local.zsh ]; then
	source ~/zsh/.config/scripts.local.zsh
fi
