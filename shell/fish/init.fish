# Symlinked to ~/.config/fish/conf.d/setup-repo.fish by `./setup shell`.
# Sources every other *.fish file in this folder.
set -l dir (dirname (realpath (status --current-filename)))
for f in $dir/*.fish
    test "$f" = "$dir/init.fish"; and continue
    source $f
end
