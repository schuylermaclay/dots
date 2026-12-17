function ghqf -d "ghq create with follow and github init"

    set -l ghq_create_output (ghq create $argv 2>&1 </dev/null)
    set -l ghq_status $status

    if test $ghq_status -ne 0
        echo "ghq create failed:"
        echo $ghq_create_output
        return 1
    end

    if string match -qir "git init Initialized empty Git" "$ghq_create_output"
        echo (set_color brblue)"nice, a new repo, headed there now..."(set_color normal)
        set -l repo_path (string split ' ' -- $ghq_create_output)[-1]
        cd "$repo_path"
    else if string match -qir "already exists" "$ghq_create_output"
        echo (set_color brcyan)"nice, you've already got this one, headed there now..."(set_color normal)
        set -l repo_path (ghq list -p | grep -m1 "$argv")
        cd "$repo_path"
    else
        echo (set_color brred)"something went wrong, here's the output:"(set_color normal)
        echo $ghq_create_output
    end

end
