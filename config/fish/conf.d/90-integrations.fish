status --is-interactive; or return

if type -q starship
    starship init fish | source
end

if type -q mise
    mise activate fish | source
end

if type -q zoxide
    zoxide init fish | source
end

if type -q dragoon
    dragoon init fish | source
end
