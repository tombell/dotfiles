function __fm_is_destructive --description 'Test whether a command line deletes, overwrites or kills something'
    string match -qr -- '\b(rm|kill|killall|pkill|dd|mkfs|diskutil|shred|chmod|chown|sudo|truncate)\b|-delete\b|sed -i|git (push|reset|clean|rm|checkout|restore)|>[^&>]' $argv[1]
end
