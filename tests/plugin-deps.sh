#!/bin/sh
set -eu

fetch_plugin() {
  repo=$1
  revision=$2
  path=vendor/${repo##*/}
  if [ "$(git -C "$path" rev-parse HEAD 2>/dev/null || true)" = "$revision" ]; then
    return
  fi
  git init -q "$path"
  git -C "$path" fetch -q --depth 1 "https://github.com/$repo.git" "$revision"
  git -C "$path" checkout -q --detach "$revision"
}

fetch_plugin nvim-tree/nvim-tree.lua 63b7330372413763319678e97cd8fba525d64994
fetch_plugin folke/which-key.nvim 3aab2147e74890957785941f0c1ad87d0a44c15a
fetch_plugin lukas-reineke/indent-blankline.nvim 241f445e6b6e71880a5c535d450e36d9e85c9f61
