function rrv --description "Remove files/directories recursively with size tracking and verbose output"
    # du -sh (ls -A) | sort -hr; and rm -rfv *
    set total_bytes 0

    if test (count $argv) -eq 0
        set items *
        set -a items .*
    else
        set items $argv
    end

    # Check if there are any items to process
    if test (count $items) -eq 0
        echo "No files/directories to remove"
        return 0
    end

    # Process each item
    for item in $items
        # Skip if item doesn't exist
        if not test -e "$item"
            echo "Warning: '$item' does not exist, skipping"
            continue
        end

        # Get size in bytes for accurate total
        # BSD du has no -b; count 1K blocks instead
        set -l size_bytes (math (command du -sk "$item" | cut -f1) \* 1024)
        set -l human_size (command du -sh "$item" | cut -f1)

        echo "Removing $item ($human_size)"
        rm -rfv "$item"

        set total_bytes (math $total_bytes + $size_bytes)
    end

    # Convert total bytes to human readable format
    if test $total_bytes -lt 1024
        set total_freed "$total_bytes B"
    else if test $total_bytes -lt 1048576
        set total_freed (math -s1 $total_bytes / 1024)"K"
    else if test $total_bytes -lt 1073741824
        set total_freed (math -s1 $total_bytes / 1048576)"M"
    else
        set total_freed (math -s1 $total_bytes / 1073741824)"G"
    end

    echo \n"Total space freed: $total_freed"
end
