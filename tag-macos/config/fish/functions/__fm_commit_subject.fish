function __fm_commit_subject --description 'Draft a commit subject from a file list and diff with the on-device Apple model'
    # Usage: __fm_commit_subject FILES DIFF
    set -l stat (string split \n -- $argv[1])
    set -l diff $argv[2]

    for cmd in fm jq
        if not command -q $cmd
            echo "__fm_commit_subject: $cmd not found" >&2
            return 1
        end
    end

    # The on-device model has a context window of about 8k tokens, so cap the
    # file list and shrink the diff until it fits a 5k token budget.
    if test (count $stat) -gt 50
        set stat $stat[1..49] '...' $stat[-1]
    end
    set -l budget 5000
    set -l truncated 0
    # A token is at least one character, so this keeps huge diffs off the
    # fm command line without cutting anything that could fit.
    if test (string length -- $diff) -gt 32000
        set diff (string sub -l 32000 -- $diff | string collect)
        set truncated 1
    end
    set -l tokens (fm count-tokens -q -- $diff)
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
    set -l schema_file (mktemp -t fm-commit-subject)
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
        echo "__fm_commit_subject: fm failed" >&2
        return 1
    end

    set -l subject (echo $output | jq -r '.subject // empty' 2>/dev/null | string trim | string trim -r -c .)
    if test -z "$subject"
        echo "__fm_commit_subject: could not read a subject from fm output:" >&2
        echo $output >&2
        return 1
    end

    echo $subject
end
