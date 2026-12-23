# 🌀 My Tmux Setup

This setup includes a custom `.tmux.conf` configuration for improving your tmux workflow.

## 📦 Usage

1. Install TPM and link the config (this also links the other configs in this repo, see the [main README](../README.md)):

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
git clone git@github.com:phunguyen19/dotfiles.git ~/dev/personal/dotfiles
~/dev/personal/dotfiles/install.sh
```

2. Start tmux. If it was already running, reload the config:

```sh
tmux source-file ~/.tmux.conf
```

3. Press `prefix + I` to install the plugins.

## ✨ Features

This tmux setup is optimized for productivity, efficient pane management, and smooth Neovim integration.

### 🔧 Configuration Enhancements

- 🖥 **256-color support** for better terminal rendering:
  - `default-terminal` set to `tmux-256color`
  - RGB color override for xterm

- 🖱 **Mouse support** fully enabled:
  - Click to select panes, scroll, resize, and more

- 🧠 **Vim-style copy mode**:
  - Use `v` to start selection
  - Use `y` to yank (copy)
  - Dragging with mouse won't exit copy mode

- ⚡ **Reduced input latency**:
  - `escape-time` set to `10`ms for faster escape from insert mode in Neovim

### 🎛 Custom Key Bindings

- 🔄 **Prefix remapped**:
  - From `Ctrl+b` → `Ctrl+a` (more ergonomic)

- 🪟 **Split panes**:
  - Horizontal: `|`
  - Vertical: `-`

- 🪜 **Resize panes** with `hjkl`:
  - `C-a + j/k/l/h` to resize in direction by 5 units

- 🧍 **Toggle pane zoom**:
  - Press `m` to maximize/minimize the current pane

- 🔁 **Reload config** instantly:
  - Press `R` to source `.tmux.conf` without restarting tmux (from tmux-sensible)

- 🔍 **Session and window picker** (built-in `choose-tree`):
  - `s`: session picker
  - `w`: window picker
  - Inside the picker: `x` deletes the highlighted item, `t` then `X` deletes all tagged items, `q` closes it

- 🔢 **Move window**:
  - Press `.` and enter an index to move the current window there; the others shift

### 📦 Plugins (via TPM)

- 🔄 **[tmux-resurrect](https://github.com/tmux-plugins/tmux-resurrect)** – Save & restore tmux sessions
- 🧠 **[tmux-continuum](https://github.com/tmux-plugins/tmux-continuum)** – Auto-save sessions every 15 minutes and restore them when tmux starts
- 🚀 **[vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator)** – Seamless navigation between tmux and Neovim panes
- 🧰 **[tmux-sensible](https://github.com/tmux-plugins/tmux-sensible)** – Sensible defaults
- 🌃 **[catppuccin](https://github.com/catppuccin/tmux)** – Mocha theme, pinned to v2.3.0
