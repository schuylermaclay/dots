function rinpm --description 'recursively install npm packages'

    echo "Searching for package.json files..."
    # Find all package.json files, ignoring node_modules directories
    set package_files (find . -name "package.json" -not -path "*/node_modules/*")
    
    if test -z "$package_files"
        echo "No package.json files found."
        return
    end
    
    set -l original_dir $PWD

    # Loop through each package.json file
    for package_file in $package_files
        echo "Found: $package_file"
        echo -n "Do you want to reinstall packages in this directory? (y/n) "
        read response
        
        if string match -qi "y" $response
            set dir (dirname $package_file)
            echo "Reinstalling in $dir..."
            # Change to the directory of the package.json
            cd $dir
            
            # Remove node_modules and package-lock.json
            if test -d node_modules
                rm -rf node_modules
                echo "Removed node_modules."
            end
            if test -f package-lock.json
                rm package-lock.json
                echo "Removed package-lock.json."
            end
            
            # Reinstall packages
            npm install
            
            # Return to the original directory
            cd $original_dir
        else
            echo "Skipping $package_file."
        end
    end
    echo "Done!"

end
