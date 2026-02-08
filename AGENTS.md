# Project overview
- This is my personal NeoVim configuration for mostly DevOps work
- I want it to be simple to read and manage by myself
- I prefer using plugins and tools which are actively updating
- I use ZSA Voyager split keyboard, so the keymaps must be convenient to use (see [layout.pdf])

File structure:
```
├── init.lua # plugin loading and turn on/off management
├── common
│   └── general neovim configuration
└── plugins
    └── all plugins configurations
```

## My tools list
- YAML
- JSON
- Terraform (HCL)
- Shell (bash and zsh)
- Kubernetes
- Helm
- Golang
- Python

# Code style
- Must be automated
- Must be easy to undersand by human without strong developer experience
- Leave comments explaining approaches and relations

# General instructions
- Search for the plugin docs on GitHub
- Verify each plugin integrates well with the others
- Always add complete configuration options with default values, so I can easily customize it later. Look up plugin docs for actual options
- Always update README.md with actual keymaps table

# Technical requirements
- Use Vim-Plug plugin manager
