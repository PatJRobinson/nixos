# Neovim terminal yanking

Home Manager applies [the terminal yank patch](terminal-yank.patch) to Neovim
0.12.4. Yanking in `:term` joins rows that the terminal emulator soft-wrapped
and preserves explicit line breaks. The package uses the stock build on other
versions until the patch is checked against their source.

[Neovim PR #39773](https://github.com/neovim/neovim/pull/39773) proposes
replacing the embedded terminal emulator with Ghostty's `libghostty-vt`.
The port adds scrollback reflow. Widening or narrowing a split would rewrap
older output above the visible terminal screen as well as the visible rows.
If Neovim adopts the port, adapt the yank patch to read wrap information from
the new backend and test yanks after resizing both the visible screen and
scrollback.
