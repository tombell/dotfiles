function __fm_respond --description 'Run fm respond without streaming, under a time limit'
    # Greedy decoding with a schema can repeat forever on some inputs, so use
    # the default sampling and stop fm if it runs longer than 30 seconds.
    perl -e 'alarm shift; exec @ARGV' 30 fm respond --no-stream $argv </dev/null
    set -l fm_status $status
    if test $fm_status -eq 142
        echo 'fm timed out after 30 seconds' >&2
    end
    return $fm_status
end
