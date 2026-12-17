#!/bin/bash

# Create project directory and navigate into it
mkdir "$1" && cd "$1" || exit 1

# Initialize npm and install dependencies
npm init -y
npm install typescript ts-node @types/node eslint @typescript-eslint/parser @typescript-eslint/eslint-plugin prettier eslint-config-prettier eslint-plugin-prettier --save-dev

# Initialize TypeScript configuration
npx tsc --init

# Create tsconfig.json content
cat << EOT > tsconfig.json
{
  "compilerOptions": {
    "target": "ES6",
    "module": "commonjs",
    "outDir": "./dist",
    "rootDir": "./src",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true
  },
  "include": ["src"],
  "exclude": ["node_modules", "**/*.test.ts"]
}
EOT

# Create project structure
mkdir src
touch src/index.ts

# Initialize ESLint configuration
cat << EOT > .eslintrc.js
module.exports = {
  parser: '@typescript-eslint/parser',
  extends: [
    'eslint:recommended',
    'plugin:@typescript-eslint/recommended',
    'plugin:prettier/recommended'
  ],
  parserOptions: {
    ecmaVersion: 2020,
    sourceType: 'module'
  },
  rules: {
    // Custom rules
  }
};
EOT

# Create Prettier configuration
cat << EOT > .prettierrc
{
  "semi": true,
  "singleQuote": true,
  "trailingComma": "all"
}
EOT

# Create initial script
cat << EOT > src/index.ts
const message: string = 'Hello, TypeScript!';
console.log(message);
EOT

# Update package.json scripts
npx json -I -f package.json -e 'this.scripts={ "build": "tsc", "start": "node dist/index.js", "dev": "ts-node src/index.ts", "lint": "eslint . --ext .ts", "format": "prettier --write ." }'

# Create .gitignore file
cat << EOT > .gitignore
node_modules
dist
EOT

echo "TypeScript project setup completed!"
