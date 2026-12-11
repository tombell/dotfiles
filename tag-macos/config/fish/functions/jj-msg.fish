function jj-msg --description 'Draft a jj commit subject with the on-device Apple model'
    argparse h/help y/yes p/print 'r/revision=' -- $argv
    or return

    if set -q _flag_help
        echo 'Usage: jj-msg [-r REV] [-y | -p]'
        echo
        echo 'Draft a commit subject for REV (default @) with Apple Foundation Models,'
        echo 'then open it in the jj editor to review.'
        echo
        echo '  -r, --revision REV  Revision to describe (default @)'
        echo '  -y, --yes           Set the description without opening the editor'
        echo '  -p, --print         Print the draft and change nothing'
        return 0
    end

    if not command -q jj
        echo 'jj-msg: jj not found' >&2
        return 1
    end

    set -l rev @
    set -q _flag_revision; and set rev $_flag_revision

    set -l stat (jj diff --stat -r $rev | string collect); or return
    set -l diff (jj diff --git -r $rev | string collect)
    if test -z "$diff"
        echo "jj-msg: $rev has no changes" >&2
        return 1
    end

    set -l subject (__fm_commit_subject $stat $diff)
    or return 1

    if set -q _flag_print
        echo $subject
    else if set -q _flag_yes
        jj describe -r $rev -m $subject
    else
        jj describe -r $rev -m $subject --editor
    end
end
