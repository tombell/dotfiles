function explain --description "Explain the last command's failure with the on-device Apple model"
    set -l last_status $status
    argparse h/help -- $argv
    or return

    if set -q _flag_help
        echo 'Usage: explain'
        echo '       COMMAND 2>&1 | explain'
        echo
        echo 'Explain why the previous command failed and suggest a fix, using'
        echo 'Apple Foundation Models. In Rex it reads the output from the pane;'
        echo 'elsewhere, pipe the output in.'
        return 0
    end

    for cmd in fm jq
        if not command -q $cmd
            echo "explain: $cmd not found" >&2
            return 1
        end
    end

    set -l cmd
    set -l output
    if not isatty stdin
        read -z output
        set last_status unknown
    else if set -q REX_BLOCK; and command -q rex
        set cmd $history[1]
        set -l lines (rex capture --trim --unwrap)
        or return 1
        # The last line is the prompt this function was run from. Walk back to
        # the prompt line that ran the previous command; the output is between.
        set -l cmd_lines (string split \n -- $cmd)
        set -l pattern (string escape --style=regex -- $cmd_lines[1])
        set -l start 0
        for i in (seq (math (count $lines) - 1) -1 1)
            if string match -qr -- $pattern $lines[$i]
                set start (math $i + (count $cmd_lines))
                break
            end
        end
        set -l stop (math (count $lines) - 1)
        if test $start -eq 0
            # The command scrolled away or the screen was cleared.
            set start (math "max(1, $stop - 80)")
        end
        if test $start -le $stop
            set output $lines[$start..$stop]
        end
    else
        echo 'explain: no Rex pane to read; pipe the output in instead:' >&2
        echo '  COMMAND 2>&1 | explain' >&2
        return 1
    end

    set output (string join \n -- $output | string collect)
    if test -z "$(string trim -- $output)"
        if test -z "$cmd"; or test "$last_status" = 0
            echo 'explain: the previous command printed nothing' >&2
            return 1
        end
        # A silent failure can still be explained from the command and status.
        set output '(no output)'
    end

    # The on-device model has a context window of about 8k tokens. Errors are
    # usually at the end, so keep the tail.
    if test (string length -- $output) -gt 24000
        set output (string sub -s -24000 -- $output | string collect)
    end
    set -l tokens (fm count-tokens -q -- $output)
    while test "$tokens" -gt 4000
        set -l length (string length -- $output)
        set -l keep (math --scale=0 "$length * 4000 * 0.9 / $tokens")
        set output (string sub -s -$keep -- $output | string collect)
        set tokens (fm count-tokens -q -- $output)
    end

    set -l schema_file (mktemp -t explain)
    echo '{"title":"Explanation","type":"object","additionalProperties":false,"required":["cause","fix","command"],"x-order":["cause","fix","command"],"properties":{"cause":{"type":"string","description":"One sentence on what went wrong"},"fix":{"type":"string","description":"One sentence on how to fix it"},"command":{"type":"string","description":"A single shell command that fixes it, or an empty string if there is none"}}}' >$schema_file

    set -l instructions 'You help a developer understand why a terminal command failed. The user runs fish shell on macOS. Read the command, its exit status and its output, then say what went wrong and the most likely fix. Be specific to the output; quote the key error if it helps. Keep each sentence short. Only give a command if you are confident it fixes the problem, and write it in fish syntax. Never suggest a command that discards work or deletes files, such as git reset --hard or rm; describe the safe fix instead.'

    set -l context "Working directory: $PWD"
    if test -n "$cmd"
        set context "$context
Command: $cmd
Exit status: $last_status"
    end

    set -l response (__fm_respond --schema $schema_file -i $instructions \
        --text $context --text "Output:
$output" | string collect)
    set -l fm_status $pipestatus[1]
    rm -f $schema_file
    if test $fm_status -ne 0
        echo 'explain: fm failed' >&2
        return 1
    end

    set -l fields (echo $response | jq -r '[.cause, .fix, .command] | map(. // "" | gsub("\n"; " ")) | .[]' 2>/dev/null)
    if test -z "$fields[1]"
        echo 'explain: could not read the response from fm:' >&2
        echo $response >&2
        return 1
    end

    echo $fields[1]
    set_color --bold
    echo -n 'Fix: '
    set_color normal
    echo $fields[2]
    if test -n "$fields[3]"
        set_color brblack
        echo "  \$ $fields[3]"
        set_color normal
        if __fm_is_destructive $fields[3]
            set_color --bold yellow
            echo '  This command changes or deletes things. Check it before running it.'
            set_color normal
        end
    end
end
