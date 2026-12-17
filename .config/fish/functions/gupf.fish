function gupf -d "force commit and push, message is 'no-op' unless otherwise specified"
    git add -A
    if not git diff --cached --quiet
        if test -n "$argv[1]"
            git commit -m "$argv[1]"
        else
            git commit -m no-op
        end
    else
        echo "No changes to commit."
    end
    git push
end
