function gup -d "commit and push, msg is optional (defaults to 'update')"
    git add -A
    if not git diff --cached --quiet
        if test -n "$argv[1]"
            git commit -m "$argv[1]"
        else
            git commit -m "update"
        end
    else
        echo "No changes to commit."
    end
    git push
end
