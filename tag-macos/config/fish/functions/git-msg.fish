function git-msg --description 'Draft a git commit subject with the on-device Apple model'
    argparse h/help y/yes p/print a/all -- $argv
    or return

    if set -q _flag_help
        echo 'Usage: git-msg [-a] [-y | -p]'
        echo
        echo 'Draft a commit subject for the staged changes with Apple Foundation'
        echo 'Models, then open it in the git commit editor to review.'
        echo
        echo '  -a, --all    Stage modified and deleted tracked files first, like git commit -a'
        echo '  -y, --yes    Commit without opening the editor'
        echo '  -p, --print  Print the draft and change nothing'
        return 0
    end

    if not command -q git
        echo 'git-msg: git not found' >&2
        return 1
    end

    command git rev-parse --git-dir >/dev/null; or return

    # Diff what the commit will contain: the index, plus tracked changes with -a.
    set -l base --cached
    set -q _flag_all; and set base HEAD
    if not command git rev-parse --verify -q HEAD >/dev/null
        # No commits yet: diff against the empty tree.
        set base --cached
    end

    set -l stat (command git diff --no-ext-diff --no-color --stat $base | string collect)
    set -l diff (command git diff --no-ext-diff --no-color $base | string collect)
    if test -z "$diff"
        if set -q _flag_all
            echo 'git-msg: no changes to commit' >&2
        else
            echo 'git-msg: nothing staged (stage changes or use -a)' >&2
        end
        return 1
    end

    set -l subject (__fm_commit_subject $stat $diff)
    or return 1

    set -l commit_args
    set -q _flag_all; and set commit_args -a

    if set -q _flag_print
        echo $subject
    else if set -q _flag_yes
        command git commit $commit_args -m $subject
    else
        command git commit $commit_args -e -m $subject
    end
end
