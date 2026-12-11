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

    for cmd in jj fm jq
        if not command -q $cmd
            echo "jj-msg: $cmd not found" >&2
            return 1
        end
    end

    set -l rev @
    set -q _flag_revision; and set rev $_flag_revision

    set -l stat (jj diff --stat -r $rev); or return
    set -l diff (jj diff --git -r $rev | string collect)
    if test -z "$diff"
        echo "jj-msg: $rev has no changes" >&2
        return 1
    end

    # The on-device model has a context window of about 8k tokens, so cap the
    # file list and shrink the diff until it fits a 5k token budget.
    if test (count $stat) -gt 50
        set stat $stat[1..49] '...' $stat[-1]
    end
    set -l budget 5000
    set -l tokens (fm count-tokens -q -- $diff)
    set -l truncated 0
    while test "$tokens" -gt $budget
        set -l length (string length -- $diff)
        set -l keep (math --scale=0 "$length * $budget * 0.9 / $tokens")
        set diff (string sub -l $keep -- $diff | string collect)
        set tokens (fm count-tokens -q -- $diff)
        set truncated 1
    end
    if test $truncated -eq 1
        set diff "$diff
[diff truncated]"
    end

    set -l schema '{"title":"Commit","type":"object","additionalProperties":false,"required":["subject"],"x-order":["subject"],"properties":{"subject":{"type":"string","description":"One-line commit subject"}}}'
    set -l schema_file (mktemp -t jj-msg)
    echo $schema >$schema_file

    set -l instructions 'Write a commit message subject for the diff the user gives you. Rules: one line, at most 60 characters, imperative mood (Add, Fix, Update, Remove, Make), plain sentence case with only the first word capitalised unless a name needs capitals, no prefix like feat: or fix:, no trailing period. Name the specific thing that changed (the tool, setting or feature), not the file path.'

    set -l files (string join \n -- $stat | string collect)
    set -l output (fm respond --no-stream --greedy --schema $schema_file -i $instructions \
        --text "Files changed:
$files" \
        --text "Diff:
$diff" | string collect)
    set -l fm_status $status
    rm -f $schema_file

    if test $fm_status -ne 0
        echo "jj-msg: fm failed" >&2
        return 1
    end

    set -l subject (echo $output | jq -r '.subject // empty' 2>/dev/null | string trim | string trim -r -c .)
    if test -z "$subject"
        echo "jj-msg: could not read a subject from fm output:" >&2
        echo $output >&2
        return 1
    end

    if set -q _flag_print
        echo $subject
    else if set -q _flag_yes
        jj describe -r $rev -m $subject
    else
        jj describe -r $rev -m $subject --editor
    end
end
